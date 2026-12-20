# RbxEnv v2.0

I'm building RbxEnv v2.0, the next version of my Roblox framework ecosystem. My goal is to provide modern, fast, and maintainable frameworks designed for current Roblox Luau and useful for game development.

This project is still in development. I'm currently focusing on **Bitstream**, its documentation, test cases, and stability. The latest reader test run in Roblox Studio passed **75 tests with 0 failures**. There's still more to validate before I consider everything stable.

I plan to keep the previous RbxEnv repository as a public archive.

## Getting started

I recommend cloning the whole repository, then working only on the parts you need:

```sh
git clone https://github.com/evxryyy/RbxenvV2TEMPLATE.git
cd RbxenvV2TEMPLATE
npm install
npm --prefix src/Bitstream install
npm --prefix docs install
```

You'll need Git, Node.js with npm, and Roblox Studio for runtime testing. `node_modules` is not included in a clone; `npm install` installs the dependencies. Each directory above has its own dependencies, including the React, Vite, and Tailwind documentation site in `docs/`.

If an installation is inconsistent, try `npm ci` for the affected directory when its lockfile is up to date. For peer-dependency errors, check the conflicting versions first; use `npm install --legacy-peer-deps` only as a temporary workaround and test the result.

## Working on the project

- `src/` contains the Luau frameworks and their roblox-ts `.d.ts` declarations.
- `docs/` contains the documentation website.
- `_test_/Bitstream/` contains Bitstream tests and development notes.

You can run these commands from the repository root:

```sh
npm run build:bitstream             # Build Bitstream
npm run pack:bitstream              # Create a local package without publishing
npm --prefix docs run dev          # Start the documentation site
npm --prefix docs run build        # Build the documentation site
```

Before submitting a pull request, please build your changes, pack Bitstream **after building**, and test the local archive in your own project. I'd like changes to stay focused, tested, and easy to maintain.

You can also give the source and documentation to coding assistants such as Claude Code as context when using these frameworks. Always review and test the result.

## What's next?

I'm continuing to improve Bitstream, expand its documentation, and validate its stability and roblox-ts compatibility. You can follow the checklist in [TODO.md](TODO.md).

## A note about English

I'm not a native English speaker, so I've used AI to help translate approximately 90% of my wording into English. I've also used AI assistance for documentation, tests, and targeted fixes, which I review and test.

**Discord:** `.evxry.` — please send me a message before sending a friend request!
