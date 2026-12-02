import {
    Dot,
} from "lucide-react"

import styles from "./BenchmarkPage.module.css"

import {
    ImportantNote,
    TableProperty,
    Note
} from "../../../components/common.tsx";

import {
    NumbersElement,
    StringsElement,
    BooleansElement,
    ArraysElement,
    ClassElements,
    FromClassElements, EnumsElement, SuperClassElements,
} from "../../../components/CodeBlock/CodeBlock.tsx";

import {
    BenchmarkComponent,
    type BenchmarkComponentProps,
} from "../../../components/Bitstream/Benchmark/BenchmarkComponent.tsx";

const UnallowedBenchmarksTypes = [
    "Vector2float32",
    "Vector3float32",
    "CFrameQuaternion",
    "CFrameF32",
    "RectFloat32",
    "Region3CFrameF32",
    "Region3Quaternion",
    "RotationCurveKeyQuaternion",
    "RotationCurveKeyCFrameF32",
]

const staticMetrics = [
    "Iterations",
    "Total Time",
    "Operations / sec",
    "Time / Operation",
    "Throughput",
]

const superClassStaticValues = {
    Region3: [
        ["100.24", "20.48", "45.123"],
        ["200.254", "40.200", "90.14"]
    ],
    Region3Quantized: [
        ["100", "20", "45"],
        ["200", "40", "90"]
    ],
    Region3int16: [
        ["18", "5", "25"],
        ["145", "10", "63"]
    ]
}

interface constructBenchmarkProps {
    title: string,
    input: React.ReactNode,
    ReuseResults: string[],
    InitResults: string[],
    details? : React.ReactNode,
}

function constructBenchmarkData(properties : constructBenchmarkProps) : BenchmarkComponentProps {
    return {
        title : properties.title,
        input : properties.input,
        componentReuse : {
            Metrics : staticMetrics,
            Results : properties.ReuseResults,
        },
        componentInit : {
            Metrics : staticMetrics,
            Results : properties.InitResults
        },
        details : properties.details ?? null,
    }
}

