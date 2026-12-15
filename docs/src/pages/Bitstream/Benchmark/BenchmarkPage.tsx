import {
    ChevronUp,
} from "lucide-react";

import {
    useState
} from "react";

import styles from "./BenchmarkPage.module.css"
import {BenchmarkMetrics, BenchmarkResultTable} from "../../../components/Bitstream/Benchmark/BenchmarkComponent.tsx";

interface ModeListProps {
    title : string,
    content : React.ReactNode
}

interface IndexListProps {
    titles: string[],
    contents: string[]
}


function ModeList({title,content}: ModeListProps) {
    const [state, setState] = useState<boolean>(true);
    return (
        <div className={"flex flex-col mb-4 leading-relaxed"}>
            <div className={"flex flex-row mb-2"}>
                <ChevronUp className={"cursor-pointer"} onClick={() => setState(!state)}/>
                <p className={"leading-relaxed"}>
                    <b>{title}</b>
                </p>
            </div>
            <div className={`flex flex-col pl-4 ${state ? "block" : "hidden"}`}>
                <ul>
                    <li>
                        {content}
                    </li>
                </ul>
            </div>
        </div>)
}

function IndexList({titles,contents} : IndexListProps) {
    return titles.map((title,i) => (
        <ul className="list-disc pl-5 space-y-2">
            <li>
                <strong className="font-semibold">{title}:</strong>{" "}
                {contents[i]}
            </li>
        </ul>
    ))
}

