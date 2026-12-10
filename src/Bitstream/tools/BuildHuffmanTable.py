#!/usr/bin/env python3
"""
Build and validate the static Huffman table used by StructureCodec.luau.

Usage:
    python BuildHuffmanTable.py          Show code lengths and compression examples.
    python BuildHuffmanTable.py --luau   Print Luau constants ready to paste.
    python BuildHuffmanTable.py --test   Run randomized codec round-trip tests.

WEIGHTS are estimated symbol frequencies for a representative structure.
Tune them using real-world data when possible.

WARNING:
Changing these weights changes the generated Huffman codes and therefore the
serialized format. Previously encoded buffers may become unreadable. Treat any
weight change as a serialization format version change.
"""

from __future__ import annotations

import argparse
import heapq
import random
import re
from collections.abc import Iterable, Mapping
from typing import TypeAlias


Symbol: TypeAlias = int
EncodedData: TypeAlias = bytes

# Keep this order synchronized with Enumeration.BitstreamEnumeration in Luau.
# ---------------------------------------------------------------------------
# 1. Symbol definitions
# ---------------------------------------------------------------------------
# Every supported type gets a numeric symbol ID. The order is part of the
# binary format: changing it requires the Luau decoder to change as well.
TYPE_NAMES = """
I8 I16 I24 I32 I40 I48 I54
U1 U8 U16 U24 U32 U40 U48 U54
F8 F16 F24 F32 F64
String PrefixedString Bool1 Bool8
Vector2float24 Vector2float32 Vector2int16 Vector2uint16 Vector2
Vector3float24 Vector3float32 Vector3int16 Vector3uint16 Vector3
CFrameQuaternion CFrameF24 CFrameF32 CFrameF64 CFrameQuantized
Color3 Color3F24 Color3F32 Color3F64 UDim UDim2
RectFloat24 RectFloat32 Rect
Enum Region3 Region3Quaternion Region3CFrameF24 Region3CFrameF32
Region3Quantized RotationCurveKey RotationCurveKeyQuaternion
RotationCurveKeyCFrameF24 RotationCurveKeyCFrameF32 RotationCurveKeyQuantized
FloatCurveKey FloatCurveKeyF16 FloatCurveKeyF24 FloatCurveKeyF32
ColorSequence ColorSequenceF24 ColorSequenceF32 ColorSequenceF64
NumberRange NumberRangeF16 NumberRangeF24 NumberRangeF64
NumberSequence NumberSequenceF16 NumberSequenceF24 NumberSequenceF64
Instance Array Struct Region3int16
""".split()

assert len(TYPE_NAMES) == 79, "TYPE_NAMES must match the Luau enumeration (0x00–0x4F)."

# ---------------------------------------------------------------------------
# 2. Special symbols and frequency weights
# ---------------------------------------------------------------------------
# Symbol IDs must match StructureCodec.luau exactly:
#   1: PTR, 2: SEP, 3: END, 4: COLON
#   5–14: digits 0–9, 15: ESC, 16: STRUCT, 17: KEY
#   18+: Bitstream type symbols
PTR, SEP, END, COLON = 1, 2, 3, 4
DIGIT_ZERO = 5
ESC, STRUCT, KEY = 15, 16, 17
FIRST_TYPE = 18

SYMBOL_COUNT = 17 + len(TYPE_NAMES)
MAX_SYMBOL_ID = SYMBOL_COUNT
TYPE_ID = {name: FIRST_TYPE + index for index, name in enumerate(TYPE_NAMES)}

SPECIAL_WEIGHTS = {
    PTR: 40,
    SEP: 40,
    END: 50,
    COLON: 15,
    ESC: 2,
    STRUCT: 12,
    KEY: 8,
}

DIGIT_WEIGHTS = (4, 5, 8, 8, 6, 3, 4, 2, 4, 2)

