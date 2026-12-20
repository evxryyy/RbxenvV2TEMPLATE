# Enumeration table guide

`BuildEnumerationTable.py` prints the `BitstreamEnumeration` type-name-to-ID mapping in Luau or TypeScript syntax. It helps keep the runtime table in `Enumeration.luau` and its declaration in `Enumeration.d.ts` aligned.

## Requirements

Use Python 3.10 or newer. No third-party packages are needed; the script uses the standard library.

All commands below run from the repository root. On Windows, you can replace `python` with `py` if you use the Python launcher.

## Commands

```sh
# Show available options
python src/Bitstream/tools/BuildEnumerationTable.py --help

# Print the TypeScript interface
python src/Bitstream/tools/BuildEnumerationTable.py --ts

# Print the Luau table — read the warning below before using its output
python src/Bitstream/tools/BuildEnumerationTable.py --luau

# Print both formats, separated by a divider
python src/Bitstream/tools/BuildEnumerationTable.py
```

`--luau` and `--ts` are mutually exclusive. The script only prints to the terminal: it does not edit the framework, build the package, or validate the generated tables against the source files.

## Current warning: Luau output

The current `showLuauFormat()` implementation increments `index` after the loop instead of inside it. As a result, every generated Luau entry receives `0x0`:

```lua
["I8"] = 0x0,
["I16"] = 0x0,
```

Do not paste this output into `Enumeration.luau`. The default command includes the same affected Luau output. The TypeScript mode increments the counter inside its loop and produces sequential IDs, but its output should still be reviewed against the runtime table.

Before relying on Luau generation, the generator needs a separate fix and verification that both modes produce identical name-to-ID mappings. This guide documents the existing behavior; it does not change the script.

## How IDs are assigned

The `TYPE_NAMES` list is the source of the names and their intended order. IDs start at zero and increase by one for each entry:

```ts
interface BitstreamEnumeration {
    I8: 0x0,
    I16: 0x1,
    I24: 0x2,
    // ...
    Region3int16: 0x48,
}
```

The current list contains 73 names, with intended IDs from `0x00` to `0x48`. The number of entries is one greater than the last ID because numbering starts at zero.

The list includes tags such as Color3 and ColorSequence. A tag being present does not by itself mean the corresponding type is supported by the current public API or covered by the test suites. Do not remove existing tags merely to hide a deprecated feature: doing so would shift subsequent IDs.

## Updating the tables safely

1. Review `TYPE_NAMES` in `BuildEnumerationTable.py`. Append new names rather than reordering existing entries if existing IDs must remain stable.
2. Generate the TypeScript output with `--ts` and review the IDs.
3. After the Luau generator warning above has been resolved, generate and review the Luau output too.
4. Update only the relevant table/interface in:
   - [`../src/packages/Enumeration.luau`](../src/packages/Enumeration.luau): `Enumeration.BitstreamEnumeration`.
   - [`../src/packages/Enumeration.d.ts`](../src/packages/Enumeration.d.ts): `interface BitstreamEnumeration`.
5. Preserve the rest of those files, including SchemaBuilder declarations and `this: void` annotations. The generator does not produce a complete Enumeration module or declaration file.
6. Check the matching type descriptors, sizes, writers, and readers when introducing a type. Adding an enumeration entry alone does not implement it.
7. Review the [Huffman table guide](HuffmanTable.md) and keep the Huffman generator's type list and runtime codec mapping consistent. Enumeration generation does not regenerate Huffman constants.
8. Build the package and validate the affected behavior in Roblox Studio before proposing a merge.

## Compatibility

Enumeration IDs are used in serialized data, so changing an existing mapping can break previously written buffers. Removing or inserting names in the middle of the list renumbers later entries. Treat intentional changes to existing IDs as format changes requiring an explicit compatibility plan.

The two Python generators have separate `TYPE_NAMES` lists. Updating one does not update the other, the Luau runtime, or the TypeScript declarations automatically.

## Troubleshooting

- If `python` is not recognized, try `py` on Windows and verify your Python installation.
- If the script cannot be found, run the commands from the repository root or adjust the path.
- If every Luau ID is `0x0`, this is the generator issue described above, not a terminal or hexadecimal-display problem.
- If the generated names differ from the runtime, compare the lists before copying anything. Do not replace the full module with generated output.

[Back to tools](README.md)
