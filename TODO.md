# RbxEnv v2.0 — TODO

I'm currently focusing on Bitstream: improving its documentation, making the framework more stable and maintainable, and checking that its supported types work correctly from both Luau and roblox-ts.

This is a working checklist, not a release schedule. I'll update it as changes are completed and validated.

## Completed

- [x] Validate the current reader test cases in Roblox Studio: 175 passed, 0 failed.
- [x] Fix the negative F16 encoding and NaN decoding issues found during testing.
- [x] Correct the CFrame precision tolerances and Region3 comparisons in the reader tests.

These results are a useful checkpoint. They don't mean every edge case or every integration has already been tested.

## Documentation

I want the Bitstream documentation to be easier to follow, whether you're discovering the framework or checking a specific type.

- [ ] Continue and improve the Bitstream documentation.
- [ ] Review examples against the current API so they show the correct reading and writing calls.
- [ ] Explain offsets, string lengths, and precision differences where they affect usage.
- [ ] Add practical examples that help people get started and avoid common mistakes.

## Framework stability and maintainability

I'm continuing work on Bitstream itself, with a focus on reliable behavior and code that's straightforward to understand and maintain.

- [ ] Continue reviewing and improving the framework's implementation.
- [ ] Investigate any remaining issues with reading or writing supported types.
- [ ] Keep fixes focused and add regression cases when a bug is found.
- [ ] Keep the implementation, public declarations, and examples consistent as the framework evolves.

## Test coverage and roblox-ts compatibility

I want to check more than whether a package builds: its values and behavior need to stay correct when used in a real project.

- [ ] Expand reading and writing test cases across all supported types.
- [ ] Check boundary values, non-zero offsets, and lossy-format precision where relevant.
- [ ] Test the roblox-ts side and `.d.ts` declarations in a consuming project.
- [ ] Verify iteration, reading, and writing work correctly without type or runtime mismatches.
- [ ] Build and pack a local version, then validate it in Roblox Studio before proposing a release.

## How you can help

Contributions to these tasks are welcome. Documentation corrections, small test cases, and reproducible bug reports are all useful—you don't need to make a large framework change to contribute.

If you find a problem, please include the type involved, a minimal example, the expected result, and the actual result. For a larger task, open an issue or discuss it with me first so we can avoid duplicated work.

When submitting a pull request, explain what you changed and how you validated it. Please only mark a task complete when the relevant work has actually been checked.

See the [README](README.md) for installation, build commands, and contribution guidance.