COMMON_TYPE_WEIGHTS = {
    "U8": 120,
    "U16": 70,
    "U32": 45,
    "I32": 50,
    "F32": 70,
    "F64": 25,
    "String": 70,
    "PrefixedString": 30,
    "Bool1": 35,
    "Bool8": 12,
    "I8": 25,
    "I16": 25,
    "U24": 8,
    "I24": 4,
    "U1": 10,
    "F16": 15,
    "F24": 4,
    "F8": 2,
    "Vector3": 40,
    "Vector2": 20,
    "CFrameF32": 25,
    "CFrameF24": 8,
    "CFrameQuaternion": 6,
    "CFrameF64": 6,
    "CFrameQuantized": 4,
    "Color3": 20,
    "UDim": 6,
    "UDim2": 10,
    "Enum": 20,
    "Instance": 5,
}


def build_symbol_weights() -> dict[Symbol, int]:
    """Build the frequency (weight) assigned to each Huffman symbol.

    A Huffman algorithm gives shorter bit codes to symbols that appear more often.
    These weights are estimates, not measured runtime statistics. For example,
    U8 has a high weight because it is expected to be common in serialized data.

    Returns:
        A dictionary where each key is a symbol ID and each value is its weight."""
    weights = dict(SPECIAL_WEIGHTS)

    for digit, weight in enumerate(DIGIT_WEIGHTS):
        weights[DIGIT_ZERO + digit] = weight

    for name in TYPE_NAMES:
        weights[TYPE_ID[name]] = COMMON_TYPE_WEIGHTS.get(name, 3)

    return weights


WEIGHTS = build_symbol_weights()


def build_huffman_lengths(weights: Mapping[Symbol, int]) -> dict[Symbol, int]:
    """Build a Huffman tree and return the length of each symbol's code.

    The function repeatedly takes the two least frequent nodes from a priority
    queue (a min-heap), joins them into a parent node, and puts that parent back.
    Every time a node is joined, all symbols below it gain one bit of depth.
    The final depth of a symbol is its Huffman code length.

    Args:
        weights: Mapping of symbol IDs to positive frequency weights.

    Returns:
        A dictionary mapping each symbol ID to its code length.

    Raises:
        ValueError: If the mapping is empty or contains a non-positive weight."""
    if not weights:
        raise ValueError("At least one symbol weight is required.")
    if any(weight <= 0 for weight in weights.values()):
        raise ValueError("All symbol weights must be positive.")

    heap = [(weight, symbol, (symbol,)) for symbol, weight in weights.items()]
    heapq.heapify(heap)

    depths = {symbol: 0 for symbol in weights}
    next_tie_breaker = max(weights) + 1

    while len(heap) > 1:
        weight_a, _, symbols_a = heapq.heappop(heap)
        weight_b, _, symbols_b = heapq.heappop(heap)

        for symbol in symbols_a + symbols_b:
            depths[symbol] += 1

        heapq.heappush(
            heap,
            (weight_a + weight_b, next_tie_breaker, symbols_a + symbols_b),
        )
        next_tie_breaker += 1

    return depths


# ---------------------------------------------------------------------------
# 3. Generate the static Huffman lookup tables once, when Python starts
# ---------------------------------------------------------------------------
# These values are generated from WEIGHTS. The Luau implementation must
# use the constants printed by the --luau option.
LENGTHS = build_huffman_lengths(WEIGHTS)
CODE_LENGTHS = [LENGTHS[symbol] for symbol in range(1, MAX_SYMBOL_ID + 1)]
MAX_CODE_LENGTH = max(CODE_LENGTHS)
DECODE_TABLE_SIZE = 1 << MAX_CODE_LENGTH