const BenchmarksData = [
    // I54
    constructBenchmarkData({title : "Signed Integer (I54)", 
        input : <NumbersElement 
            style={"inline-flex flex-col gap-1 m-4"}
            value={"-2,000,000"}/>,
        ReuseResults : ["100,000","27.619 ms","3,620,761 ops/s","0.000276 ms","24.17 MB/s"],
        InitResults : ["100,000","134.982 ms","740,839 ops/s","0.001350 ms","4.95 MB/s"]
    }),
    // U54
    constructBenchmarkData({title : "Unsigned Integer (U54)", 
        input : <NumbersElement
            style={"inline-flex flex-col gap-1 m-4"}
            value={"2,000,000"}/>,
        ReuseResults : ["100,000","26.613 ms","3,757,576 ops/s","0.000266 ms","25.08 MB/s"],
        InitResults : ["100,000","130.855 ms","764,207 ops/s","0.001309 ms","5.10 MB/s"]
    }),
    // F24 + F64
    constructBenchmarkData({title : "Float: (F24)", 
        input : <NumbersElement
            style={"inline-flex flex-col gap-1 m-4"}
            value={"-12.25"}/>,
        ReuseResults : ["100,000","44.395 ms","2,252,521 ops/s","0.000444 ms","6.44 MB/s"],
        InitResults : ["100,000","165.864 ms","602,902 ops/s","0.001659 ms","1.72 MB/s"],
    }),
    constructBenchmarkData({title : "Float: (F64)", 
        input : <NumbersElement
            style={"inline-flex flex-col gap-1 m-4"}
            value={"100.987"}/>,
        ReuseResults : ["100,000","23.422 ms","4,269,454 ops/s","0.000234 ms","32.57 MB/s"],
        InitResults : ["100,000","129.984 ms","769,326 ops/s","0.001300 ms","5.87 MB/s"],
    }),
    // String + PrefixedString
    constructBenchmarkData({title : "String", 
        input : <StringsElement
            style={"inline-flex flex-col gap-1 m-4"}
            value={"'Hello World'"}/>,
        ReuseResults : ["100,000","26.577 ms","3,762,652 ops/s","0.000266 ms","39.47 MB/s"],
        InitResults : ["100,000","132.351 ms","755,564 ops/s","0.001327 ms","7.93 MB/s"],
    }),
    constructBenchmarkData({title : "Prefixed String", 
        input : <StringsElement
            style={"inline-flex flex-col gap-1 m-4"}
            value={"'Abcdefgh'"}/>,
        ReuseResults : ["100,000","153.239 ms","652,574 ops/s","0.001532 ms","6.22 MB/s"],
        InitResults : ["100,000","272.522 ms","366,942 ops/s","0.002725 ms","3.50 MB/s"],
        details : (
            <div>
                <p>
                    <strong>Implementation Details</strong>
                    <br/>
                    Unlike a regular <code className={styles.detailsLabel}>String</code>{" "},
                    <code className={styles.detailsLabel}>PrefixedString</code>{" "}
                    performs an additional calculation to determine
                    which unsigned integer type is required to encode the string length.
                    <br/> <br/>
                    Writing a prefixed string involves three write operations:
                    <ul>
                        <li key="1">
                            <div className={"inline-flex gap-2"}>
                                <Dot/>
                                <p>
                                    <strong>EnumId:</strong>{" "}
                                    Writes the identifier of the selected unsigned integer type.
                                </p>
                            </div>
                        </li>
                        <li key="2">
                            <div className={"inline-flex gap-2"}>
                                <Dot/>
                                <p>
                                    <strong>LengthU:</strong>{" "}
                                    Writes the string length using the selected unsigned integer type.
                                </p>
                            </div>
                        </li>
                        <li key="3">
                            <div className={"inline-flex gap-2"}>
                                <Dot/>
                                <p>
                                    <strong>String Data:</strong>{" "}
                                    Writes the actual string content.
                                </p>
                            </div>
                        </li>
                    </ul>
                    <Note childElement={(
                        <p>
                            The additional type selection and three write operations 
                            introduce extra processing overhead compared to a regular
                            <code className={styles.detailsLabel}>Srting</code>.
                        </p>
                    )}/>
                </p>
            </div>
        )
    }),
    // Bool1 + Bool8
    constructBenchmarkData({title : "Bool1", 
        input : <BooleansElement
            style={"inline-flex flex-col gap-1 m-4"}
            value={"true"}/>,
        ReuseResults : ["100,000","27.262 ms","3,668,056 ops/s","0.000273 ms","3.50 MB/s"],
        InitResults : ["100,000","136.509 ms","732,554 ops/s","0.001365 ms","0.70 MB/s"],
    }),
    constructBenchmarkData({title : "Bool8", 
        input : <ArraysElement
            style={"flex flex-col gap-1 m-4 overflow-x-auto"}
            value={
                Array.from({length : 8},(_) => (
                    <BooleansElement
                        style={"inline-flex"}
                        value={"true"}
                    />
                ))
            }
        />,
        ReuseResults : ["100,000","60.602 ms","1,650,113 ops/s","0.000606 ms","1.57 MB/s"],
        InitResults : ["100,000","167.808 ms","595,918 ops/s","0.001678 ms","0.57 MB/s"],
    }),
    // Vector2float24
    constructBenchmarkData({title : "Vector2: (Vector2float24)", 
        input : <ClassElements 
            style={"inline-flex overflow-x-auto ml-2"}
            value={["Vector2",["10.75","3.91"]]}
        />,
        ReuseResults : ["100,000","73.905 ms","1,353,096 ops/s","0.000739 ms","7.75 MB/s"],
        InitResults : ["100,000","195.340 ms","511,927 ops/s","0.001953 ms","2.93 MB/s"],
    }),
    // Vector3float24
    constructBenchmarkData({title : "Vector3: (Vector3float24)", 
        input : <ClassElements
            style={"inline-flex overflow-x-auto ml-2"}
            value={["Vector3",["10.75","3.91","-3.22"]]}
        />,
        ReuseResults : ["100,000","98.469 ms","1,015,544 ops/s","0.000985 ms","8.72 MB/s"],
        InitResults : ["100,000","215.322 ms","464,421 ops/s","0.002153 ms","3.99 MB/s"],
    }),
    // CFrameF24 + CFrame-Quantized
    constructBenchmarkData({title : "CFrame: (CFrameF24)", 
        input : <ClassElements
            style={"inline-flex overflow-x-auto ml-2"}
            value={["CFrame",["0.25","1.25","3.75"]]}
        />,
        ReuseResults : ["100,000","100.518 ms","994,845 ops/s","0.001005 ms","17.08 MB/s"],
        InitResults : ["100,000","211.611 ms","472,520 ops/s","0.002116 ms","8.11 MB/s"],
    }),
    constructBenchmarkData({title : "CFrame: (CFrame-Quantized)", 
        input : <ClassElements
            style={"inline-flex overflow-x-auto ml-2"}
            value={["CFrame",["-88","100","-65"]]}
        />,
        ReuseResults : ["100,000","41.509 ms","2,409,093 ops/s","0.001005 ms","27.57 MB/s"],
        InitResults : ["100,000","148.710 ms","672,451 ops/s","0.001487 ms","7.70 MB/s"],
    }),
    // Color3 + ColorF24
    constructBenchmarkData({title : "Color3: (Color3F24)", 
        input : <ClassElements
            style={"inline-flex overflow-x-auto ml-2"}
            value={["Color3",["0.99","0.99","0.99"]]}
        />,
        ReuseResults : ["100,000","87.979 ms","1,136,630 ops/s","0.000880 ms","9.76 MB/s"],
        InitResults : ["100,000","209.178 ms","478,063 ops/s","0.002092 ms","4.10 MB/s"],
    }),
    constructBenchmarkData({title : "Color3", 
        input : <FromClassElements
            style={"inline-flex overflow-x-auto ml-2"}
            value={["Color3","fromRGB",["140","255","140"]]}
        />,
        ReuseResults : ["100,000","27.192 ms","3,677,566 ops/s","0.000272 ms","10.52 MB/s"],
        InitResults : ["100,000","134.894 ms","741,324 ops/s","0.001348 ms","2.12 MB/s"],
    }),
    // UDim + UDim2
    constructBenchmarkData({title : "UDim", 
        input : <ClassElements
            style={"inline-flex overflow-x-auto ml-2"}
            value={["UDim",["2.25","100"]]}
        />,
        ReuseResults : ["100,000","26.708 ms","3,744,196 ops/s","0.000267 ms","28.57 MB/s"],
        InitResults : ["100,000","132.283 ms","755,955 ops/s","0.001323 ms","5.77 MB/s"],
    }),
    constructBenchmarkData({title : "UDim2", 
        input :  <ClassElements
            style={"inline-flex overflow-x-auto ml-2"}
            value={["UDim2",["2.25","100","-2.25","-100"]]}
        />,
        ReuseResults : ["100,000","46.134 ms","2,167,613 ops/s","0.000461 ms","33.08 MB/s"],
        InitResults : ["100,000","152.069 ms","657,597 ops/s","0.001521 ms","10.03 MB/s"],
    }),
    // Rect
    constructBenchmarkData({title : "Rect: (RectFloat24)", 
        input : <ClassElements
            style={"inline-flex overflow-x-auto ml-2"}
            value={["Rect",["0.25","100.05","100.05","0.25"]]}
        />,
        ReuseResults : ["100,000","127.639 ms","783,460 ops/s","0.001276 ms","8.97 MB/s"],
        InitResults : ["100,000","234.705 ms","426,066 ops/s","0.002347 ms","4.88 MB/s"],
    }),
    // Enum
    constructBenchmarkData({title : "Enum", 
        input : <EnumsElement
            style={"inline-flex overflow-x-auto ml-2"}
            value={"Enum.KeyCode.A"}
        />,
        ReuseResults : ["100,000","26.198 ms","3,817,085 ops/s","0.000262 ms","7.28 MB/s"],
        InitResults : ["100,000","134.942 ms","741,059 ops/s","0.001349 ms","1.41 MB/s"],
    }),
    // Region3CFrameF24 + Region3Quantized + Region3int16
    constructBenchmarkData({title : "Region3: (Region3CFrameF24)", 
        input : <SuperClassElements
            style={"flex flex-col gap-1 m-4 overflow-x-auto"}
            value={[
                "Region3",
                Array.from({length : 2},(_,i) => (
                    <ClassElements
                        style={"flex flex-col overflow-x-auto"}
                        value={["Vector3",superClassStaticValues.Region3[i]]}
                    />
                ))
            ]}
        />,
        ReuseResults : ["100,000","115.679 ms","864,460 ops/s","0.001157 ms","34.63 MB/s"],
        InitResults : ["100,000","229.059 ms","436,569 ops/s","0.002291 ms","17.49 MB/s"],
    }),
    constructBenchmarkData({title : "Region3: (Region3Quantized)",
        input : <SuperClassElements
            style={"flex flex-col gap-1 m-4 overflow-x-auto"}
            value={[
                "Region3",
                Array.from({length : 2},(_,i) => (
                    <ClassElements
                        style={"flex flex-col overflow-x-auto"}
                        value={["Vector3",superClassStaticValues.Region3Quantized[i]]}
                    />
                ))
            ]}
        />,
        ReuseResults : ["100,000","55.615 ms","1,798,063 ops/s","0.000556 ms","61.73 MB/s"],
        InitResults : ["100,000","229.059 ms","436,569 ops/s","0.002291 ms","17.49 MB/s"],
    }),
    constructBenchmarkData({title : "Region3int16",
        input : <SuperClassElements
            style={"flex flex-col gap-1 m-4 overflow-x-auto"}
            value={[
                "Region3int16",
                Array.from({length : 2},(_,i) => (
                    <ClassElements
                        style={"flex flex-col overflow-x-auto"}
                        value={["Vector3int16",superClassStaticValues.Region3Quantized[i]]}
                    />
                ))
            ]}
        />,
        ReuseResults : ["100,000","40.857 ms","2,447,543 ops/s","0.000409 ms","28.01 MB/s"],
        InitResults : ["100,000","148.447 ms","673,642 ops/s","0.001484 ms","7.71 MB/s"],
    }),
    // RotationCurveKeyCFrameF24 + RotationCurveKeyQuantized
    constructBenchmarkData({title : "RotationCurveKey: (RotationCurveKeyCFrameF24)",
        input : <SuperClassElements
            style={"flex flex-col gap-1 m-4 overflow-x-auto"}
            value={[
                "RotationCurveKey",
                [
                    <NumbersElement style={"flex flex-col overflow-x-auto"} value={"0"}/>,
                    <ClassElements style={"flex flex-col overflow-x-auto"} 
                                   value={["CFrame",["100.145","20.197","214.241"]]}/>,
                    <EnumsElement style={"flex flex-col overflow-x-auto"} 
                                  value={"Enum.KeyInterpolationMode.Cubic"}/>
                ]
            ]}
        />,
        ReuseResults : ["100,000","118.018 ms","847,328 ops/s","0.001180 ms","25.86 MB/s"],
        InitResults : ["100,000","230.713 ms","433,439 ops/s","0.002307 ms","13.23 MB/s"],
    }),
    constructBenchmarkData({title : "RotationCurveKey: (RotationCurveKeyQuantized)",
        input : <SuperClassElements
            style={"flex flex-col gap-1 m-4 overflow-x-auto"}
            value={[
                "RotationCurveKey",
                [
                    <NumbersElement style={"flex flex-col overflow-x-auto"} value={"0"}/>,
                    <ClassElements style={"flex flex-col overflow-x-auto"}
                                   value={["CFrame",["100","20","214"]]}/>,
                    <EnumsElement style={"flex flex-col overflow-x-auto"}
                                  value={"Enum.KeyInterpolationMode.Cubic"}/>
                ]
            ]}
        />,
        ReuseResults : ["100,000","107.430 ms","930,830 ops/s","0.001074 ms","23.08 MB/s"],
        InitResults : ["100,000","230.322 ms","434,174 ops/s","0.002303 ms","10.77 MB/s"],
    }),
    // FloatCurveKeyF24
    constructBenchmarkData({title : "FloatCurveKey: (FloatCurveKeyF24)",
        input : <SuperClassElements
            style={"flex flex-col gap-1 m-4 overflow-x-auto"}
            value={[
                "FloatCurveKey",
                [
                    <NumbersElement style={"flex flex-col overflow-x-auto"} value={"0"}/>,
                    <NumbersElement style={"flex flex-col overflow-x-auto"} value={"41.748"}/>,
                    <EnumsElement style={"flex flex-col overflow-x-auto"}
                                  value={"Enum.KeyInterpolationMode.Cubic"}/>
                ]
            ]}
        />,
        ReuseResults : ["100,000","108.064 ms","925,380 ops/s","0.001081 ms","15.00 MB/s"],
        InitResults : ["100,000","218.479 ms","457,709 ops/s","0.002185 ms","7.42 MB/s"],
    }),
    // ColorSequenceF24
    constructBenchmarkData({title : "ColorSequence: (ColorSequenceF24)",
        input : <SuperClassElements
            style={"flex flex-col gap-1 m-4 overflow-x-auto"}
            useBrackets={true}
            value={[
                "ColorSequence",
                [
                    <SuperClassElements style={"flex flex-col overflow-x-auto"} value={[
                        "ColorSequenceKeypoint",
                        [
                            <NumbersElement style={"flex flex-col overflow-x-auto"} value={"0"}/>,
                            <FromClassElements style={"flex flex-col overflow-x-auto"} 
                                               value={["Color3","fromRGB",["255","255","255"]]}/>
                        ]
                    ]}/>,
                    <SuperClassElements style={"flex flex-col overflow-x-auto"} value={[
                        "ColorSequenceKeypoint",
                        [
                            <NumbersElement style={"flex flex-col overflow-x-auto"} value={"1"}/>,
                            <FromClassElements style={"flex flex-col overflow-x-auto"}
                                               value={["Color3","fromRGB",["0","0","0"]]}/>
                        ]
                    ]}/>,
                ]
            ]}
        />,
        ReuseResults : ["100,000","275.925 ms","362,417 ops/s","0.002759 ms","9.33 MB/s"],
        InitResults : ["100,000","387,943 ms","257,770 ops/s","0.003879 ms","6.64 MB/s"],
    }),
    // NumberRangeF24
    constructBenchmarkData({title : "NumberRange: (NumberRangeF24)",
        input : <ClassElements
            style={"inline-flex overflow-x-auto ml-2"}
            value={["NumberRange",["0.11","11.987"]]}
        />,
        ReuseResults : ["100,000","54.402 ms","1,838,168 ops/s","0.000544 ms","10.52 MB/s"],
        InitResults : ["100,000","169.723 ms","589,197 ops/s","0.001697 ms","3.37 MB/s"],
    }),
    // NumberSequenceF24
    constructBenchmarkData({title : "NumberSequence: (NumberSequenceF24)",
        input : <SuperClassElements
            style={"flex flex-col gap-1 m-4 overflow-x-auto"}
            useBrackets={true}
            value={[
                "NumberSequence",
                [
                    <SuperClassElements style={"inline-flex overflow-x-auto"} value={[
                        "NumberSequenceKeypoint",
                        [
                            <NumbersElement style={"inline-flex overflow-x-auto"} value={"0"}/>,
                            <NumbersElement style={"inline-flex overflow-x-auto"} value={"1.98"}/>,
                        ]
                    ]}/>,
                    <SuperClassElements style={"inline-flex overflow-x-auto"} value={[
                        "NumberSequenceKeypoint",
                        [
                            <NumbersElement style={"inline-flex overflow-x-auto"} value={"1"}/>,
                            <NumbersElement style={"inline-flex overflow-x-auto"} value={"10.125"}/>,
                        ]
                    ]}/>,
                ]
            ]}
        />,
        ReuseResults : ["100,000","176.516 ms","566,521 ops/s","0.001765 ms","12.43 MB/s"],
        InitResults : ["100,000","284,092 ms","351,999 ops/s","0.002841 ms","7.72 MB/s"],
    }),
]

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
                            Properties={staticMetrics} 
                            Values={[
                                "~115.476 ms",
                                "0.001155 ms",
                                "865,984 ops/s",
                                "211.42 MB/s"
                            ]}
                        />
                    </p>
                </div>

                <div className="w-full border border-slate-400 my-5 "></div>
                
                {/* Component Write */}
                <div className={styles.categoryLabel}>
                    <p className={"leading-relaxed text-2xl"}>
                        <strong>Component Write</strong>
                    </p>
                    <p>
                        The component write benchmarks measure the performance of writing different data types 
                        using the Bitstream component.
                        <br/> <br/>
                        Each data type is tested using two scenarios:
                    </p>
                    <ul>
                        <li key="1">
                            <div className={"inline-flex gap-2"}>
                                <Dot/>
                                <p>
                                    <strong>Component Reuse + Write:</strong>{" "}
                                    Reuses an already initialized component throughout all iterations.{" "}
                                </p>
                            </div>
                        </li>
                        <li key="2">
                            <div className={"inline-flex gap-2"}>
                                <Dot/>
                                <p>
                                    <strong>Component Init + Write:</strong>{" "}
                                    Initializes a new component before every write operation.{" "}
                                </p>
                            </div>
                        </li>
                    </ul>
                    <ImportantNote childElement={(
                        <div className={"flex flex-col gap-2.5"}>
                            <p>
                                The following types cannot be benchmarked because Roblox has not yet implemented{" "}
                                <code className={styles.detailsLabel}>writevectorf32x2</code> and{" "}
                                <code className={styles.detailsLabel}>writevectorf32x3</code>.
                                <br/> <br/>
                                List of types that cannot be benchmarked (for now):
                            </p>
                            <ul>
                                {UnallowedBenchmarksTypes.map((name,index) => (
                                    <li key={index}>
                                        <div className={"inline-flex gap-2"}>
                                            <Dot/>
                                            <p>{name}</p>
                                        </div>
                                    </li>
                                ))}
                            </ul>
                        </div>
                    )}/>
                    {BenchmarksData.map((element) => (
                        (<BenchmarkComponent 
                            title={element.title} 
                            input={element.input} 
                            componentReuse={element.componentReuse} 
                            componentInit={element.componentInit}
                            details={element.details}
                        />)
                    ))}
                </div>
                
            </header>
        </div>
    )
}