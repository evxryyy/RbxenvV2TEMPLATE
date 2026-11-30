import styles from "./BitstreamPage.module.css"

import { useNavigate } from "react-router-dom";

export default function BitstreamPage() {
    const navigate = useNavigate();
    
    return (
        <div className={`w-full min-w-0`}>
            <header className={`${styles.header}`}>
                <h1 className={`${styles.title}`}>Bitstream</h1>
                
                <div className={`${styles.overviewLabel}`}>
                    <p className={"leading-relaxed"}>
                        Bitstream is a binary serialization framework that supports both schema-based and schema-less serialization.
                        In addition, it can read and write data just like a standard buffer, while supporting more than <strong>77</strong> types.
                    </p>

                    <p className="leading-relaxed w-full">
                        Auto-allocation is supported by this framework and can be managed very easily. 
                        In most cases, you only need basic knowledge of how to use Roblox's native buffers.
                    </p>

                    <p className="leading-relaxed w-full">
                        For those interested in learning more, feel free to check out the{"  "}
                        <button onClick={() => navigate("/bitstream/benchmark")}>
                            <code className={`text-sky-800 underline rounded-2xl  text-center`}>
                                Benchmarks
                            </code>
                        </button>
                        {" "}or the{" "}
                        <button>
                            <code className={`text-sky-800 underline rounded-2xl text-center`}>
                                API
                            </code>
                        </button>
                        .
                    </p>
                    
                </div>
            </header>
        </div>
    )
}