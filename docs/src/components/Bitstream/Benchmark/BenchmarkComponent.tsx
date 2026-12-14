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
        metric: "Init ms",
        description: "Total execution time in milliseconds using a new Writer for every operation."
    },
    {
        metric: "Reuse ms",
        description: "Total execution time in milliseconds using a single reused Writer."
    },
    {
        metric: "Init/Reuse",
        description: "Ratio between Init and Reuse execution times."
    },
    {
        metric: "note",
        description: "Errors or discrepancies detected during validation."
    }
];

export function BenchmarkMetrics() {
    return (
        <DataTable
            columns={columns}
            data={data}
        />
    );
}