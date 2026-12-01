import {Component} from "react";
import {TableProperty} from "../../common.tsx";

import styles from "./BenchmarkComponent.module.css"

interface BenchmarksResults {
    Metrics : string[],
    Results : string[],
}

export interface BenchmarkComponentProps {
    title : string,
    input : string,
    componentReuse : BenchmarksResults,
    componentInit : BenchmarksResults,
    details? : React.ReactNode
}

function RenderBenchmarkResult(
    {componentReuse, componentInit}: BenchmarkComponentProps
) {
    const elements : React.ReactNode[] = []
    for(let i = 0; i < 2; i++){
        elements.push((
            <div className={"flex flex-col gap-1"}>
                <p>
                    <strong>{(i % 2 == 0) ? "Component Reuse + Write" : "Component Init + Write"}</strong>
                </p>
                <TableProperty 
                    Properties={
                        (i % 2 == 0) ? componentReuse.Metrics : componentInit.Metrics
                    } 
                    Values={
                        (i % 2 == 0) ? componentReuse.Results : componentInit.Results
                    }
                    PropertyLabel={"Metric"}
                    ValueLabel={"Result"}
                />
            </div>
        ))
    }
    
    return elements
}

export class BenchmarkComponent extends Component<BenchmarkComponentProps> {
    render() {
        return (
            <div className={styles.header}>
                <p className={`${styles.categoryLabel}`}>
                    <strong>{this.props.title}</strong>
                </p>
                <p className={"leading-relaxed"}>
                    <strong>Input:</strong>{" "}
                    <code className={styles.detailsLabel}>{this.props.input}</code>
                </p>
                <div className="w-full md:w-64 border border-slate-400 my-5 "></div>
                {RenderBenchmarkResult({
                    title : "",input : "",
                    componentReuse: this.props.componentReuse,
                    componentInit: this.props.componentInit,
                    details : this.props.details ?? null,
                }).map((element) => (
                    (element)
                ))}
                {this.props.details ?? null}
            </div>
        );
    }
}