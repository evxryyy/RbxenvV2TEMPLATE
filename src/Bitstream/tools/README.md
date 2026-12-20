# Bitstream tools

These tools help generate Bitstream's enumeration and Huffman tables, and keep source files and package output free of UTF-8 BOMs. The Python generators print their output for review; the BOM cleaner modifies matching files in place.

| Tool | Purpose and usage |
| --- | --- |
| [`BuildHuffmanTable.py`](BuildHuffmanTable.py) | Generate, inspect, and test StructureCodec's static Huffman table. See the [Huffman table guide](HuffmanTable.md). |
| [`BuildEnumerationTable.py`](BuildEnumerationTable.py) | Print the type enumeration in Luau or TypeScript syntax. See the [enumeration table guide](EnumerationTable.md), including the current Luau-output warning. |
| [`StripUtf8Bom.cjs`](StripUtf8Bom.cjs) | Remove leading UTF-8 BOMs from `.lua`, `.luau`, and `.ts` files without changing their remaining contents. Run `node src/Bitstream/tools/StripUtf8Bom.cjs` from the repository root. It also runs automatically before/after the package build and before packing. |
| [`StripUtf8Bom.test.cjs`](StripUtf8Bom.test.cjs) | Check the BOM cleaner using temporary fixtures: run `npm --prefix src/Bitstream run test:bom` from the repository root. These are cleaner tests, not framework runtime tests. |

Use Python 3.10+ for the Python tools and Node.js for the `.cjs` tools. Neither set of tools requires additional dependencies for its own execution.
