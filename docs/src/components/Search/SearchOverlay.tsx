import {useEffect, useMemo} from "react";
import {Link, useLocation} from "react-router-dom";
import {X} from "lucide-react";

import styles from "./SearchOverlay.module.css"

import {useSearch} from "./SearchContext.tsx";
import {searchPage} from "./SearchPages.tsx";

export default function SearchOverlay() {
    const {query, clearQuery} = useSearch();
    const {pathname} = useLocation();

    const isOpen = query.trim() != "";
    const results = useMemo(() => searchPage(query), [query]);

    useEffect(() => {
        clearQuery();
    }, [pathname, clearQuery]);

    useEffect(() => {
        if(!isOpen) return;
        const onKeyDown = (event : KeyboardEvent) => {
            if(event.key == "Escape") clearQuery();
        };
        window.addEventListener("keydown", onKeyDown);
        return () => window.removeEventListener("keydown", onKeyDown);
    }, [isOpen, clearQuery]);

    useEffect(() => {
        if(isOpen) document.body.style.overflow = "hidden";
        return () => {
            document.body.style.overflow = "unset"
        };
    },[isOpen])

    if(!isOpen) return null;

    return (
        <div
            id="searchBarHeader"
            className={`fixed w-full md:w-8/12 h-full md:w-10/12 md:h-10/12 z-50 ${styles.overlayEnter}`}>
            <div className={"w-full h-full md:border md:border-sky-800 md:shadow-[0_0_50px_-12px_rgba(99,102,241,0.4)] bg-zinc-900 md:bg-zinc-900/50 flex flex-col items-center px-3 py-3 overflow-auo rounded-lg"}>
                <div className={"w-full bg-zinc-900 md:bg-zinc-900/50 flex flex-row items-center py-2 justify-center md:justify-start rounded-lg"}>
                    <p
                        id="searchBarHeaderLabel"
                        className={"ml-2 font-sans leading-relaxed text-sm "}>
                        {results.length} Corresponding pages for: {query}
                    </p>
                    <X
                        onClick={clearQuery}
                        aria-label="Close search"
                        className={"ml-auto mr-2 rounded-lg  md:bg-transparent transition-all duration-150 cursor-pointer"}
                    />
                </div>

                <div className={"w-full flex flex-col pb-4"}>
                    {results.length == 0 ? (
                        <p className={"mt-4 ml-2 font-sans leading-relaxed text-sm "}>
                            No pages found.
                        </p>
                    ) : (
                        results.map((page) => (
                            <Link
                                key={page.NavigateTo}
                                to={page.NavigateTo}
                                onClick={clearQuery}
                                className={`block w-full cursor-pointer ${styles.itemEnter}`}>
                                {page.Element}
                            </Link>
                        ))
                    )}
                </div>
            </div>
        </div>
    );
}