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