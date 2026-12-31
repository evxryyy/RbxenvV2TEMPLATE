# StructureCodec Huffman Table Builder

A small Python utility for generating, inspecting, and testing the static Huffman table used by `StructureCodec.luau`.

This guide explains how to run the script, what each command does, and how to use the generated constants safely.

## Table of contents

- [1. Requirements](#1-requirements)
- [2. Project files](#2-project-files)
- [3. Open a terminal](#3-open-a-terminal)
- [4. Run the script](#4-run-the-script)
- [5. Available commands](#5-available-commands)
- [6. Generate the Luau constants](#6-generate-the-luau-constants)
- [7. Run the tests](#7-run-the-tests)
- [8. Understanding the statistics](#8-understanding-the-statistics)
- [9. Use the codec from Python](#9-use-the-codec-from-python)
- [10. How the script works](#10-how-the-script-works)
- [11. Important format compatibility warning](#11-important-format-compatibility-warning)
- [12. Troubleshooting](#12-troubleshooting)

---

## 1. Requirements

The script requires:

- **Python 3.10 or newer**
- A terminal (PowerShell, Command Prompt, or a terminal inside VS Code)
- No third-party Python packages

All imported modules (`argparse`, `heapq`, `random`, `re`, and `collections`) are part of Python's standard library.

### Check your Python installation

Open a terminal and run:

```bash
python --version
```

On some Windows installations, the Python launcher is `py`:

```powershell
py --version
```

You should see Python 3.10 or a newer version.

If neither command is recognized, install Python from [python.org](https://www.python.org/downloads/) and make sure Python is added to your system `PATH`.

## 2. Project files

Place the script somewhere inside your project. For example:

```text
RbxenvV2TEMPLATE/
├── src/
│   └── StructureCodec.luau
└── tools/
    └── BuildHuffmanTable.py
```

The exact folder structure is up to you. The examples below assume that the terminal is opened in the `tools` directory.

> The commands use the filename `BuildHuffmanTable.py`. If you rename the file, replace that name in the commands.

## 3. Open a terminal

In VS Code:

1. Open the folder containing the Python script.
2. Open the terminal with **Terminal → New Terminal**.
3. Move to the directory containing the script if necessary.

For example:

```powershell
cd tools
```

Check that the script is in the current directory:

```powershell
dir
```

On macOS or Linux, use:

```bash
ls
```

## 4. Run the script

The simplest command is:

```bash
python BuildHuffmanTable.py
```

On Windows, this may also work:

```powershell
py BuildHuffmanTable.py
```

With no mode argument, the script displays the Huffman table statistics and several compression examples.

To see the available command-line options:

```bash
python BuildHuffmanTable.py --help
```

## 5. Available commands

The script has three main modes. They are mutually exclusive: use only one mode at a time.

| Command | Purpose |
|---|---|
| `--stats` | Display table statistics and compression examples. This is also the default mode. |
| `--luau` | Print the `TYPE_NAMES` and `CODE_LENGTHS` constants in Luau syntax. |
| `--test` | Run randomized compression/decompression round-trip tests. |

### Display statistics

```bash
python BuildHuffmanTable.py
```

Or explicitly:

```bash
python BuildHuffmanTable.py --stats
```

This displays:

- The maximum Huffman code length.
- The number of entries in the decoding lookup table.
- The code lengths of selected symbols.
- The compressed sizes of several example structures.
- Whether each example can be decoded back to its original text.

### Display the Luau constants

```bash
python BuildHuffmanTable.py --luau
```

This prints two Luau tables:

- `TYPE_NAMES`: the ordered list of supported type names.
- `CODE_LENGTHS`: the Huffman code length associated with every symbol.

See [Generate the Luau constants](#6-generate-the-luau-constants) for how to use this output.

### Run the tests

```bash
python BuildHuffmanTable.py --test
```

This generates 5,000 deterministic random structures by default, compresses each one, decompresses it, and checks that the result exactly matches the original.

A successful run looks like this:

```text
PASS: 5,000 randomized structures round-tripped successfully.
      Covered known types, array counts, and unknown ESC tokens.
```

## 6. Generate the Luau constants

The `--luau` option is intended to synchronize the Python generator with `StructureCodec.luau`.

Run:

```bash
python BuildHuffmanTable.py --luau
```

The output contains the generated `TYPE_NAMES` and `CODE_LENGTHS` tables.

### What should you do with the output?

When a new type is introduced in Bitstream, it must also be registered in the Python Huffman generator and in the
Luau enumeration.

For example, assume that `BulkString` is a new type and that the current last entry in
`Enumeration.BitstreamEnumeration` is `Region3int16 = 0x4E`.

### 1. Add the type to TYPE_NAMES

Open `BuildHuffmanTable.py` and locate the TYPE_NAMES list.

Append the new type at the end of the list:
```py
TYPE_NAMES = """
...
Instance Array Struct Region3int16 BulkString
""".split()
```

**Do not insert new types between existing entries**. The order of TYPE_NAMES determines the internal Huffman symbol mapping.

### 2. Update the type-count assertion

If the script contains an assertion checking the expected number of types, increase its value by one.

For example, if the list contained 79 entries before adding BulkString, it must contain 80 entries afterward:

```py
assert len(TYPE_NAMES) == 80, "TYPE_NAMES must match the Luau enumeration."
```

Remember that the number of entries and the last numeric ID are not the same thing.

With zero-based IDs:

| Number of entries | First ID | Last ID |
|---:|---|---|
| 79 | `0x00` | `0x4E` |
| 80 | `0x00` | `0x4F` |
| 81 | `0x00` | `0x50` |

### 3. Generate the Huffman constants

Once the new type has been added, execute:

```bash
python BuildHuffmanTable.py --luau
```

The generator prints the updated Luau constants:

- `TYPE_NAMES`
- `CODE_LENGTHS`

These tables must be synchronized with the Luau implementation.

The generator automatically derives the internal Huffman symbol IDs from the order of `TYPE_NAMES`. Do not manually assign or reorder these IDs.

### 4. Update `Enumeration.BitstreamEnumeration` and `StructureCodec.CODE_LENGTHS`

Open `Enumeration.BitstreamEnumeration` in the Luau source code.

Append the new type using the next available hexadecimal ID.

For this example, the current last entry is:

```lua
Region3int16 = 0x4E,
```

The new entry must therefore be:

```lua
Region3int16 = 0x4E,
BulkString = 0x4F,
```

The next type added after `BulkString` would use `0x50`.

Hexadecimal values use base 16. If you need to convert decimal values to hexadecimal, you can use:

[RapidTables – Decimal to Hexadecimal Converter](https://www.rapidtables.com/convert/number/decimal-to-hex.html)


Next open `StructureCodec`, for the `CODE_LENGTHS` table, simply copy the output generated by the Python script and replace the existing `CODE_LENGTHS` table with the new one.

---

## 7. Run the tests

The test mode accepts two optional arguments:

- `--iterations`: how many random structures to generate.
- `--seed`: the random seed used to generate those structures.

### Change the number of test iterations

For 10,000 test cases:

```bash
python BuildHuffmanTable.py --test --iterations 10000
```

For 100,000 test cases:

```bash
python BuildHuffmanTable.py --test --iterations 100000
```

More iterations mean more test cases, but also more execution time.

### Change the random seed

```bash
python BuildHuffmanTable.py --test --seed 123
```

A seed makes the random sequence reproducible. If a test fails, rerunning the command with the same seed helps reproduce the same generated input.

You can combine both options:

```bash
python BuildHuffmanTable.py --test --iterations 10000 --seed 123
```

`--iterations` must be greater than zero.

### What is a round-trip test?

A round-trip test checks that encoding and decoding preserve the original data:

```text
Original structure
       |
       v
  Compression
       |
       v
  Binary bytes
       |
       v
 Decompression
       |
       v
Decoded structure
       |
       v
Compare with original
```

The test passes only when the decoded structure is exactly equal to the original structure.

The randomized tests include known types, array counts, pointers, and unknown tokens handled by the `ESC` symbol.

## 8. Understanding the statistics

The default mode prints a report about the generated Huffman table.

### Maximum code length

The maximum number of bits used by any Huffman symbol.

A shorter code generally means that a symbol has a higher configured weight.

### Decode table size

The script builds a lookup table with:

```python
DECODE_TABLE_SIZE = 1 << MAX_CODE_LENGTH
```

The `<<` operator is a bitwise left shift. Shifting `1` left by `n` positions is equivalent to calculating \(2^n\).

For example:

```python
1 << 9
```

is equivalent to:

```python
2 ** 9
```

and produces `512`.

### Symbol code lengths

The report displays the bit length of selected symbols, such as `U8`, `F32`, and `String`.

These lengths are generated from the weights in the script. They are not measured by compressing a real project file.

### Compression examples

Each example displays:

- **Input**: the length of the original structure string, in characters.
- **Output**: the compressed data size, in bytes.
- **Round-trip**: whether decompression reproduces the original structure exactly.

The input and output units are different, so this report is useful for checking the codec but is not a direct character-to-byte ratio comparison.

## 9. Use the codec from Python

The script also exposes two functions that can be imported from another Python file:

- `optimize_path()`: compress a structure string into bytes.
- `unoptimize_path()`: decompress bytes back into a structure string.

For example, create a Python file next to the script:

```python
from BuildHuffmanTable import optimize_path, unoptimize_path

structure = "0A00=U8,String"

# Compress the structure into binary data.
compressed = optimize_path(structure)

# Decode the binary data back into its original structure.
decoded = unoptimize_path(compressed)

print("Original:", structure)
print("Compressed:", compressed)
print("Decoded:", decoded)

assert decoded == structure
```

Run it with:

```bash
python example.py
```

`optimize_path()` returns a Python `bytes` object. `unoptimize_path()` expects compressed bytes produced with the matching Huffman table.

> This Python API is useful for testing the algorithm. It does not replace the Luau implementation inside Roblox.

## 10. How the script works

The script follows a generation and validation pipeline.

### Step 1 — Define the symbols

`TYPE_NAMES` contains the supported Bitstream type names.

Each type receives a numeric symbol ID through `TYPE_ID`.

The order is important because the decoder uses the same order to map symbol IDs back to type names.

### Step 2 — Configure the weights

`WEIGHTS` contains the estimated frequency of each symbol.

For example, a symbol with a high weight is treated as more common and will generally receive a shorter Huffman code.

The weights are configured in:

- `SPECIAL_WEIGHTS`
- `DIGIT_WEIGHTS`
- `COMMON_TYPE_WEIGHTS`

Types not explicitly listed in `COMMON_TYPE_WEIGHTS` receive the default weight of `3`.

### Step 3 — Generate Huffman code lengths

`build_huffman_lengths()` constructs the Huffman tree using a min-heap.

The result is stored in `LENGTHS`, then converted into the ordered `CODE_LENGTHS` list.

### Step 4 — Generate canonical codes

`build_canonical_codes()` generates the actual Huffman bit patterns from the code lengths.

The codes are bit-reversed to match the codec's least-significant-bit-first (LSB-first) bit-writing convention.

### Step 5 — Build the decoding lookup table

`DECODE_TABLE` allows the decoder to identify symbols efficiently from the bits currently available in its accumulator.

### Step 6 — Encode and decode structures

The encoder converts structure tokens into symbols and writes their Huffman codes into a byte stream.

The decoder reads that stream and reconstructs the original records and tokens.

### Step 7 — Validate the result

The statistics mode checks several fixed examples.

The test mode checks thousands of randomly generated examples.

## 11. Important format compatibility warning

**Do not change the symbol order or weights casually.**

The weights determine the Huffman code lengths. Those lengths determine the actual bit codes.

Changing the weights can therefore change the binary representation of a structure, even when the structure itself has not changed.

The symbol order is also part of the format because it determines the mapping between type names and symbol IDs.

If you change either of these:

1. Regenerate the Luau constants with `--luau`.
2. Update the matching constants in `StructureCodec.luau`.
3. Verify that the Python and Luau implementations use the same symbol order and bit conventions.
4. Run the available tests on both sides.
5. Treat the change as a serialization format version change.

Previously encoded buffers may no longer be readable with the new table. If compatibility with old buffers is required, keep the old table available and introduce an explicit format version or another migration strategy.

## 12. Troubleshooting

### `python` is not recognized

Try the Windows Python launcher:

```powershell
py BuildHuffmanTable.py
```

If that also fails, install Python and enable the option that adds it to `PATH`.

### `No such file or directory`

The terminal is probably not in the folder containing the script.

Check the current directory and use `cd` to navigate to the correct location.

### The Luau output does not match the current constants

Check that:

- You ran the intended version of the Python script.
- You copied both generated tables.
- You did not change the order of the entries.
- The Luau implementation uses the same symbol IDs and bit order.

### A randomized test fails

Run the test again with the same seed to reproduce the failure:

```bash
python BuildHuffmanTable.py --test --seed 7
```

If you changed the seed, use that same value again when reproducing the issue.

---

## Quick reference

| Goal | Command |
|---|---|
| Show statistics | `python BuildHuffmanTable.py` |
| Show statistics explicitly | `python BuildHuffmanTable.py --stats` |
| Generate Luau constants | `python BuildHuffmanTable.py --luau` |
| Run default tests | `python BuildHuffmanTable.py --test` |
| Run 10,000 tests | `python BuildHuffmanTable.py --test --iterations 10000` |
| Use a fixed seed | `python BuildHuffmanTable.py --test --seed 123` |
| Show help | `python BuildHuffmanTable.py --help` |