import styles from "./BitstreamPage.module.css"

export default function BitstreamPage() {
    return (
        <div className={`w-full min-w-0`}>
            <header className={`${styles.header}`}>

                {/* Overview */}
                <section className={`${styles.overviewLabel}`}>
                    <h1 className={`${styles.title}`}>Bitstream Overview</h1>
                    <span>
                        Bitstream is <b>RbxEnv's binary</b> serialization library for Roblox.
                        It provides tools for writing values into buffers, reading them back, and describing
                        structured data through reusable schemas.
                        Roblox's native <code>buffer</code> API provides the foundation. Bitstream builds on it
                        with additional numeric widths, compact floating-point representations, encodings for Roblox
                        data types, and higher-level serialization APIs.
                        The purpose is to make binary layouts easier to work with while keeping their trade-offs
                        visible. Bitstream does not guarantee that every input becomes smaller: the result depends on
                        the formats you choose, the structure of your data, and any metadata included by the API.
                    </span>
                </section>
                <div className={"w-full  h-0.5 bg-zinc-500 rounded-xl my-4"}></div>

                {/* Uses cases */}
                <section className={`${styles.overviewLabel}`}>
                    <h2>When to use Bitstream</h2>
                    <span>
                        Bitstream is useful when you need control over how values are reprensented as binary data.
                        Typical uses include preparing network payloads, constructing storage formats, or repeatedly
                        encoding a know data structure.
                        It can help when the default representation is larger than your application needs or when
                        implementing each conversion manuallly would add unnecessary complexity to your code.
                        It is not a replacement for your networking or persistence system. Your application remains
                        responsible for transporting buffers, validating incoming data, handling failures, and
                        managing compatibility between versions.
                    </span>
                </section>
                <div className={"w-full  h-0.5 bg-zinc-500 rounded-xl my-4"}></div>

                {/* Library organization */}
                <section className={`${styles.overviewLabel}`}>
                    <h2>How the library is organized</h2>
                    <span>
                        Bitstream separates the responsibilities involved in serialization. Writer functions place values
                        into a destination buffer and advance the writer's offset. Reader functions access values from
                        a buffer at an explicit offset. Schema APIs describe how arrays and structs should be traversed
                        and encoded. This separation lets you choose how much control you need. You can define a layout
                        field by field, describe a larger structure with a schema, or combine these approaches where
                        appropriate.
                    </span>
                </section>
                <div className={"w-full  h-0.5 bg-zinc-500 rounded-xl my-4"}></div>

                {/* Reading/Writing */}
                <section className={`${styles.overviewLabel}`}>
                    <h2>Direct reading and writing</h2>
                    <span>
                        Direct operations are intented for code that needs an explicit binary layout. You choose the
                        format for each field and use the matching reader the reconstruct it.
                        A writer holds the destination buffer and its current position. Its configuration determines
                        how capacity checks and automatic allocation are handled. Reader functions receive the source
                        buffer and the offset to read from; there is no reader object whose cursor must be maintained.
                        The layout is a contract. If you write a signed 24-bit integer followed by a 32-bit float.
                        the reading code must use the same formats at the corresponding offsets. A raw buffer does not
                        describe those choices by itself.
                    </span>
                </section>
                <div className={"w-full  h-0.5 bg-zinc-500 rounded-xl my-4"}></div>

                {/* Schema Serialization */}
                <section className={`${styles.overviewLabel}`}>
                    <h2>Schema-based serialization</h2>
                    <span>
                        Schemas describe the layout of arrays and structs without requiring you to write every field
                        manually. They can specify primitive formats, repeated values, fixed-length strings and
                        nested structures.
                        Arrays describe ordered data. Structs associate formats with named fields. Bitstream
                        compiles these descriptors into an internal layout that can be reused for subsequent
                        operations. Struct field names are sorted during compilation, so their layout is not based on table
                        insertion order. This does not remove the need to keep the schemas compatible between the code 
                        writing and reading the data. Compiled layouts are cached by descriptor. Treat a schema as immutable
                        after its first use create a new descriptor when the structure needs to change.
                    </span>
                </section>
                <div className={"w-full  h-0.5 bg-zinc-500 rounded-xl my-4"}></div>

                {/* Integers Formats */}
                <section className={`${styles.overviewLabel}`}>
                    <h2>Integer formats</h2>
                    <span>
                        Bitstream supports signed integer widths of <b>1, 8, 16, 24, 32, 40, 48, and 54 bits</b>, 
                        and unsigned widths of <b>1, 8, 16, 24, 32, 40, 48, and 54 bits</b>.
                        These options let you select a range that matches your application. 
                        For example, a value that does not fit in 16 bits may fit in 24 bits without requiring a 
                        32-bit representation.
                        Signed and unsigned formats have different ranges. 
                        Use an unsigned format only when negative values are not part of the contract, 
                        and validate that values stay within the selected range.
                        The width describes the numeric format, 
                        not a promise that consecutive fields are densely packed together.
                        A 54-bit integer occupies seven bytes, and the direct U1 operation uses the library’s 
                        byte-oriented offset convention rather than automatically packing successive calls into 
                        one byte. Luau numbers also have precision limits. 
                        An unsigned 54-bit format does not make every integer 
                        in its theoretical range exactly representable as a Luau number.
                    </span>
                </section>
                <div className={"w-full  h-0.5 bg-zinc-500 rounded-xl my-4"}></div>

                {/* Floats Formats */}
                <section className={`${styles.overviewLabel}`}>
                    <h2>Floating-point formats</h2>
                    <span>
                        Bitstream provides <b>F8, F16, F24, F32, and F64</b> representations. 
                        Each format has its own range and precision characteristics; 
                        these are not interchangeable storage sizes for the same exact result.
                        Smaller representations can be appropriate for approximate values such as visual parameters 
                        or bounded measurements. Values that require greater accuracy 
                        or a wider range may need a larger format.
                        Precision should be evaluated at the magnitudes your application uses. 
                        A format that produces a small error near zero can produce a more noticeable error 
                        for larger values. Bitstream also includes automatic floating-point selection. 
                        Use it when its selection behavior fits your requirements; 
                        use an explicit format when the representation must remain predictable.
                    </span>
                </section>
                <div className={"w-full  h-0.5 bg-zinc-500 rounded-xl my-4"}></div>

                {/* Strings & Booleans Formats */}
                <section className={`${styles.overviewLabel}`}>
                    <h2>Strings and booleans</h2>
                    <span>
                        Bitstream supports strings written with an externally known length and 
                        length-prefixed strings. For a string without a stored length, 
                        the reading code must receive the correct length separately.
                        String lengths are measured in bytes. 
                        A <b>UTF-8</b> character can occupy more than one byte, 
                        so a character count is not necessarily the size required in the buffer.
                        Boolean formats include an individual boolean representation and Bool8, 
                        which groups eight boolean values into one byte. 
                        The Bool8 reader returns both the decoded values and their majority result; 
                        use its <code>value</code> field when you need the decoded boolean array.
                    </span>
                </section>
                <div className={"w-full  h-0.5 bg-zinc-500 rounded-xl my-4"}></div>

                {/* Roblox Types */}
                <section className={`${styles.overviewLabel}`}>
                    <h2>Roblox data types</h2>
                    <span>
                        Bitstream includes dedicated encodings 
                        for <code>vectors, integer vectors, CFrame, Color3, UDim, UDim2, Rect, regions, ranges, sequences, curve keys, enum items</code>.
                        Some types provide multiple representations. 
                        Depending on the type, you can choose reduced floating-point precision, quaternion-based rotation encoding,
                        or quantized values.
                        These alternatives are different encoding strategies, not simply different names for equivalent output. 
                        Choose them according to the range, precision, and reconstruction error your application can accept.
                        A type’s encoding can also have structural limits, such as a bounded number of sequence keypoints.
                        Consult its API reference before choosing a format for arbitrary input.
                    </span>
                </section>
                <div className={"w-full  h-0.5 bg-zinc-500 rounded-xl my-4"}></div>

                {/* Choosing formats */}
                <section className={`${styles.overviewLabel}`}>
                    <h2>Choosing formats</h2>
                    <span>
                        Choose formats from the requirements of your data rather than selecting the smallest option first.
                        For integers, establish the minimum and maximum values. 
                        For floating-point data, establish both the expected magnitude and acceptable error. 
                        For collections and strings, establish reasonable size limits.
                        If you use an automatic selection API, 
                        follow its contract for preserving or communicating type information. 
                        A matching decoder still needs to know how the encoded bytes should be interpreted.
                        For repeated structures, make these decisions part of a shared schema so they are explicit and easier to maintain.
                    </span>
                </section>
                <div className={"w-full  h-0.5 bg-zinc-500 rounded-xl my-4"}></div>

                {/* Capacity and safe mode */}
                <section className={`${styles.overviewLabel}`}>
                    <h2>Capacity and safe mode</h2>
                    <span>
                        Direct writers need enough buffer capacity for the values they encode. 
                        You can provide capacity in advance or use automatic allocation where supported.
                        When the final size is known, preallocation avoids repeated growth and copying. 
                        Automatic allocation is convenient, but should not be treated as free when writing many small values.
                        Safe-mode checks help detect invalid accesses. 
                        They do not establish that a decoded value is meaningful or authorized in your application.
                        A readable number can still be an invalid quantity, position, or identifier.
                    </span>
                </section>
                <div className={"w-full  h-0.5 bg-zinc-500 rounded-xl my-4"}></div>

                {/* Compatibility and versioning */}
                <section className={`${styles.overviewLabel}`}>
                    <h2>Compatibility and versioning</h2>
                    <span>
                        A binary layout is part of your application’s interface. 
                        Changing a format, field order, string length, or schema may make existing data incompatible.
                        If buffers are saved or exchanged between different application versions, 
                        decide how those versions will be identified and handled. 
                        Versioning the package and versioning your own data format are separate responsibilities.
                        Enum serialization also deserves attention: 
                        the current implementation derives identifiers from the runtime’s enumeration list. 
                        Do not assume those identifiers form a permanent cross-version mapping without verifying the environments involved.
                    </span>
                </section>
                <div className={"w-full  h-0.5 bg-zinc-500 rounded-xl my-4"}></div>

                {/* Testing */}
                <section className={`${styles.overviewLabel}`}>
                    <h2>Testing your integration</h2>
                    <span>
                        Start with round-trip tests: encode a value, decode it using the intended layout,
                        and compare the result. 
                        Use exact comparisons for formats that preserve the tested values exactly, 
                        and an appropriate tolerance for lossy representations.
                        Include boundary values, negative numbers, zero, empty strings, multibyte text, 
                        nested structures, and realistic collection sizes.
                        For data received from elsewhere, test truncated buffers and unexpected values as well.
                        When buffers move between environments or versions, test that exchange directly. 
                        A successful round trip within one environment does not prove compatibility with another.
                    </span>
                </section>
                <div className={"w-full  h-0.5 bg-zinc-500 rounded-xl my-4"}></div>

                {/* What Bitstream does not provide */}
                <section className={`${styles.overviewLabel}`}>
                    <h2>What Bitstream does not provide</h2>
                    <span>
                        Bitstream is not encryption, a general-purpose compression algorithm, 
                        or a complete networking framework. 
                        Compact numeric encodings reduce the space used by selected values, 
                        but they do not automatically compress arbitrary content.
                        It also does not make live Roblox object references portable. 
                        References to runtime objects need an explicit strategy appropriate to your application.
                        Use Bitstream for the binary representation layer, and keep transport, authorization, 
                        persistence policy, and application-level validation in the systems responsible for them.
                    </span>
                </section>
                <div className={"w-full  h-0.5 bg-zinc-500 rounded-xl my-4"}></div>
                
            </header>
        </div>
    )
}