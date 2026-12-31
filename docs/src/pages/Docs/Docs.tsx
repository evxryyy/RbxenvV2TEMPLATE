 import styles from "./Docs.module.css";
 import {ShellCommandBar} from "../../components/common.tsx";

export default function DocumentationPage() {
    return (
        <div className="w-full min-w-0">
            <header className={styles.docHeader}>
                <h1 className={styles.title}>Getting Started</h1>
                <section className={styles.overviewLabel}>
                    {/* Presentation */}
                    <span>
                        <b className={"text-white font-mono"}>RbxEnv</b> is a modular ecosystem of libraries 
                        and tools for Roblox development, I'm building it to make common development tasks easier 
                        to handle through focused APIs, reusable implementations, and support for both{" "}
                        <b className={"text-white font-mono"}>Luau</b> and{" "} 
                        <b className={"text-white font-mono"}>Roblox-ts</b>
                        <br/><br/>
                        <b className={"text-white font-mono"}>RbxEnv-v2</b> is a continuation of the original project,
                        with a stronger focus on clear responsibilities, maintainability, and consistent integration.
                        Rather than requiring you to build your game around a single framework, the goal is to let you
                        choose the tools that fit your project and use them alongside your existing code.
                    </span>
                    <div className={"w-full  h-0.5 bg-zinc-500 rounded-xl my-4"}></div>

                    {/* Understanding the ecosystem/project */}
                    <span>
                        <b className={"text-white text-xl"}>
                            Understanding the ecosystem</b>
                        <br/><br/>
                        <b className={"text-white font-mono"}>RbxEnv</b>{" "}
                        is the overall project, not the name of a single packages,
                        Each library addresses a particular area of development and
                        has its own API, requirements, and documentation.
                        You do not need to install the entire ecosystem to use one
                        library. Start with the package that solves your immediate
                        problem, read its overview, and follow its installation
                        instructions.
                        The ecosystem is still under development. Bitstream is
                        currently the package implemented in this repository and
                        the main focus of stabilization. Other library from the original{" "}
                        <b className={"text-white font-mono"}>RbxEnv</b>{" "}
                        should not be assumed to have been migrated to v2 or to be compatible
                        with its APIs
                    </span>
                    <div className={"w-full  h-0.5 bg-zinc-500 rounded-xl my-4"}></div>

                    {/* Languages Supported */}
                    <span>
                        <b className={"text-white text-xl"}>
                            Luau & roblox-ts</b>
                        <br/><br/>
                        <b className={"text-white font-mono"}>RbxEnv</b>{" "}
                        libraries use Luau for their Roblox runtime implementation. Where provided TypeScript declarations
                        expose those APIs to roblox-ts projects without requiring a seperate TypeScript implementation
                        For Luau development, you work directly with library's modules. For roblox-ts development,
                        you use the package through its declarations and your normal compilation workflow.
                        The objective is to make the same underlying functionality accessible from both languages.
                        Examples may differ in syntax, but the runtime behavior should follow the same contract.
                        Check the documentation of each package for its supported installation methods and
                        language-specific details.
                    </span>
                    <div className={"w-full  h-0.5 bg-zinc-500 rounded-xl my-4"}></div>

                    {/* Requirements */}
                    <span>
                        <b className={"text-white text-xl"}>
                            Before you begin</b>
                        <br/><br/>
                        For development involving Roblox APIs, you will need Roblox Studio to run and validate your code.
                        An external editor such as{" "}
                        <code className={"text-white font-sans font-light"}>JetBrain Rider</code>{" "}
                        can be used to edit the source, but a standalone Luau runtime does not provide every Roblox data
                        types or engine features. If you use roblox-ts, you will also need a working roblox-ts project, a
                        compatible  <code className={"text-white font-sans font-light"}>Node.js</code>{" "} version, and a
                        package manager such as <code className={"text-white font-sans font-light"}>npm</code>{" "}.
                        Git and the repository's development dependencies are only necessary if you want to build packages from source or
                        contribute. You do not need to clone the repository simply to consume a published package.
                    </span>
                    <div className={"w-full  h-0.5 bg-zinc-500 rounded-xl my-4"}></div>

                    {/* Installation tutorial */}
                    <span>
                        <b className={"text-white text-xl"}>
                            Installing a package</b>
                        <br/><br/>
                        Installation is package-specific. Follow the introduction for the library you want to use rather than treating
                        {" "}<b className={"text-white font-mono"}>RbxEnv</b>{" "} as a single dependency. For example,
                        the Bitstream <code className={"text-white font-sans font-light"}>npm</code>{" "} package can be installed
                        in a roblox-ts project with:
                        <br/><br/>
                        <ShellCommandBar 
                            top_nodes={[
                                <p className={"text-white font-sans font-light"}>{'{ }'}</p>,
                                <p className={"text-white font-sans font-light"}>Shell</p>
                            ]} 
                            bottom_nodes={[
                                <p className={"text-yellow-200 font-sans font-light"}>npm</p>,
                                <p className={"text-white font-sans font-light"}>install @rbxts/bitstream</p>
                            ]}
                        />
                        <br/>
                        Wally distribution is planned for Bitstream after it is finalized. Until an official package is available,
                        do not assume a Wally package with a similar name belongs to this project. When adding a dependency, check the
                        version you are installing and use documentation that matches it. The original RbxEnv and v2 are seperate stages of
                        the project; examples from the original repository may use different constructors, naming conventions or data
                        formats.
                    </span>
                    <div className={"w-full  h-0.5 bg-zinc-500 rounded-xl my-4"}></div>

                    {/* Learnings */}
                    <span>
                        <b className={"text-white text-xl"}>
                            Learning a library</b>
                        <br/><br/>
                        Start with the library's overview to understand the problem it solves, its main concepts, and its limitations.
                        Then follow its installation guide and try a small example before integrating it into a larger system.
                        A useful first integration should answer three questions:{" "}
                        <code className={"text-white font-sans font-light"}>
                            What does the library expect, what does it return, and which responsibilities remain in your own codes?
                        </code>{" "}
                        <br/>
                        For a serializer, that includes understanding the data layout and precision requirements. For
                        any future library, the same principle applies: learn its contract rather than relying only on an
                        example that happens to run. Keep your first test small enough to inspect. Once it behaves as expected,
                        expand it to cover the values and conditions your application will actually encounter.
                    </span>
                    <div className={"w-full  h-0.5 bg-zinc-500 rounded-xl my-4"}></div>

                    {/* Working with it */}
                    <span>
                        <b className={"text-white text-xl"}>
                            Working with a project in development</b>
                        <br/><br/>
                        <b className={"text-white font-mono"}>RbxEnv-v2</b>{" "}
                        is not yet a finished migration of the original ecosystem. APIs, declarations, tooling,
                        and distribution methods may evolve while packages are being stabilized.
                        Before updating a dependency, review the release notes and check whether the changes affect
                        your usage. Test updates in your own project, particularly when a library interacts with
                        saved data, network messages, or other persistent contracts. Pinning dependency
                        versions and keeping a small set of integration tests makes upates easier to evaluate.
                        A successful build is useful, but it does not replace checking behavior in
                        {" "}<p className={"text-white font-sans font-light"}>Roblox Studio.</p>
                    </span>
                    <div className={"w-full  h-0.5 bg-zinc-500 rounded-xl my-4"}></div>

                    {/* Building */}
                    <span>
                        <b className={"text-white text-xl"}>
                            Building from source</b>
                        <br/><br/>
                        If you want to inspect an implementation, test an unpublished change, or contribute, clone
                        the repository:
                        <br/><br/>
                        <ShellCommandBar 
                            top_nodes={[
                                <p className={"text-white font-sans font-light"}>{'{ }'}</p>,
                                <p className={"text-white font-sans font-light"}>Shell</p>
                            ]} 
                            bottom_nodes={[ 
                                <div className={"flex flex-col gap-1"}>
                                    <div className={"flex flex-row gap-1 text-sm items-center whitespace-nowrap"}>
                                        <p className={"text-yellow-200 font-sans font-light"}>npm</p>
                                        <p className={"text-white font-sans font-light"}>
                                            clone https://github.com/evxryyy/RbxenvV2TEMPLATE.git
                                        </p>
                                    </div>
                                    <div className={"flex flex-row gap-1"}>
                                        <p className={"text-yellow-200 font-sans font-light"}>cd</p>
                                        <p className={"text-white font-sans font-light"}>RbxenvV2TEMPLATE</p>
                                    </div>
                                </div>
                            ]}
                        />
                        <br/>
                        The repository and individual packages have separate dependency manifests. Install
                        dependencies for the parts you are working on:
                        <br/><br/>
                        <ShellCommandBar
                            top_nodes={[
                                <p className={"text-white font-sans font-light"}>{'{ }'}</p>,
                                <p className={"text-white font-sans font-light"}>Shell</p>
                            ]}
                            bottom_nodes={[
                                <div className={"flex flex-col gap-1"}>
                                    <div className={"flex flex-row gap-1 text-sm items-center whitespace-nowrap"}>
                                        <p className={"text-yellow-200 font-sans font-light"}>npm</p>
                                        <p className={"text-white font-sans font-light"}>ci</p>
                                    </div>
                                    <div className={"flex flex-row gap-1"}>
                                        <p className={"text-yellow-200 font-sans font-light"}>cd</p>
                                        <p className={"text-zinc-500 font-sans font-light"}>--prefix</p>
                                        <p className={"text-white font-sans font-light"}>src/Bitstream ci</p>
                                    </div>
                                </div>
                            ]}
                        />
                        <br/>
                        For Bitstream, you can then build the package or create a local archive:
                        <br/><br/>
                        <ShellCommandBar
                            top_nodes={[
                                <p className={"text-white font-sans font-light"}>{'{ }'}</p>,
                                <p className={"text-white font-sans font-light"}>Shell</p>
                            ]}
                            bottom_nodes={[
                                <div className={"flex flex-col gap-1"}>
                                    <div className={"flex flex-row gap-1 text-sm items-center whitespace-nowrap"}>
                                        <p className={"text-yellow-200 font-sans font-light"}>npm</p>
                                        <p className={"text-white font-sans font-light"}>run build:bitstream</p>
                                    </div>
                                    <div className={"flex flex-row gap-1"}>
                                        <p className={"text-yellow-200 font-sans font-light"}>npm</p>
                                        <p className={"text-white font-sans font-light"}>run pack:bitstream</p>
                                    </div>
                                </div>
                            ]}
                        />
                        <br/>
                        Build before packing so the archive contains the current output. Creating
                        a local archive does not publish the package, it lets you install and test
                        that build in a separate consuming project.
                    </span>
                    <div className={"w-full  h-0.5 bg-zinc-500 rounded-xl my-4"}></div>

                    {/* Issues/Contributing */}
                    <span>
                        <b className={"text-white text-xl"}>
                            Reporting issues and contributing</b>
                        <br/><br/>
                        Bug reports are most useful when they include the package version, the language you are
                        using, a minimal reproduction, and the difference between the expected and actual result.
                        For features requests, describe the problem you want to solve and why the current API does
                        not cover it. A concrete use case is more useful than a proposed function name alone.
                        Contributions do not have to introduce a new feature. A reproducible test, a clearer example,
                        or a correction to a declaration can improve the reliability of the ecosystem just as much.
                    </span>
                    <div className={"w-full  h-0.5 bg-zinc-500 rounded-xl my-4"}></div>

                    {/* Direction */}
                    <span>
                        <b className={"text-white text-xl"}>
                            Where to go next</b>
                        <br/><br/>
                        If you are here to use <b className={"text-white font-mono"}>Bitstream</b>,{" "}
                        continue with its overview to learn about numeric formats, direct buffer operations, and 
                        schema-based serialization. For other packages, use their own documentation as they become 
                        available in v2.
                    </span>
                    <div className={"w-full  h-0.5 bg-zinc-500 rounded-xl my-4"}></div>
                    
                    {/* Desktop only */}
                    <p className="hidden md:block">
                        If you are viewing this documentation on a desktop device, use the navigation sidebar on the left or the search bar in the top-right corner to explore available frameworks.
                        Each module includes complete installation guides, full API specifications, and reproducible benchmark suites.
                    </p>

                    {/* Mobile only */}
                    <p className="block md:hidden">
                        If you are browsing from a mobile device, use the search bar at the top to quickly navigate through frameworks, installation guides, complete API references, and benchmark data.
                    </p>
                </section>
            </header>
        </div>
    );
}