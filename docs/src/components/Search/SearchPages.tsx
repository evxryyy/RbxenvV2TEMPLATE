import type {ReactNode} from "react";
import {
    Search
} from "lucide-react"

export interface SearchablePage {
    Name : string,
    NavigateTo : string,
    Element : ReactNode,
    LinkedPages : string[],
}

export const PAGES_LIST : SearchablePage[] = [
    {
        Name : "Bitstream",
        NavigateTo : "/bitstream/overview",
        Element : (
            <div
                className={"w-full bg-zinc-900 flex flex-row items-center py-4 mt-4 rounded-lg"}>
                <Search className={"text-indigo-400 drop-shadow-[0_0_8px_rgba(99,102,241,0.8)]"}/>
                <div className={"flex flex-col"}>
                    <p className={"ml-2 font-sans leading-relaxed text-sm"}>Bitstream</p>
                    <p className={"ml-2 font-sans leading-relaxed text-sm text-gray-600"}>Roblox framework for Binary Serialization with schema/schemaless</p>
                </div>
            </div>
        ),
        LinkedPages : ["Bitstream Benchmark"]
    },
    {
        Name : "Bitstream Benchmark",
        NavigateTo : "/bitstream/benchmark",
        Element : (
            <div
                className={"w-full bg-zinc-900 flex flex-row items-center py-4 mt-4 rounded-lg"}>
                <Search className={"text-indigo-400 drop-shadow-[0_0_8px_rgba(99,102,241,0.8)]"}/>
                <div className={"flex flex-col"}>
                    <p className={"ml-2 font-sans leading-relaxed text-sm"}>Bitstream Benchmark</p>
                    <p className={"ml-2 font-sans leading-relaxed text-sm text-gray-600"}>Read and write benchmark results for Bitstream (Roblox-ts)</p>
                </div>
            </div>
        ),
        LinkedPages : []
    },
]

function normalize(text : string) : string {
    return text.normalize("NFD").replace(/[\u0300-\u036f]/g, "").toLowerCase().trim();
}

export function searchPage(input : string) : SearchablePage[] {
    const query = normalize(input);
    if(query == "") return [];

    const matches = PAGES_LIST.filter((page) => normalize(page.Name).includes(query));
    const results = new Set<SearchablePage>(matches);

    for(const page of matches) {
        for(const linkedName of page.LinkedPages) {
            const linked = PAGES_LIST.find((p) => p.Name == linkedName);
            if(linked) results.add(linked);
        }
    }

    return Array.from(results);
}