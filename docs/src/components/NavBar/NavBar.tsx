import { Search } from "lucide-react";
import styles from "./NavBar.module.css";
import { Link } from "react-router-dom";

import {useSearch} from "../Search/SearchContext.tsx";

function SearchBar() {
    const {query, setQuery} = useSearch();
    return (
        <div className={styles.searchBar}>
            <Search className={styles.icon} />
            <input
                type="text"
                placeholder="Search..."
                className={styles.inputField}
                value={query}
                onChange={(e) => setQuery(e.target.value)}
            />
        </div>
    )
}

export function NavBar() {
    return (
        <header className={styles.navBar}>
            <nav className={styles.navigation}>
                <p className={styles.text}>
                    @Copyright evxryyy 2026-2027
                </p>
                <Link to="/" className={styles.ref}>
                    Rbxenv
                </Link>
                <SearchBar />
            </nav>
        </header>
    );
}