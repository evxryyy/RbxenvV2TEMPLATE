# RbxEnv v2.0

I'm building RbxEnv v2.0, the next generation of my Roblox framework ecosystem. My goal is to provide modern, fast, and maintainable frameworks designed for current Roblox Luau, with practical tools that make game development easier.

This repository started as a template and is still under development. I'm currently focusing on Bitstream, its documentation, its test cases, and its stability. APIs and tooling may still change while I work toward a more complete ecosystem.

I plan to keep the previous RbxEnv repository as a public archive. This repository is where I'm continuing development for v2.0.

[Getting started](#getting-started) · [Development](#development) · [Contributing](#contributing) · [TODO list](TODO.md)

## What's in this repository?

I'm keeping the source, declarations, documentation, and tests together so changes can be reviewed and validated in the same place.

| Path | Contents |
| --- | --- |
| `src/` | Luau frameworks and modules, alongside their roblox-ts `.d.ts` declarations. |
| `src/Bitstream/` | The Bitstream package, its build configuration, and its tools. |
| `docs/` | The documentation website, built with React, Vite, TypeScript, and Tailwind CSS. |
| `_test_/Bitstream/` | Bitstream test scripts and earlier development notes. |
| `TODO.md` | The current priorities and a checklist you can contribute to. |

Bitstream is the framework currently present here. I'm prioritizing a reliable implementation, clear documentation, and useful tests rather than treating the current state as a finished release.

## Getting started

### What you'll need

- Git to clone the repository and contribute changes.
- A recent Node.js LTS version compatible with the packages in the repository, with npm installed.
- Roblox Studio to validate code that depends on Roblox types and APIs.

### Clone the repository

```sh
git clone https://github.com/evxryyy/RbxenvV2TEMPLATE.git
cd RbxenvV2TEMPLATE
```

If you want to contribute through a fork, clone your fork instead.

I recommend keeping the whole repository, even if you're only working on one part. You don't need to change everything: focus on the framework, tests, or documentation relevant to your contribution.

### Install dependencies

Run these commands from the repository root:

```sh
# Repository-level tools
npm install

# Bitstream dependencies
npm --prefix src/Bitstream install

# Documentation website dependencies
npm --prefix docs install
```

It's normal for `node_modules` to be missing after cloning: dependencies aren't stored in Git. The command to install them is `npm install`, not `node install`.

These directories have separate package manifests and lockfiles. Installing at the root doesn't install Bitstream's dependencies or the documentation site's React, Vite, and Tailwind dependencies.

### If installation fails

First, check the error message and your Node.js/npm versions:

```sh
node --version
npm --version
```

Make sure you're installing dependencies for the directory you're trying to build. If an existing installation is inconsistent and its lockfile is up to date, you can use a clean installation:

```sh
npm ci
npm --prefix src/Bitstream ci
npm --prefix docs ci
```

Run only the commands needed for the affected directories. `npm ci` replaces the existing `node_modules` for that package and requires its manifest and lockfile to match. Use `npm install` when intentionally changing dependencies.

For peer-dependency conflicts, check the incompatible versions first. As a temporary workaround, you can use `npm install --legacy-peer-deps` in the affected directory, or `npm --prefix docs install --legacy-peer-deps` for the documentation site. This bypasses compatibility checks; it doesn't fix the underlying conflict, so test the result and review lockfile changes.

Please avoid forcing installations or adding unrelated packages just to silence an error.

## Development

### Commands from the repository root

You don't need to keep switching directories to run the package scripts:

| Task | Command |
| --- | --- |
| Build Bitstream | `npm run build:bitstream` |
| Create a local Bitstream package | `npm run pack:bitstream` |
| Watch Bitstream while editing | `npm --prefix src/Bitstream run watch` |
| Start the documentation website | `npm --prefix docs run dev` |
| Build the documentation website | `npm --prefix docs run build` |
| Lint the documentation website | `npm --prefix docs run lint` |
| Preview the built documentation website | `npm --prefix docs run preview` |

You can find the root shortcuts in [`package.json`](package.json), and the package-specific scripts in [`src/Bitstream/package.json`](src/Bitstream/package.json) and [`docs/package.json`](docs/package.json).

### Test a version before publishing

For Bitstream changes, I recommend building and creating a local package before proposing a merge:

```sh
npm run build:bitstream
npm run pack:bitstream
```

Build first: the current pack command packages the existing `out/` contents without rebuilding them. Otherwise, your archive could contain an older build.

The pack command creates a `.tgz` archive inside `src/Bitstream/`. It doesn't publish anything to npm. You can install that archive in a separate consuming project to test the version you're working on:

```sh
# Run this in your consuming project and use the actual archive path.
npm install /absolute/path/to/your-package.tgz
```

Check both compilation and behavior in Roblox Studio. Please don't commit generated output, package archives, or `node_modules`.

### Runtime tests

I've validated both test suites in Roblox Studio:

| Test suite | Passed | Failed |
| --- | --- | --- |
| Native Roblox Luau reader tests | 175 | 0 |
| TypeScript / roblox-ts integration tests | 424 | 0 |

The roblox-ts suite covers writers, readers, SchemaBuilder, and `encode`/`decode`, including nested schemas, count patterns, boundary values, non-zero offsets, and precision checks. All bugs identified by these test runs have been fixed, and both suites now complete with zero failures.

These results validate the scenarios covered by the suites; they aren't a guarantee that every possible input or integration is bug-free.

Bitstream tests and notes are in `_test_/Bitstream/`. Roblox-dependent tests need to run in Studio, not Node.js. When adding or fixing a type, please include a test that checks the value written and the value read back, with an appropriate precision tolerance where the format is lossy.

I've also tested the local package in a consuming roblox-ts project, checking the `.d.ts` declarations against runtime behavior. I'll keep extending regression coverage as Bitstream evolves.

## Contributing

Contributions are welcome, including documentation improvements, bug reports, test cases, and focused framework changes. You don't need to work on the entire ecosystem to help.

I keep the current priorities in [TODO.md](TODO.md). If you'd like to take on a larger change, please open an issue or discuss it with me first so we can agree on the direction before you spend time implementing it.

Before opening a pull request, please:

- Explain what you changed and why.
- Keep the change focused and easy to review.
- Keep the Luau implementation and `.d.ts` declarations consistent when changing an API.
- Build the affected package and run the relevant tests.
- For package changes, test a freshly built local archive in a consuming project.
- For documentation-site changes, run the site's build and lint commands.
- Mention what you tested, the results, and anything you couldn't validate.
- Update documentation or the TODO checklist when relevant.

I'm aiming for frameworks that are fast, stable, and straightforward to maintain. Clear explanations and reproducible tests help just as much as new features.

## Working with coding assistants

You can give these frameworks' source and documentation to coding assistants such as Claude Code as context for your Roblox projects. I recommend using the actual APIs and examples rather than letting an assistant guess how a framework works. Always review generated changes and test them in Studio.

## A note about English

I'm not a native English speaker, so I've used AI to help translate approximately 90% of my wording into English. I've also used AI assistance for documentation, tests, and targeted fixes, which I review and test.

## Contact

You can contact me on Discord: `.evxry.`.

Please send me a message before sending a friend request!
