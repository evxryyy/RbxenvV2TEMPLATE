import {
    Dot,
} from "lucide-react"

import styles from "./BenchmarkPage.module.css"

interface ITableProperties {
    Properties : string[],
    Values : string[]
}

function TableProperty({ Properties, Values }: ITableProperties) {
    return (
        <div className={`overflow-x-auto my-3`}>
            <table className={`min-w-full md:min-w-max border-collapse border border-slate-400 text-sm 
            text-left text-gray-800`}>
                <thead>
                    <tr className={`bg-slate-950 font-semibold text-gray-100`}>
                        <th className={`border border-gray-700 px-4 py-2`}>Property</th>
                        <th className="border border-gray-700 px-4 py-2 text-center">Value</th>
                    </tr>
                </thead>
                <tbody>
                    {Properties.map((property,index) => (
                        <tr key={index} className={"odd:bg-slate-950 text-gray-100"}>
                            <td className={"border border-gray-700 px-4 py-2"}>
                                {property}
                            </td>
                            <td className={"border border-gray-700 px-4 py-2 text-center"}>
                                {Values[index] ?? - "[UNKNOWN]"}
                            </td>
                        </tr>
                    ))}
                </tbody>
            </table>
        </div>
    )
}

export default function BenchmarkPage() {
    return (
        <div className={`w-full min-w-0`}>
            <header className={styles.header}>
                <p className={styles.title}>Benchmark</p>

                <div className={styles.overviewLabel}>
                    <p className={"leading-relaxed"}>
                        Page displaying the results directly during Bitstream data reading and writing, 
                        currently limited to the <strong>Roblox-ts</strong> version.
                    </p>
                </div>

                <div className="w-full border border-slate-400 my-5 "></div>

                {/* Constructor */}
                <div className={styles.categoryLabel}>
                    <p className={"leading-relaxed text-2xl"}>
                        <strong>Constructor</strong>
                    </p>
                    <p>The constructor supports two initialization methods :</p>
                    <ul>
                        <li key="1">
                            <div className={"inline-flex gap-2"}>
                                <Dot/>
                                <p>
                                   <strong>New Buffer:</strong>{" "}
                                    Initializes a component with a newly allocated buffer using{" "}
                                    <code className={styles.detailsLabel}>Size</code> and 
                                    <code className={styles.detailsLabel}>UseAutoAllocation</code>
                                </p>
                            </div>
                        </li>
                        <li key="2">
                            <div className={"inline-flex gap-2"}>
                                <Dot/>
                                <p>
                                    <strong>Existing Buffer:</strong>{" "}
                                    Initializes a component using an existing buffer through{" "}
                                    <code className={styles.detailsLabel}>SourceBuffer</code> and{" "} 
                                    <code className={styles.detailsLabel}>UseAutoAllocation</code>
                                </p>
                            </div>
                        </li>
                    </ul>
                </div>
                
                <div className="w-full border border-slate-400 my-5 "></div>

                {/* Configuration for constructor */}
                <div className={styles.categoryLabel}>
                    <p className={"leading-relaxed text-2xl"}>
                        <strong>Configuration</strong>
                        <TableProperty 
                            Properties={["Iterations","Bytes per operation"]} 
                            Values={["100,000","256"]}
                        />
                    </p>
                </div>
                
                <div className={styles.categoryLabel}>
                    <p className={"leading-relaxed text-2xl"}>
                        <strong>Results</strong>
                        <TableProperty 
                            Properties={[
                                "Total Time",
                                "Time / Operation",
                                "Operations / sec",
                                "Throughput"
                            ]} 
                            Values={[
                                "~115.476 ms",
                                "0.001155 ms",
                                "865,984 ops/s",
                                "211.42 MB/s"
                            ]}
                        />
                    </p>
                </div>
                
            </header>
        </div>
    )
}