def build_canonical_codes(code_lengths: list[int]) -> dict[Symbol, int]:
    """Generate the actual bit pattern for every symbol.

    Canonical Huffman coding does not need to store every branch of the Huffman
    tree. It only needs the code lengths and a deterministic symbol order.
    Symbols are sorted by (code length, symbol ID), then assigned consecutive
    binary values. The result is bit-reversed because this codec writes bits
    least-significant-bit first (LSB-first).

    Args:
        code_lengths: Code length for each symbol ID, in symbol-ID order.

    Returns:
        A dictionary mapping symbol IDs to their bit-reversed integer codes."""
    ordered_symbols = sorted(
        range(1, len(code_lengths) + 1),
        key=lambda symbol: (code_lengths[symbol - 1], symbol),
    )

    codes: dict[Symbol, int] = {}
    code = 0
    previous_length = 0

    for symbol in ordered_symbols:
        length = code_lengths[symbol - 1]
        code <<= length - previous_length

        reversed_code = 0
        for bit_index in range(length):
            if (code >> bit_index) & 1:
                reversed_code |= 1 << (length - 1 - bit_index)

        codes[symbol] = reversed_code
        code += 1
        previous_length = length

    return codes


CODES = build_canonical_codes(CODE_LENGTHS)

# Validate that the generated code is complete.
assert sum(1 << (MAX_CODE_LENGTH - length) for length in CODE_LENGTHS) == (
        1 << MAX_CODE_LENGTH
), "The generated Huffman code is incomplete."

DECODE_TABLE = [0] * DECODE_TABLE_SIZE
for symbol in range(1, MAX_SYMBOL_ID + 1):
    code_length = CODE_LENGTHS[symbol - 1]
    for index in range(CODES[symbol], DECODE_TABLE_SIZE, 1 << code_length):
        DECODE_TABLE[index] = symbol

assert all(DECODE_TABLE), "The decode table contains unassigned entries."


def to_address(index: int) -> str:
    """Convert an index into the hexadecimal address format used by the codec.

    The first record uses the special address 0A00. Following records and
    pointers use the 1A00, 1A01, 1A02... sequence.

    Args:
        index: Zero-based record index, or the one-based pointer index used
            by the caller.

    Returns:
        A four-character uppercase hexadecimal address."""
    return f"{(0x0A00 if index == 0 else 0x1A00 + index):04X}"


def _parse_structure_operations(structure: str) -> list[Symbol | str]:
    """Convert array and struct records into Huffman operations.

    Record syntax follows Resolver.heapToStructure():
        0A00=U8,@1A01
        1A01&=Health=U8,Name=String

    A struct record has an '&' marker after its address. Each struct field is
    encoded as KEY followed by its raw UTF-8 field name, then by the field
    value token. Field names are deliberately not Huffman-compressed, matching
    StructureCodec.luau.

    Known types and count patterns use their Huffman symbols. Unknown tokens
    use ESC and preserve their original UTF-8 text.
    """
    operations: list[Symbol | str] = []
    pointer_count = 0
    record_index = 0

    for record in re.findall(r"[^|]+", structure):
        match = re.match(r"^([0-9A-Fa-f]+)(&?)=(.*)$", record)
        if not match:
            raise ValueError(f"Invalid record: {record!r}")

        address, marker, payload = match.groups()
        expected_address = to_address(record_index)
        if address.upper() != expected_address:
            raise ValueError(
                f"Non-canonical record address {address!r}; "
                f"expected {expected_address!r}."
            )

        if record_index > 0:
            operations.append(SEP)

        is_struct = marker == "&"
        if is_struct:
            operations.append(STRUCT)

        for token in re.findall(r"[^,]+", payload):
            content = token

            if is_struct:
                field_match = re.fullmatch(r"([A-Za-z0-9_]+)=(.+)", token)
                if not field_match:
                    raise ValueError(f"Invalid struct field: {token!r}")

                key, content = field_match.groups()
                if len(key.encode("utf-8")) > 255:
                    raise ValueError(f"Struct key exceeds the 255-byte limit: {key!r}")

                operations.extend((KEY, key))

            if content.startswith("@"):
                pointer_count += 1
                expected_pointer = to_address(pointer_count)
                if content[1:].upper() != expected_pointer:
                    raise ValueError(
                        f"Non-canonical pointer {content!r}; "
                        f"expected @{expected_pointer}."
                    )
                operations.append(PTR)
                continue

            name, separator, count = content.partition(":")
            type_symbol = TYPE_ID.get(name)

            if type_symbol is not None and (
                    not separator or re.fullmatch(r"[0-9]+", count)
            ):
                operations.append(type_symbol)
                if separator:
                    operations.append(COLON)
                    operations.extend(DIGIT_ZERO + int(char) for char in count)
                continue

            if len(content.encode("utf-8")) > 255:
                raise ValueError(f"Escaped token exceeds the 255-byte limit: {content!r}")

            operations.extend((ESC, content))

        record_index += 1

    if record_index == 0:
        raise ValueError("The structure must contain at least one record.")

    operations.append(END)
    return operations