export default function BenchmarkPage() {
    return (
        <div className={`w-full min-w-0`}>
            <header className={styles.header}>
                <p className={styles.title}>Writer Performance Benchmark</p>
                <div className={styles.overviewLabel}>
                    <p className={"leading-relaxed"}>
                        This benchmark evaluates the performance of every available Writer serialization function in Rbxenv/Bitstream. 
                        Its purpose is to provide a detailed overview of serialization costs, memory usage,
                        and the performance impact of reusing a Writer instance instead of creating a new one for every operation.
                        <div className={"w-full  h-0.5 bg-zinc-500 rounded-xl my-4"}></div>
                        The benchmark covers primitive data types, numeric representations, strings, booleans, 
                        Roblox data types, geometric structures, sequences, and dynamically dispatched serialization functions. 
                        Each function is tested using a predefined input value, allowing the results to be reproduced and compared across 
                        different implementations and optimization iterations.
                        <br/><br/>
                        All measurements are performed with <b>100,000</b> iterations per function, with Safe Verification and Auto Allocation disabled. 
                        This isolates the execution overhead of Writer initialization and serialization without introducing additional verification or allocation mechanisms.
                        <br/><br/>
                        <b>Benchmark Methodology</b>
                        <br/>
                        Each serialization function is evaluated using two different execution modes: Init and Reuse.
                        <br/><br/>
                        <ModeList
                            title={"1. Init Mode"} 
                            content={
                                <span className={"leading-relaxed"}>
                                    In Init mode, a new Writer instance is created immediately before every serialization operation.
                                    <br/><br/>
                                    <div className={"flex flex-col gap-2"}>
                                        For each iteration, the benchmark:
                                        <ul className={"pl-4"}>
                                            <li>
                                                <p>1. Initializes a new Writer with a buffer sized to hold exactly one serialized value.</p>
                                            </li>
                                            <li>
                                                <p>2. Disables Auto Allocation and Safe Verification.</p>
                                            </li>
                                            <li>
                                                <p>3. Executes the corresponding serialization function.</p>
                                            </li>
                                            <li>
                                                <p>4. Discards the Writer instance before proceeding to the next iteration.</p>
                                            </li>
                                        </ul>
                                    </div>
                                </span>}
                        />
                        <ModeList
                            title={"2. Reuse Mode"}
                            content={
                                <span className={"leading-relaxed"}>
                                    In Reuse mode, a single Writer instance is created before the benchmark begins and reused for all 100,000 iterations.
                                    <br/><br/>
                                    Its buffer is preallocated to hold exactly the total number of bytes required by all serialized values.
                                    The Writer offset advances after every operation, ensuring that each iteration writes to a new position rather than overwriting previously serialized data.
                                    <br/><br/>
                                    This approach eliminates repeated Writer initialization and isolates the cost of executing serialization functions on an existing instance.
                                    <br/><br/>
                                    It also represents a more efficient usage pattern for applications that serialize multiple values into the same buffer.
                                </span>}
                        />
                        <div className={"w-full  h-0.5 bg-zinc-500 rounded-xl my-4"}></div>
                        <span className={"leading-relaxed"}>
                            <p><b className={"text-2xl"}>Input and Data Coverage</b></p>
                            <br/>
                            Every serialization function is tested with a predefined input representative of its corresponding data type.
                            <br/><br/>
                            The benchmark includes the following categories:
                            <br/><br/>
                            <IndexList 
                                titles={[
                                    "Integers",
                                    "Floating-point values",
                                    "Strings",
                                    "Booleans",
                                    "Vectors",
                                    "CFrames",
                                    "UI data types",
                                    "Regions",
                                    "Enums",
                                    "Curve keys",
                                    "Sequences",
                                    "Numeric ranges",
                                    "Dynamic dispatchers",
                                ]}
                                contents={[
                                    "Signed and unsigned integer serialization, ranging from 1-bit and 8-bit representations up to 54-bit representations.",
                                    "Custom F8, F16 and F24 formats, alongside standard F32 and F64 representations.",
                                    "Standard string serialization and length-prefixed strings, including a 200-character input.",
                                    "Single-bit boolean serialization and eight-element boolean arrays.",
                                    "Vector2 and Vector3 serialization using floating-point, signed integer, unsigned integer, and default representations.",
                                    "Quaternion, F24, F32, quantized, and F64 representations.",
                                    "UDim, UDim2, Color3, and Rect.",
                                    "Region3 serialization using standard, quaternion, CFrame, quantized, and integer-based representations.",
                                    "EnumItem serialization.",
                                    "RotationCurveKey and FloatCurveKey serialization with their different supported encoding options.",
                                    "ColorSequence and NumberSequence serialization, including multiple floating-point precision options.",
                                    "NumberRange serialization using standard, F16, F24, and F64 representations.",
                                    "Int, UInt, and Float serialization, where the representation is selected according to the provided value.",
                                ]}/>
                            <br/><br/>
                            The complete input values are documented alongside each benchmark result to make the measurements transparent and reproducible.
                        </span>
                        <div className={"w-full h-0.5 bg-zinc-500 rounded-xl my-4"}></div>
                        <span className={"leading-relaxed"}>
                            <b className={"text-2xl"}>Memory Usage and Serialized Size</b>
                            <br/><br/>
                            In addition to execution time, the benchmark records the number of bytes written by each serialization function.
                            <br/><br/>
                            The <b>B/op</b> column represents the number of bytes required to serialize a single value, 
                            while B total represents the total amount of data written over 100,000 iterations.
                            <br/><br/>
                            For example, an I32 value requires 4 bytes per operation, resulting in 400,000 bytes written over the entire benchmark.
                            <br/><br/>
                            Serialized sizes are obtained from <b>Constants.REQUIRED_BYTES</b>. 
                            For dynamically dispatched functions, where the required size depends on the input value, 
                            the benchmark performs a preliminary serialization on a temporary Writer and measures the resulting offset.
                            <br/><br/>
                            A validation step also compares the expected serialized size against the actual Writer offset after serialization. 
                            If the values differ, the benchmark reports the discrepancy in the note column.
                            <br/><br/>
                            This verification ensures that the Reuse benchmark does not silently overwrite previously serialized values because of an incorrect size assumption.
                        </span>
                        <div className={"w-full  h-0.5 bg-zinc-500 rounded-xl my-4"}></div>
                        <span className={"leading-relaxed"}>
                            <b className={"text-2xl"}>Understanding the Results</b>
                            <br/><br/>
                            The benchmark reports the following metrics:
                            <BenchmarkMetrics/>
                            <br/><br/>
                            The <b>Init/Reuse</b> ratio is calculated using the following formula:
                            <br/><br/>
                            <b>Init Time / Reuse Time</b>
                            <br/>
                            A ratio greater than <b>1.0x</b> indicates that reusing a Writer is faster than creating a new instance for every operation.
                            <br/><br/>
                            For example, a ratio of <b>5.0x</b> means that the Reuse benchmark completed the same number of serialization operations in one-fifth 
                            of the time required by Init mode.
                            <br/><br/>
                            This ratio should be interpreted as the performance difference between the two usage patterns, 
                            rather than as a direct measurement of the serialization algorithm's isolated speed.
                        </span>
                        <div className={"w-full  h-0.5 bg-zinc-500 rounded-xl my-4"}></div>
                        <span className={"leading-relaxed"}>
                            <b className={"text-2xl"}>Overall Results</b>
                            <br/><br/>
                            Across all tested serialization functions, the benchmark produced the following aggregate results:
                            <br/><br/>
                            <IndexList
                                titles={[
                                    "100,000",
                                    "1,223 bytes",
                                    "122,300,000 bytes",
                                    "Avg 4,436.57 ms",
                                    "Avg 2,441.70 ms",
                                    "1.7+x",
                                ]}
                                contents={[
                                    "iterations per serialization function.",
                                    "in the sum of the individual per-operation serialized sizes.",
                                    "across all tested functions and iterations.",
                                    "of cumulative execution time in Init mode.",
                                    "of cumulative execution time in Reuse mode.",
                                    "overall Init/Reuse ratio.",
                                ]}/>
                            <br/>
                            These aggregate timings represent the sum of the individual benchmark measurements, 
                            rather than a single continuous execution of all serialization functions.
                            <br/><br/>
                            The results demonstrate that Writer initialization can represent a significant portion of the total execution cost, 
                            particularly for smaller and simpler serialization operations.
                            <br/><br/>
                            Reusing a Writer consistently reduces execution time across the tested functions, 
                            although the magnitude of the improvement varies depending on the complexity of the serialized type.
                        </span>
                        <div className={"w-full  h-0.5 bg-zinc-500 rounded-xl my-4"}></div>
                        <span className={"leading-relaxed"}>
                            <b className={"text-2xl"}>Performance Observations</b>
                            <br/><br/>
                            One of the main observations is that primitive serialization functions generally benefit considerably from Writer reuse.
                            <br/><br/>
                            Operations such as I8, I16, I32, U16, U32, F32, F64, String, and Enum show particularly strong improvements 
                            because their serialization workloads are relatively small compared to the overhead of initializing a new Writer.
                            <br/><br/>
                            More complex types behave differently.
                            <br/><br/>
                            CFrame, Region3, RotationCurveKey, FloatCurveKey, and sequence serialization involve additional calculations and multiple internal write operations. 
                            Consequently, their execution times are more heavily influenced by the complexity of the serialization itself.
                            <br/><br/>
                            Custom floating-point representations such as F24 also demonstrate higher execution costs in these measurements. 
                            This is especially visible in Vector2F24, Vector3F24, CFrameF24, and related composite types.
                            <br/><br/>
                            Length-prefixed strings and boolean arrays also exhibit smaller initialization-to-reuse ratios than many primitive operations. 
                            Their serialization work represents a larger proportion of the total execution cost.
                            <br/><br/>
                            These differences highlight an important distinction: reducing initialization overhead does not necessarily eliminate the computational cost of serialization.
                        </span>
                        <div className={"w-full  h-0.5 bg-zinc-500 rounded-xl my-4"}></div>
                        <span className={"leading-relaxed"}>
                            <b className={"text-2xl"}>Benchmark Results</b>
                            <BenchmarkResultTable/>
                            <section className="mt-8">
                                <h2 className="text-xl font-semibold text-white mb-4">
                                    10. Overall Results
                                </h2>
                                <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
                                    {[
                                        { label: "Total B/op", value: "1,223" },
                                        { label: "Total bytes", value: "122.3 MB" },
                                        { label: "Init total", value: "Avg 4,236.57(ms)" },
                                        { label: "Reuse total", value: "Avg 2,441.70(ms)" },
                                    ].map((metric) => (
                                        <div
                                            key={metric.label}
                                            className="border border-zinc-700 rounded-lg p-4"
                                        >
                                            <p className="text-sm text-zinc-400 mb-1">
                                                {metric.label}
                                            </p>
                                            <p className="text-2xl font-semibold text-white tabular-nums">
                                                {metric.value}
                                            </p>
                                        </div>
                                    ))}
                                </div>
                                <div className="mt-5">
                                    <p className="text-sm text-zinc-400 mb-1">
                                        Overall Init / Reuse
                                    </p>
                                    <p className="text-3xl font-bold text-green-500 tabular-nums">
                                        1.7x
                                    </p>
                                </div>
                                <p className="text-sm text-zinc-400 mt-5">
                                    <strong className="text-white">Important note:</strong>{" "}
                                    The total of 1,223 B/op represents the sum of the serialized
                                    sizes of all benchmarked functions, not a global throughput
                                    measurement. The overall ratio is calculated from the sum
                                    of the individual execution times.
                                </p>
                            </section>
                        </span>
                        <div className={"w-full  h-0.5 bg-zinc-500 rounded-xl my-4"}></div>
                        <span className={"leading-relaxed"}>
                            <b className={"text-2xl"}>Benchmark Environment and Limitations</b>
                            <br/><br/>
                            <p>
                                All results are collected using Roblox Studio's execution environment and <b>os.clock()</b> for timing measurements.
                            </p>
                            <br/>
                            The benchmark uses the following configuration:
                            <br/><br/>
                            <IndexList
                                titles={[
                                    "Iterations",
                                    "Safe Verification",
                                    "Auto Allocation",
                                    "Init buffer",
                                    "Reuse buffer",
                                    "Reuse offset",
                                    "Timing unit",
                                ]}
                                contents={[
                                    "100,000 per function.",
                                    "Disabled.",
                                    "Disabled.",
                                    "Exactly one serialized value.",
                                    "Exactly enough space for all serialized values.",
                                    "Advances after every write.",
                                    "Milliseconds."
                                ]}/>
                            <br/>
                            <p>
                                Garbage collection is given an opportunity to run before each timed section using <b>task.wait()</b>. 
                                This helps reduce interference from accumulated temporary objects between measurements.
                            </p>
                            <br/>
                            <p>
                                The benchmark is intended to provide a consistent comparison between the two Writer usage patterns. 
                                Actual execution times may vary depending on the Roblox runtime, server environment, hardware, and other running workloads.
                            </p>
                            <br/>
                            <p>
                                The results should therefore be treated as measurements from a specific benchmark environment, not as guaranteed execution times for every Roblox experience.
                            </p>
                        </span>
                        <div className={"w-full h-0.5 bg-zinc-500 rounded-xl my-4"}></div>
                        <span className={"leading-relaxed"}>
                            <b className={"text-2xl"}>Conclusion</b>
                            <br/><br/>
                            <p>
                                This benchmark provides a detailed performance profile of the Rbxenv Writer implementation, covering both primitive and complex Roblox data types.
                            </p>
                            <br/>
                            <p>
                                The results show that reusing an existing Writer instance can significantly reduce execution time by avoiding repeated initialization overhead. 
                                This is particularly beneficial when serializing large amounts of data or performing frequent serialization operations.
                            </p>
                            <br/>
                            <p>
                                For performance-sensitive applications, the recommended approach is to initialize 
                                a Writer with sufficient capacity and reuse it for multiple write operations whenever the application architecture allows it.
                            </p>
                            <br/>
                            <p>
                                The benchmark also provides a baseline for future optimizations. 
                                By keeping the inputs, iteration count, and execution conditions consistent, 
                                changes to the Writer implementation can be evaluated against the same measurements,
                                making performance regressions and improvements easier to identify.
                            </p>
                            <br/>
                            <p>
                                The objective is not simply to make individual write functions faster, 
                                but to provide a serialization system that remains efficient when processing large volumes of structured data.
                            </p>
                        </span>
                    </p>
                </div>
                
            </header>
        </div>
    )
}