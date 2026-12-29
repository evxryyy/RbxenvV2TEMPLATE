import {
    SquareExclamationPoint,
    Info,
} from "lucide-react";

interface ITableProperties {
    Properties : string[],
    Values : string[],
    PropertyLabel? : string,
    ValueLabel? : string,
}

interface NoteProps {
    childElement? : React.ReactNode
}

interface Column<T> {
    key: keyof T;
    label: string;
    render?: (value: T[keyof T], row: T) => React.ReactNode;
    className?: string;
}

interface DataTableProps<T> {
    columns: readonly Column<T>[];
    data: readonly T[];
}

interface CommandBarProps {
    top_nodes : React.ReactNode[];
    bottom_nodes : React.ReactNode[];
}

export function TableProperty({ Properties, Values,PropertyLabel,ValueLabel }: ITableProperties) {
    return (
        <div className={`overflow-x-auto my-3`}>
            <table className={`min-w-full md:min-w-max border-collapse border border-slate-400 text-sm 
            text-left text-gray-800`}>
                <thead>
                <tr className={`bg-slate-950 font-semibold text-gray-100`}>
                    <th className={`border border-gray-700 px-4 py-2`}>{PropertyLabel ?? "Property"}</th>
                    <th className="border border-gray-700 px-4 py-2 text-center">{ValueLabel ?? "Value"}</th>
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

export function ImportantNote({ childElement } : NoteProps) {
    return (
        <div className={`overflow-x-auto my-3 border-l border-purple-900 border-l-4 pl-4`}>
            <div className={"inline-flex gap-1.5 items-center justify-center"}>
                <SquareExclamationPoint color="#59168b"/>
                <p className={`text-purple-900`}>Important</p>
            </div>
            {childElement ?? null}
        </div>
    )
}

export function Note({ childElement } : NoteProps) {
    return (
        <div className={`overflow-x-auto my-3 border-l border-sky-800 border-l-4 pl-4`}>
            <div className={"inline-flex gap-1.5 items-center justify-center"}>
                <Info color="#00598a"/>
                <p className={`text-sky-800`}>Note</p>
            </div>
            {childElement ?? null}
        </div>
    )
}

export function DataTable<T>({columns, data}: DataTableProps<T>) {
    return (
        <div className="w-full overflow-x-auto md:scrollbar-thumb-blue-600 md:scrollbar-thin">
            <table className="w-full border-collapse text-left text-sm">
                <thead>
                <tr className="border-b border-white/20">
                    {columns.map((column) => (
                        <th
                            key={String(column.key)}
                            className={`px-0 py-3 pr-6 font-semibold text-white ${column.className ?? ""}`}>
                            {column.label}
                        </th>
                    ))}
                </tr>
                </thead>
                <tbody>
                {data.map((row, index) => (
                    <tr
                        key={index}
                        className="border-b border-white/[0.06] last:border-0">
                        {columns.map((column) => (
                            <td
                                key={String(column.key)}
                                className={`py-4 pr-6 text-neutral-300 ${column.className ?? ""}`}>
                                {column.render
                                    ? column.render(row[column.key], row)
                                    : String(row[column.key] ?? "")}
                            </td>
                        ))}
                    </tr>
                ))}
                </tbody>
            </table>
        </div>
    );
}

export function ShellCommandBar({ top_nodes,bottom_nodes } : CommandBarProps) {
    return (
        <section className={"mt-2 border border-zinc-600 rounded-lg flex flex-col"}>
            <div className={"flex flex-row px-4 pt-2 bg-zinc-800/80 rounded-t-lg justify-base items-center text-center overflow-auto"}>
                <span className={"text-white font-sans flex mb-2 flex-row gap-1.5 text-sm text-center select-none overflow-auto"}>
                    {top_nodes.map((node) => (node))}
                </span>
            </div>
            <div className={"flex flex-row px-4 pt-2 bg-zinc-300/10 rounded-b-lg justify-base items-center text-center overflow-auto"}>
                <span className={"text-white font-sans flex mb-2 flex-row gap-1.5 text-sm text-center "}>
                    {bottom_nodes.map((node) => (node))}
                </span>
            </div>
        </section>
    )
}