# ---------------------------------------------------------------------------
# 4. Encoder: readable structure -> compressed bytes
# ---------------------------------------------------------------------------
def optimize_path(structure: str) -> EncodedData:
    """Compress a readable structure string into bytes.

    First, the structure is converted into symbols by
    _parse_structure_operations(). Each symbol is replaced with its Huffman
    code. Escaped text is written differently: an 8-bit byte length is written
    first, followed by the UTF-8 bytes of the text.

    Bits are accumulated in an integer. Whenever at least eight bits are
    available, one output byte is emitted. This keeps the stream compact even
    when Huffman codes are not byte-aligned.

    Args:
        structure: Readable structure description.

    Returns:
        The compressed binary data as a bytes object."""
    operations = _parse_structure_operations(structure)

    output = bytearray()
    accumulator = 0
    buffered_bits = 0

    def write_bits(value: int, bit_count: int) -> None:
        nonlocal accumulator, buffered_bits

        accumulator |= value << buffered_bits
        buffered_bits += bit_count

        while buffered_bits >= 8:
            output.append(accumulator & 0xFF)
            accumulator >>= 8
            buffered_bits -= 8

    for operation in operations:
        if isinstance(operation, int):
            write_bits(CODES[operation], CODE_LENGTHS[operation - 1])
            continue

        raw_token = operation.encode("utf-8")
        write_bits(len(raw_token), 8)
        for byte in raw_token:
            write_bits(byte, 8)

    if buffered_bits:
        output.append(accumulator & 0xFF)

    return bytes(output)


