import styles from "./CodeBlock.module.css"

import {
    cloneElement,
    isValidElement, 
    type ReactElement
} from "react";


interface ElementProps<T> {
    value: T,
    style?: string,
    useBrackets?: boolean,
    trailing?: string
}

export function RbxtsCodeElement() {
    return (
        <div className={styles.root}>
            <pre>
                <code>
                    <span className="text-zinc-500">// Rbxts </span>
                    <br/>
                    <span className="text-rose-400">import</span> Bitstream <span
                    className="text-rose-400">from</span> 
                    <span className="text-emerald-400"> "@rbxts/bitstream"</span>
                    <br/>
                </code>
            </pre>
        </div>
    );
}

export function LuauCodeElement() {
    return (
        <div className={styles.root}>
            <pre>
                <code>
                    <span className="text-zinc-500">-- Luau </span>
                    <br/>
                    <span className="text-rose-400">const</span> Bitstream <span
                    className="text-rose-400">=</span>
                    <span className="text-blue-400"> require<span className="text-zinc-100">(</span>
                        <span className="text-emerald-400">"RE/Packages/Bitstream"</span>
                        <span className="text-zinc-100">)</span>
                    </span>
                    <br/>
                </code>
            </pre>
        </div>
    )
}

export function NumbersElement<T extends string>(
    { value,style } : ElementProps<T>
) {
    return (
        <div className={style ?? styles.root}>
            <pre className={"overflow-x-auto text-left"}>
                <code className={"font-mono text-sm  leading-relaxed text-zinc-300"}>
                    <span className="text-orange-500">{value ?? NaN}</span>
                    <br/>
                </code>
            </pre>
        </div>
    )
}

export function StringsElement<T extends string>(
    { value,style } : ElementProps<T>
) {
    return (
        <div className={style ?? styles.root}>
            <pre className={"overflow-x-auto text-left"}>
                <code className={"font-mono text-sm  leading-relaxed text-zinc-300"}>
                    <span className="text-emerald-400">{value ?? NaN}</span>
                    <br/>
                </code>
            </pre>
        </div>  
    )
}

export function BooleansElement<T extends string>(
    {value,style} : ElementProps<T>
) {
    return (
        <div className={style ?? styles.root}>
            <pre className={"overflow-x-auto text-left"}>
                <code className={"font-mono text-sm  leading-relaxed text-zinc-300"}>
                    <span className="text-sky-800">{value ?? NaN}</span>
                    <br/>
                </code>
            </pre>
        </div>
    )
}

export function ClassElements<T extends [string,string[]]>(
    {value,style} : ElementProps<T>
) {
    return (
        <div className={style ?? styles.root}>
            <pre className={"overflow-x-auto text-left"}>
                <code className={"font-mono text-sm  leading-relaxed text-zinc-300"}>
                    <span className={"text-rose-400"}>new</span>{" "}
                    <span className={"text-yellow-500"}>{value[0] ?? "Unknown"}</span>
                    (
                    {value[1].map((v,i) => (
                        <div className={"inline-flex overflow-x-auto"}>
                            <span className="text-orange-500">{v ?? NaN}</span>
                            {(i == value[1].length - 1 ? "" : ",")}
                        </div>
                    ))}
                    )
                </code>
            </pre>
        </div>
    )
}

export function FromClassElements<T extends [string,string,string[]]>(
    {value,style} : ElementProps<T>
) {
    return (
        <div className={style ?? styles.root}>
            <pre className={"overflow-x-auto text-left"}>
                <code className={"font-mono text-sm  leading-relaxed text-zinc-300"}>
                    <span className={"text-yellow-500"}>{value[0] ?? "_"}</span>.
                    <span className={"text-pink-300"}>{value[1] ?? "NAME"}</span>
                    (
                    {value[2].map((v,i) => (
                        <div className={"inline-flex overflow-x-auto"}>
                            <span className="text-orange-500">{v ?? NaN}</span>
                            {(i == value[2].length - 1 ? "" : ",")}
                        </div>
                    ))}
                    )
                </code>
            </pre>
        </div>
    )
}

export function EnumsElement<T extends string>(
    {value,style} : ElementProps<T>
) {
    return (
        <div className={style ?? styles.root}>
            <pre className={"overflow-x-auto text-left"}>
                <code className={"font-mono text-sm  leading-relaxed text-zinc-300"}>
                    <span className={"text-yellow-500"}>Enum</span>.
                    {
                        (value.match(/^Enum\.([^.]+)\.(.+)$/)?.slice(1) ?? []).map(
                            (part,i) => (
                                <div className={"inline-flex overflow-x-auto"}>
                                    {(i == value[1].length - 1 ? "" : ".")}
                                    <span className={"text-sky-500"}>
                                        {part}
                                    </span>
                                </div>
                            )
                        )
                    }
                </code>
            </pre>
        </div>
    )
}

function isSuperClassElement(node: React.ReactNode): boolean {
    if(!isValidElement<{value?: unknown}>(node)) return false;
    const value = node.props.value;
    if(!Array.isArray(value) || !Array.isArray(value[1])) return false;
    return value[1].some((child) => isValidElement(child));
}

export function SuperClassElements<T extends [string,React.ReactNode[]]>(
    {value,style,useBrackets,trailing} : ElementProps<T>
) {
    return (
        <div className={style ?? styles.root}>
            <pre className={"overflow-x-auto text-left"}>
                <code className={"font-mono text-sm leading-relaxed text-zinc-300"}>
                    <span className={"text-rose-400"}>new</span>{" "}
                    <span className={"text-yellow-500"}>{value[0] ?? "Unknown"}</span>
                    ({useBrackets ? "[" : ""}
                    {value[1].map((v,i) => {
                        const comma = (i == value[1].length - 1 ? "" : ",");
                        const isSuper = isSuperClassElement(v);
                        return (
                            <div className={"flex flex-col ml-4"}>
                                <div className={"inline-flex flex-row"}>
                                    {isSuper ? cloneElement(v as ReactElement<{trailing?: string}>,{trailing: comma}) : v}
                                    <p className={"block md:block leading-relaxed"}>
                                        {isSuper ? "" : comma}
                                    </p>
                                </div>
                            </div>
                        )
                    })}
                    {useBrackets ? "]" : ""}){trailing}
                </code>
            </pre>
        </div>
    )
}

export function ArraysElement(
    {value,style} : ElementProps<React.ReactNode[]>
) {
    return (
        <div className={style ?? styles.root}>
            <pre>
                <code>
                    <span className="text-zinc-100">[
                        {value.map((v,i) => (
                            <span>
                                {(v)}{(i == value.length - 1 ? "" : ",")}
                            </span>
                        ))}
                        ]
                    </span>
                    <br/>
                </code>
            </pre>
        </div>
    )
}