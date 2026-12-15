import {
    DataTable
} from "../../common.tsx";

const columns = [
    {
        key: "metric",
        label: "Metric",
        className: "w-[18%] font-mono text-white"
    },
    {
        key: "description",
        label: "Description"
    }
] as const;

const data = [
    {
        metric: "B/op",
        description: "Number of bytes written by one serialization operation."
    },
    {
        metric: "B total",
        description: "Total number of bytes written over all iterations."
    },
    {
        metric: "Init avg (ms)",
        description: "Average total execution time in milliseconds using a new Writer for every operation."
    },
    {
        metric: "Reuse avg (ms)",
        description: "Average total execution time in milliseconds using a single reused Writer."
    },
    {
        metric: "Init/Reuse",
        description: "Ratio between Init and Reuse execution times."
    },
    {
        metric: "note",
        description: "Errors or discrepancies detected during validation.",
    }
];

type BenchmarkResult = {
    type: string;
    input: string;
    bOp: number;
    init: number;
    reuse: number;
    ratio: string;
};

const resultBenchmarkColumns = [
    {
        key: "type",
        label: "Type",
        className: "w-[18%] font-mono text-white",
    },
    {
        key: "input",
        label: "Input",
        className: "w-[18%] font-mono text-white",
    },
    { key: "bOp", label: "B/op" },
    { key: "init", label: "Init avg (ms)" },
    { key: "reuse", label: "Reuse avg (ms)" },
    { key: "ratio", label: "Ratio" },
] as const;