# ---------------------------------------------------------------------------
# 5. Decoder: compressed bytes -> readable structure
# ---------------------------------------------------------------------------
def unoptimize_path(data: EncodedData) -> str:
    """Decode compressed bytes into array and struct structure records.

    STRUCT marks the current record as a struct. KEY reads the following raw
    field name. Both KEY names and ESC tokens use the same length-prefixed raw
    UTF-8 representation as StructureCodec.luau.
    """
    accumulator = 0
    buffered_bits = 0
    position = 0

    def refill(bit_count: int) -> None:
        nonlocal accumulator, buffered_bits, position
        while buffered_bits < bit_count:
            next_byte = data[position] if position < len(data) else 0
            accumulator |= next_byte << buffered_bits
            position += 1
            buffered_bits += 8

    def read_raw() -> str:
        nonlocal accumulator, buffered_bits
        refill(8)
        raw_length = accumulator & 0xFF
        accumulator >>= 8
        buffered_bits -= 8

        raw = bytearray()
        for _ in range(raw_length):
            refill(8)
            raw.append(accumulator & 0xFF)
            accumulator >>= 8
            buffered_bits -= 8
        return raw.decode("utf-8")

    records: list[str] = []
    tokens: list[str] = []
    record_index = 0
    pointer_count = 0
    reading_count = False
    count_digits = ""
    is_struct = False
    pending_key: str | None = None

    def push(token: str) -> None:
        nonlocal pending_key
        if pending_key is not None:
            tokens.append(f"{pending_key}={token}")
            pending_key = None
        else:
            tokens.append(token)

    while True:
        refill(MAX_CODE_LENGTH)
        symbol = DECODE_TABLE[accumulator & (DECODE_TABLE_SIZE - 1)]
        code_length = CODE_LENGTHS[symbol - 1]
        accumulator >>= code_length
        buffered_bits -= code_length

        if DIGIT_ZERO <= symbol < DIGIT_ZERO + 10:
            if not reading_count:
                raise ValueError("Unexpected digit symbol outside a count.")
            count_digits += str(symbol - DIGIT_ZERO)
            continue

        if reading_count:
            if not tokens:
                raise ValueError("Count pattern has no preceding token.")
            tokens[-1] += ":" + count_digits
            reading_count = False

        if symbol == PTR:
            pointer_count += 1
            push("@" + to_address(pointer_count))

        elif symbol == COLON:
            if not tokens:
                raise ValueError("Count separator encountered without a preceding token.")
            reading_count = True
            count_digits = ""

        elif symbol == STRUCT:
            if is_struct:
                raise ValueError("Nested STRUCT marker inside a record.")
            is_struct = True

        elif symbol == KEY:
            if not is_struct:
                raise ValueError("KEY symbol encountered outside a struct record.")
            if pending_key is not None:
                raise ValueError("A struct key was not followed by a value.")
            pending_key = read_raw()

        elif symbol == ESC:
            push(read_raw())

        elif symbol in (SEP, END):
            if pending_key is not None:
                raise ValueError("Struct key was not followed by a value.")
            marker = "&" if is_struct else ""
            records.append(
                f"{to_address(record_index)}{marker}={','.join(tokens)}"
            )
            record_index += 1
            tokens = []
            is_struct = False

            if symbol == END:
                break

        else:
            push(TYPE_NAMES[symbol - FIRST_TYPE])

    return "|".join(records)


# ---------------------------------------------------------------------------
# 6. Developer utilities: export constants, display stats, and test
# ---------------------------------------------------------------------------
def print_luau_constants() -> None:
    """Print the generated Huffman data as Luau source code.

    The output is intended to be copied into StructureCodec.luau. TYPE_NAMES
    and CODE_LENGTHS must remain in exactly the same order as the symbol IDs
    expected by the Luau decoder."""
    print("const TYPE_NAMES: {string} = {")
    for start in range(0, len(TYPE_NAMES), 6):
        chunk = TYPE_NAMES[start : start + 6]
        print("\t" + ", ".join(f'"{name}"' for name in chunk) + ",")
    print("}\n")

    print("const CODE_LENGTHS: {number} = {")
    print("\t-- PTR, SEP, END, COLON, digits 0–9, ESC, STRUCT, KEY")
    print("\t" + ", ".join(map(str, CODE_LENGTHS[:17])) + ",")
    print("\t-- Type symbols")

    type_lengths = CODE_LENGTHS[17:]
    for start in range(0, len(type_lengths), 10):
        chunk = type_lengths[start : start + 10]
        first_name = TYPE_NAMES[start]
        last_name = TYPE_NAMES[start + len(chunk) - 1]
        print(
            "\t"
            + ", ".join(map(str, chunk))
            + f", -- {first_name} ... {last_name}"
        )

    print("}")


