import "./App.css";

// Main Pages //
import HomePage from "./pages/Home/Home.tsx";
import DocumentationPage from "./pages/Docs/Docs.tsx";

// Pages for Bitstream //
import BitstreamPage from "./pages/Bitstream/BitstreamPage.tsx";
import BenchmarkPage from "./pages/Bitstream/Benchmark/BenchmarkPage.tsx";

// Components //
import { NavBar } from "./components/NavBar/NavBar.tsx";
import SideBar from "./components/SideBar/SideBar.tsx";

// Search //
import { SearchProvider } from "./components/Search/SearchContext.tsx";
import SearchOverlay from "./components/Search/SearchOverlay.tsx";

import { BrowserRouter, Routes, Route } from "react-router-dom";

export default function App() {
    return (
        <BrowserRouter basename={import.meta.env.BASE_URL}>
            <SearchProvider>
                <div className="h-dvh w-full bg-zinc-950 text-white flex flex-col overflow-hidden">
                    <NavBar />
                    <div className="flex flex-1 w-full min-w-0 min-h-0 bg-transparent">
                        <SideBar />
                        <main className="flex-1 min-w-0 w-full flex justify-center p-4 md:p-8 overflow-y-auto scrollbar-thumb-zinc-400 scrollbar-thin">
                            <SearchOverlay />
                            <Routes>
                                <Route path="/" element={<HomePage />} />
                                <Route path="/docs" element={<DocumentationPage />} />
                                <Route path="/bitstream/overview" element={<BitstreamPage />} />
                                <Route path="/bitstream/writerBenchmark" element={<BenchmarkPage />} />
                            </Routes>
                        </main>
                    </div>
                </div>
            </SearchProvider>
        </BrowserRouter>

    );
}