import {createContext, useCallback, useContext, useMemo, useState, type ReactNode} from "react";

type SearchContextValue = {
    query : string,
    setQuery : (query : string) => void,
    clearQuery : () => void,
}

const SearchContext = createContext<SearchContextValue | null>(null);

export function SearchProvider({ children } : { children : ReactNode }) {
    const [query, setQuery] = useState<string>("");
    const clearQuery = useCallback(() => setQuery(""), []);

    const value = useMemo(
        () => ({ query, setQuery, clearQuery }),
        [query, clearQuery]
    );

    return <SearchContext.Provider value={value}>{children}</SearchContext.Provider>;
}

export function useSearch() : SearchContextValue {
    const context = useContext(SearchContext);
    if(context === null) throw new Error("useSearch must be used inside <SearchProvider>");
    return context;
}