def print_statistics() -> None:
    """Display useful information about the generated Huffman table.

    The report includes the maximum code length, decode-table size, selected
    symbol code lengths, and sample compression results. Each sample is also
    decoded again so the report can show whether the round-trip was successful."""
    print("Static Huffman table")
    print("=" * 60)
    print(f"Maximum code length : {MAX_CODE_LENGTH} bits")
    print(f"Decode table size   : {DECODE_TABLE_SIZE:,} entries")
    print()
    print("Selected symbol lengths")
    print("-" * 60)

    selected_symbols = [
        ("END", END),
        ("PTR", PTR),
        ("SEP", SEP),
        ("COLON", COLON),
        ("ESC", ESC),
    ]
    selected_symbols.extend(
        (name, TYPE_ID[name])
        for name in ("U8", "U16", "I32", "F32", "String", "Bool1", "Vector3", "Region3")
    )

    for name, symbol in selected_symbols:
        print(f"  {name:<18} {CODE_LENGTHS[symbol - 1]:>2} bits")

    examples = {
        "Basic structure": (
            "0A00=@1A01,@1A02|1A01=|1A02=U8,@1A03|1A03=U8"
        ),
        "Nested (4 levels)": (
            "0A00=U8,@1A01,@1A02|1A01=U8,@1A03,U8|1A02=U8|"
            "1A03=U8,@1A04|1A04=U8,U8"
        ),
        "Mixed types": (
            "0A00=U8,U16,I32,F32,String,Bool1,@1A01|"
            "1A01=Vector3,Color3,Enum,U8:3,F32:16"
        ),
        "Flat structure": "0A00=U8,U8,U8,U16,F32,String",
        "Root struct": "0A00&=Health=U8,Name=String",
        "Nested structs": (
            "0A00&=Stats=@1A01|1A01&=Attack=U8,Defense=U8"
        ),
        "Struct and array": (
            "0A00&=Items=@1A01|1A01=@1A02,@1A03|"
            "1A02&=Id=U16,Name=String|1A03&=Id=U16,Name=String"
        ),
    }

    print()
    print("Compression examples")
    print("-" * 60)
    print(f"  {'Example':<22} {'Input':>8} {'Output':>8} {'Round-trip':>12}")

    for name, structure in examples.items():
        compressed = optimize_path(structure)
        round_trip_ok = unoptimize_path(compressed) == structure
        print(
            f"  {name:<22} {len(structure):>7} B "
            f"{len(compressed):>7} B "
            f"{'PASS' if round_trip_ok else 'FAIL':>12}"
        )


STRUCT_TEST_CASES = [
    # A root struct with primitive fields.
    "0A00&=Health=U8,Name=String",
    # A root array containing a struct record.
    "0A00=@1A01|1A01&=Health=U8,Name=String",
    # A struct containing a nested array.
    "0A00&=Items=@1A01|1A01=U16,U16,U16",
    # A struct containing a nested struct.
    "0A00&=Stats=@1A01|1A01&=Attack=U8,Defense=U8",
    # Multiple nested struct records.
    "0A00&=Child=@1A01,Health=U8|1A01&=Level=@1A02,Name=String|1A02&=Score=U16",
    # An array containing multiple structs.
    "0A00=@1A01|1A01=@1A02,@1A03|1A02&=Id=U16,Name=String|1A03&=Id=U16,Name=String",
    # A struct containing an array of structs.
    "0A00&=Items=@1A01|1A01=@1A02,@1A03|1A02&=Id=U16,Name=String|1A03&=Id=U16,Name=String",
    # Mixed arrays and structs.
    "0A00&=Items=@1A01,Stats=@1A02|1A01=@1A03,U8|1A02&=Attack=U8,Defense=U8|1A03&=Id=U16,Name=String",
    # Deeply nested structs (the codec supports records independently of Resolver iteration limits).
    "0A00&=A=@1A01|1A01&=B=@1A02|1A02&=C=U8",
    # Count patterns on struct fields.
    "0A00&=Values=U8:3,Name=String",
    # Unknown field value token, encoded through ESC.
    "0A00&=Custom=UnknownType",
    # An empty struct.
    "0A00&=",
    # Field names are raw UTF-8 bytes; the resolver currently restricts them to ASCII word characters.
    "0A00&=Field_01=U8,AnotherField=BulkString",
]


