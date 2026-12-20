# RbxEnv v2.0 — TODO

I'm currently focusing on Bitstream. The current Luau and roblox-ts test suites both pass, and I'm continuing to improve the documentation and maintain the framework as it evolves.

This is a working checklist, not a release schedule. I'll update it as changes are completed and validated.

## Completed — tests and bug fixes

- [x] Validate the native Roblox Luau reader suite in Studio: 175 passed, 0 failed.
- [x] Validate the TypeScript / roblox-ts integration suite in Studio: 424 passed, 0 failed.
- [x] Test writers and readers across the currently supported types covered by the suites, excluding the removed Color3 and ColorSequence variants.
- [x] Check boundary values, non-zero offsets, precision tolerances, and out-of-bounds reads in the current test cases.
- [x] Test SchemaBuilder Array/Struct descriptors, nested schemas, count patterns, and `encode`/`decode` round-trips.
- [x] Validate the `.d.ts` declarations in a consuming roblox-ts project and fix the issues found, including implicit `self` arguments in Enumeration calls.
- [x] Correct signed I24 decoding and negative F16 encoding/NaN decoding.
- [x] Fix multi-value F24 writes, CFrameF32 offsets, Cubic curve-key tangent offsets, and count-pattern serialization.
- [x] Correct the CFrame precision tolerances and Region3 comparisons in the tests.
- [x] Fix the package entry point so roblox-ts imports the index ModuleScript rather than its parent folder.
- [x] Remove UTF-8 BOMs and add automatic cleanup during build and packaging.
- [x] Build, pack, install, and validate the local package in Roblox Studio.

All bugs identified by these test runs have been addressed. Zero failures in these suites is a validation checkpoint, not a guarantee that every possible edge case has been covered.

## Documentation

I want the Bitstream documentation to be easier to follow, whether you're discovering the framework or checking a specific type.

- [ ] Continue and improve the Bitstream documentation.
- [ ] Review examples against the current API so they show the correct reading and writing calls.
- [ ] Explain offsets, string lengths, and precision differences where they affect usage.
- [ ] Add practical examples that help people get started and avoid common mistakes.

## Ongoing maintenance

- [ ] Continue reviewing Bitstream for stability, performance, and maintainability.
- [ ] Extend regression coverage when new features or bugs are introduced.
- [ ] Keep the implementation, public declarations, and documentation consistent as the framework evolves.

## How you can help

Contributions are welcome, including documentation corrections, additional test cases, and reproducible bug reports. You don't need to make a large framework change to help.

If you find a problem, please include the type involved, a minimal example, the expected result, and the actual result. For a larger task, open an issue or discuss it with me first so we can avoid duplicated work.

When submitting a pull request, explain what you changed and how you validated it. Please only mark a task complete when the relevant work has actually been checked.

See the [README](README.md) for installation, build commands, and contribution guidance.