const resultBenchmarkData: Record<string, BenchmarkResult[]> = {
    // Integer & Float
    ["Integer & Float"]: [
        { type: "I8", input: "-100", bOp: 1, init: 27.13, reuse: 4.75, ratio: "5.7x" },
        { type: "I16", input: "-30000", bOp: 2, init: 27.68, reuse: 4.81, ratio: "5.7x" },
        { type: "I24", input: "-8000000", bOp: 3, init: 31.88, reuse: 10.22, ratio: "3.1x" },
        { type: "I32", input: "-2000000000", bOp: 4, init: 27.68, reuse: 4.64, ratio: "6.0x" },
        { type: "I40", input: "-500000000000", bOp: 5, init: 38.96, reuse: 14.49, ratio: "2.7x" },
        { type: "I48", input: "-100000000000000", bOp: 6, init: 39.22, reuse: 17.15, ratio: "2.3x" },
        { type: "I54", input: "-4503599627370496", bOp: 7, init: 46.12, reuse: 19.68, ratio: "2.3x" },
        { type: "U1", input: "1", bOp: 1, init: 29.19, reuse: 7.00, ratio: "4.2x" },
        { type: "U8", input: "200", bOp: 1, init: 26.50, reuse: 5.46, ratio: "4.9x" },
        { type: "U16", input: "60000", bOp: 2, init: 26.78, reuse: 4.61, ratio: "5.8x" },
        { type: "U24", input: "16000000", bOp: 3, init: 32.31, reuse: 10.41, ratio: "3.1x" },
        { type: "U32", input: "4000000000", bOp: 4, init: 27.57, reuse: 5.75, ratio: "4.8x" },
        { type: "U40", input: "1000000000000", bOp: 5, init: 36.60, reuse: 14.47, ratio: "2.5x" },
        { type: "U48", input: "281000000000000", bOp: 6, init: 42.41, reuse: 16.81, ratio: "2.5x" },
        { type: "U54", input: "9007199254740991", bOp: 7, init: 43.35, reuse: 19.19, ratio: "2.3x" },
        { type: "F8", input: "0.5", bOp: 1, init: 39.97, reuse: 17.88, ratio: "2.2x" },
        { type: "F16", input: "1.5", bOp: 2, init: 41.99, reuse: 16.34, ratio: "2.6x" },
        { type: "F24", input: "3.14159", bOp: 3, init: 47.26, reuse: 19.76, ratio: "2.4x" },
        { type: "F32", input: "3.14159", bOp: 4, init: 27.27, reuse: 4.65, ratio: "5.9x" },
        { type: "F64", input: "Math.PI", bOp: 8, init: 26.95, reuse: 5.19, ratio: "5.2x" },
    ],

    // Strings & Booleans
    ["Strings & Booleans"]: [
        { type: "String", input: '"hello world"', bOp: 11, init: 28.79, reuse: 6.14, ratio: "4.7x" },
        { type: "PrefixedString", input: '"a" × 200', bOp: 202, init: 95.96, reuse: 69.75, ratio: "1.4x" },
        { type: "Bool1", input: "true", bOp: 1, init: 30.24, reuse: 6.84, ratio: "4.4x" },
        { type: "Bool8", input: "[T, F, T, F, T, F, T, F]", bOp: 1, init: 69.55, reuse: 42.65, ratio: "1.6x" },
    ],

    // Vector2 & Vector3
    Vectors: [
        { type: "Vector2float24", input: "(1.5, -2.5)", bOp: 6, init: 62.71, reuse: 39.94, ratio: "1.6x" },
        { type: "Vector2float32", input: "(1.5, -2.5)", bOp: 8, init: 31.98, reuse: 9.55, ratio: "3.3x" },
        { type: "Vector2int16", input: "(100, -200)", bOp: 4, init: 29.61, reuse: 6.41, ratio: "4.6x" },
        { type: "Vector2uint16", input: "(100, 200)", bOp: 4, init: 28.33, reuse: 6.26, ratio: "4.5x" },
        { type: "Vector2", input: "(1.5, -2.5)", bOp: 16, init: 28.56, reuse: 6.26, ratio: "4.6x" },
        { type: "Vector3float24", input: "(1.5, -2.5, 3.5)", bOp: 9, init: 76.51, reuse: 58.68, ratio: "1.3x" },
        { type: "Vector3float32", input: "(1.5, -2.5, 3.5)", bOp: 12, init: 32.85, reuse: 10.59, ratio: "3.1x" },
        { type: "Vector3int16", input: "(100, -200, 300)", bOp: 6, init: 31.86, reuse: 8.66, ratio: "3.7x" },
        { type: "Vector3uint16", input: "(100, 200, 300)", bOp: 6, init: 30.12, reuse: 7.59, ratio: "4.0x" },
        { type: "Vector3", input: "(1.5, -2.5, 3.5)", bOp: 24, init: 30.54, reuse: 7.49, ratio: "4.1x" },
    ],

    // CFrame
    CFrames: [
        { type: "CFrameQuaternion", input: "CFrame.new(1, 2, 3) * CFrame.Angles(0.1, 0.2, 0.3)", bOp: 28, init: 57.99, reuse: 33.08, ratio: "1.8x" },
        { type: "CFrameF24", input: "CFrame.new(1, 2, 3) * CFrame.Angles(0.1, 0.2, 0.3)", bOp: 18, init: 135.14, reuse: 106.47, ratio: "1.3x" },
        { type: "CFrameF32", input: "CFrame.new(1, 2, 3) * CFrame.Angles(0.1, 0.2, 0.3)", bOp: 24, init: 44.90, reuse: 21.93, ratio: "2.0x" },
        { type: "CFrameQuantized", input: "CFrame.new(1, 2, 3) * CFrame.Angles(0.1, 0.2, 0.3)", bOp: 12, init: 62.58, reuse: 42.40, ratio: "1.5x" },
        { type: "CFrameF64", input: "CFrame.new(1, 2, 3) * CFrame.Angles(0.1, 0.2, 0.3)", bOp: 48, init: 64.82, reuse: 24.09, ratio: "2.7x" },
    ],

    // UDim, Color3 & Rect
    ["UDim, Color3 & Rect"]: [
        { type: "UDim", input: "UDim.new(0.5, 10)", bOp: 8, init: 28.64, reuse: 6.83, ratio: "4.2x" },
        { type: "UDim2", input: "UDim2.new(0.5, 10, 0.25, 20)", bOp: 16, init: 47.53, reuse: 30.86, ratio: "1.5x" },
        { type: "Color3", input: "RGB(10, 20, 30)", bOp: 3, init: 30.85, reuse: 9.59, ratio: "3.2x" },
        { type: "RectFloat24", input: "Rect.new(0, 0, 100, 50)", bOp: 12, init: 101.50, reuse: 75.60, ratio: "1.3x" },
        { type: "RectFloat32", input: "Rect.new(0, 0, 100, 50)", bOp: 16, init: 55.06, reuse: 30.80, ratio: "1.8x" },
        { type: "Rect", input: "Rect.new(0, 0, 100, 50)", bOp: 32, init: 53.11, reuse: 29.00, ratio: "1.8x" },
    ],

    // Region3
    Region3: [
        { type: "Region3", input: "Region3.new(Vector3.zero, Vector3.new(4, 4, 4))", bOp: 72, init: 59.85, reuse: 33.16, ratio: "1.8x" },
        { type: "Region3Quaternion", input: "Region3.new(Vector3.zero, Vector3.new(4, 4, 4))", bOp: 52, init: 74.49, reuse: 48.42, ratio: "1.5x" },
        { type: "Region3CFrameF24", input: "Region3.new(Vector3.zero, Vector3.new(4, 4, 4))", bOp: 42, init: 132.59, reuse: 111.32, ratio: "1.2x" },
        { type: "Region3CFrameF32", input: "Region3.new(Vector3.zero, Vector3.new(4, 4, 4))", bOp: 48, init: 66.09, reuse: 39.62, ratio: "1.7x" },
        { type: "Region3int16", input: "Region3int16", bOp: 12, init: 49.17, reuse: 27.09, ratio: "1.8x" },
        { type: "Region3Quantized", input: "Region3.new(Vector3.zero, Vector3.new(4, 4, 4))", bOp: 36, init: 70.49, reuse: 43.67, ratio: "1.6x" },
    ],

    // Enum & Curve Keys
    ["Enum & Curve Keys"]: [
        { type: "Enum", input: "Enum.Material.Plastic", bOp: 2, init: 30.23, reuse: 5.39, ratio: "5.6x" },
        { type: "RotationCurveKey (Normal)", input: "RotationCurveKey.new(0.5, cframe, Linear)", bOp: 54, init: 90.88, reuse: 58.34, ratio: "1.6x" },
        { type: "RotationCurveKey (Quaternion)", input: "RotationCurveKey.new(0.5, cframe, Linear)", bOp: 34, init: 106.67, reuse: 68.19, ratio: "1.6x" },
        { type: "RotationCurveKey (CFrameF24)", input: "RotationCurveKey.new(0.5, cframe, Linear)", bOp: 24, init: 157.10, reuse: 126.71, ratio: "1.2x" },
        { type: "RotationCurveKey (CFrameF32)", input: "RotationCurveKey.new(0.5, cframe, Linear)", bOp: 30, init: 89.30, reuse: 56.80, ratio: "1.6x" },
        { type: "RotationCurveKey (Quantized)", input: "RotationCurveKey.new(0.5, cframe, Linear)", bOp: 18, init: 112.06, reuse: 83.14, ratio: "1.3x" },
        { type: "FloatCurveKey (Normal)", input: "FloatCurveKey.new(0.5, 2.5, Linear)", bOp: 14, init: 55.26, reuse: 27.59, ratio: "2.0x" },
        { type: "FloatCurveKey (F24)", input: "FloatCurveKey.new(0.5, 2.5, Linear)", bOp: 9, init: 76.33, reuse: 46.87, ratio: "1.6x" },
        { type: "FloatCurveKey (F32)", input: "FloatCurveKey.new(0.5, 2.5, Linear)", bOp: 10, init: 57.05, reuse: 33.21, ratio: "1.7x" },
        { type: "FloatCurveKey (F16)", input: "FloatCurveKey.new(0.5, 2.5, Linear)", bOp: 8, init: 68.17, reuse: 42.30, ratio: "1.6x" },
    ],

    // Sequences & NumberRange
    ["Sequences & NumberRange"]: [
        { type: "ColorSequence", input: "ColorSequence.new(RGB(255, 0, 0), RGB(0, 0, 255))", bOp: 15, init: 157.43, reuse: 121.30, ratio: "1.3x" },
        { type: "NumberRange (Normal)", input: "NumberRange.new(0, 10)", bOp: 8, init: 33.09, reuse: 9.16, ratio: "3.6x" },
        { type: "NumberRangeF16", input: "NumberRange.new(0, 10)", bOp: 4, init: 47.79, reuse: 24.83, ratio: "1.9x" },
        { type: "NumberRangeF24", input: "NumberRange.new(0, 10)", bOp: 6, init: 55.72, reuse: 36.25, ratio: "1.5x" },
        { type: "NumberRangeF64", input: "NumberRange.new(0, 10)", bOp: 16, init: 31.08, reuse: 6.32, ratio: "4.9x" },
        { type: "NumberSequence (Normal)", input: "NumberSequence.new(0, 10)", bOp: 25, init: 113.46, reuse: 87.70, ratio: "1.3x" },
        { type: "NumberSequence (F16)", input: "NumberSequence.new(0, 10)", bOp: 21, init: 129.91, reuse: 110.93, ratio: "1.2x" },
        { type: "NumberSequence (F24)", input: "NumberSequence.new(0, 10)", bOp: 23, init: 133.11, reuse: 103.37, ratio: "1.3x" },
        { type: "NumberSequence (F64)", input: "NumberSequence.new(0, 10)", bOp: 33, init: 108.60, reuse: 88.48, ratio: "1.2x" },
    ],

    // Dynamic Dispatchers
    ["Dynamic Dispatchers"]: [
        { type: "Int", input: "1000", bOp: 2, init: 46.56, reuse: 21.69, ratio: "2.1x" },
        { type: "UInt", input: "1000", bOp: 2, init: 44.85, reuse: 22.42, ratio: "2.0x" },
        { type: "Float", input: "3.14159", bOp: 1, init: 62.75, reuse: 36.66, ratio: "1.7x" },
    ],
}

export function BenchmarkResultTable() {
    const keys : string[] = []
    const data : BenchmarkResult[][] = []
    
    for(const [name,table] of Object.entries(resultBenchmarkData)) {
        keys.push(name)
        data.push(table)
    }
    
    return (
        data.map((t,i) => (
            <div className={"flex flex-col gap-2 leading-relaxed my-2"}>
                <b className={"py-2"}>{i + 1}.{" "}{keys[i]}</b>
                <DataTable columns={resultBenchmarkColumns} data={t}/>
            </div>
        ))
    )
}

export function BenchmarkMetrics() {
    return (
        <DataTable columns={columns} data={data}/>
    );
}