def test_structures() -> None:
    """Verify struct markers, raw field keys, nested records, and count patterns."""
    for structure in STRUCT_TEST_CASES:
        decoded = unoptimize_path(optimize_path(structure))
        assert decoded == structure, (
            f"Struct round-trip mismatch:\n"
            f"Original: {structure}\n"
            f"Decoded:  {decoded}"
        )

    print(f"PASS: {len(STRUCT_TEST_CASES)} struct structures round-tripped successfully.")


def run_randomized_tests(iterations: int = 5_000, seed: int = 7) -> None:
    """Generate many valid structure strings and test encode/decode symmetry.

    Randomly generated cases cover array records. Struct-specific cases are
    covered by test_structures(), including raw field keys and nested records.
    Tokens can be known types, unknown text (handled by ESC), or pointers.
    The test compresses each structure and immediately decompresses it.
    The decoded text must match the original text exactly.

    Args:
        iterations: Number of random structures to test.
        seed: Seed for the random number generator. Using the same seed makes
            the test repeatable, which is useful when debugging a failure.

    Raises:
        AssertionError: If one structure does not survive the round-trip."""
    test_structures()
    rng = random.Random(seed)

    for _ in range(iterations):
        record_count = rng.randint(1, 12)
        records: list[list[str]] = [[] for _ in range(record_count)]
        next_pointer = 1

        for record_index in range(record_count):
            token_count = rng.randint(0, 6)

            for _ in range(token_count):
                can_add_pointer = next_pointer < record_count
                if can_add_pointer and rng.random() < 0.3:
                    records[record_index].append("@" + to_address(next_pointer))
                    next_pointer += 1
                    continue

                name = rng.choice(TYPE_NAMES + ["Foo", "X" * rng.randint(1, 40)])
                if rng.random() < 0.3:
                    name += ":" + str(rng.randint(2, 300))
                records[record_index].append(name)

        structure = "|".join(
            f"{to_address(index)}={','.join(tokens)}"
            for index, tokens in enumerate(records)
        )

        decoded = unoptimize_path(optimize_path(structure))
        assert decoded == structure, (
            f"Round-trip mismatch:\n"
            f"Original: {structure}\n"
            f"Decoded:  {decoded}"
        )

    print(f"PASS: {iterations:,} randomized array structures round-tripped successfully.")
    print("      Covered known types, array counts, pointers, and unknown ESC tokens.")
    print("      Struct-specific cases were tested separately above.")


def parse_arguments() -> argparse.Namespace:
    """Read command-line options supplied when the script is launched.

    argparse is Python's standard library for command-line arguments. It
    automatically generates the --help page and validates option values.

    Returns:
        An argparse.Namespace containing the selected mode and test settings."""
    parser = argparse.ArgumentParser(
        description="Generate and validate the StructureCodec static Huffman table."
    )

    mode = parser.add_mutually_exclusive_group()
    mode.add_argument(
        "--luau",
        action="store_true",
        help="Print TYPE_NAMES and CODE_LENGTHS as Luau constants.",
    )
    mode.add_argument(
        "--test",
        action="store_true",
        help="Run randomized codec round-trip tests.",
    )
    mode.add_argument(
        "--stats",
        action="store_true",
        help="Display Huffman statistics and compression examples (default).",
    )

    parser.add_argument(
        "--iterations",
        type=int,
        default=5_000,
        help="Number of randomized tests to run with --test (default: 5000).",
    )
    parser.add_argument(
        "--seed",
        type=int,
        default=7,
        help="Random seed used by --test (default: 7).",
    )

    return parser.parse_args()


def main() -> None:
    """Choose and run the requested command-line operation.

    This is the script's entry point. It selects one of three modes:
    print Luau constants, run randomized tests, or show statistics."""
    args = parse_arguments()

    if args.iterations <= 0:
        raise SystemExit("--iterations must be greater than zero.")

    if args.luau:
        print_luau_constants()
    elif args.test:
        run_randomized_tests(iterations=args.iterations, seed=args.seed)
    else:
        print_statistics()


if __name__ == "__main__":
    main()
