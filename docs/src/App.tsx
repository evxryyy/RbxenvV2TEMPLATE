import "./App.css";

// Main Pages //
import HomePage from "./pages/Home.tsx";
import DocumentationPage from "./pages/Docs.tsx";

// Pages for Bitstream //
import BitstreamPage from "./pages/Bitstream/BitstreamPage.tsx";
import BenchmarkPage from "./pages/Bitstream/BenchmarkPage.tsx";

// Components //
import { NavBar } from "./components/NavBar.tsx";
import SideBar from "./components/SideBar.tsx";

import { BrowserRouter, Routes, Route } from "react-router-dom";

export default function App() {
    return (
        <BrowserRouter basename={import.meta.env.BASE_URL}>
            <div className="min-h-dvh w-full bg-zinc-950 text-white flex flex-col">
                <NavBar />
                <div className="flex flex-1 w-full min-w-0 bg-transparent">
                    <SideBar />
                    <main className="flex-1 min-w-0 w-full flex justify-center p-4 md:p-8">
                        <Routes>
                            <Route path="/" element={<HomePage />} />
                            <Route path="/docs" element={<DocumentationPage />} />
                            <Route path="/bitstream/overview" element={<BitstreamPage />} />
                            <Route path="/bitstream/benchmark" element={<BenchmarkPage />} />
                        </Routes>
                    </main>
                </div>
            </div>
        </BrowserRouter>
    );
}