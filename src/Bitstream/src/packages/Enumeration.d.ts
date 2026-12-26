import {
    Int, Uint, Float, String,
    RotationCurveKey, FloatCurveKey,
    NumberSequence,
    
    ValidFloatBits, ValidSignedIntegerBits, ValidUnsignedIntegerBits,
    RotationCurveKeyOption, FloatCurveKeyOption,
    NumberSequenceOption,
    
    BitstreamTypeNames, 
    UncompiledArray, Array,
    UncompiledStruct,Struct,
} from "./TypeHelper";

interface BitstreamEnumeration {
    I8 : 0x0,
    I16: 0x1,
    I24: 0x2,
    I32: 0x3,
    I40: 0x4,
    I48: 0x5,
    I54: 0x6,
    U1: 0x7,
    U8: 0x8,
    U16: 0x9,
    U24: 0xa,
    U32: 0xb,
    U40: 0xc,
    U48: 0xd,
    U54: 0xe,
    F8: 0xf,
    F16: 0x10,
    F24: 0x11,
    F32: 0x12,
    F64: 0x13,
    String: 0x14,
    PrefixedString: 0x15,
    Bool1: 0x16,
    Bool8: 0x17,
    Vector2float24: 0x18,
    Vector2float32: 0x19,
    Vector2int16: 0x1a,
    Vector2uint16: 0x1b,
    Vector2: 0x1c,
    Vector3float24: 0x1d,
    Vector3float32: 0x1e,
    Vector3int16: 0x1f,
    Vector3uint16: 0x20,
    Vector3: 0x21,
    CFrameQuaternion: 0x22,
    CFrameF24: 0x23,
    CFrameF32: 0x24,
    CFrameF64: 0x25,
    CFrameQuantized: 0x26,
    Color3: 0x27,
    UDim: 0x28,
    UDim2: 0x29,
    RectFloat24: 0x2a,
    RectFloat32: 0x2b,
    Rect: 0x2c,
    Enum: 0x2d,
    Region3: 0x2e,
    Region3Quaternion: 0x2f,
    Region3CFrameF24: 0x30,
    Region3CFrameF32: 0x31,
    Region3Quantized: 0x32,
    RotationCurveKey: 0x33,
    RotationCurveKeyQuaternion: 0x34,
    RotationCurveKeyCFrameF24: 0x35,
    RotationCurveKeyCFrameF32: 0x36,
    RotationCurveKeyQuantized: 0x37,
    FloatCurveKey : 0x38,
    FloatCurveKeyF16: 0x39,
    FloatCurveKeyF24: 0x3a,
    FloatCurveKeyF32: 0x3b,
    ColorSequence: 0x3c,
    NumberRange: 0x3d,
    NumberRangeF16: 0x3e,
    NumberRangeF24: 0x3f,
    NumberRangeF64: 0x40,
    NumberSequence: 0x41,
    NumberSequenceF16: 0x42,
    NumberSequenceF24: 0x43,
    NumberSequenceF64: 0x44,
    Instance: 0x45,
    Array: 0x46,
    Struct: 0x47,
    Region3int16: 0x48
}

interface SchemaBuilder {
    Configuration : { EnableTypeVerification : boolean, }
    Int<T extends ValidSignedIntegerBits | `${ValidSignedIntegerBits}` | `${ValidSignedIntegerBits}:${number}`>(this: void, spec : T) : Int
    Uint<T extends ValidUnsignedIntegerBits | `${ValidUnsignedIntegerBits}` | `${ValidUnsignedIntegerBits}:${number}`>(this: void, spec : T) : Uint
    Float<T extends ValidFloatBits | `${ValidFloatBits}` | `${ValidFloatBits}:${number}`>(this: void, spec : T) : Float
    String<T extends number | string>(this: void, spec : T,len : number) : String
    
    RbxType<S extends BitstreamTypeNames>(this: void, spec : S) : BitstreamTypeNames
    
    RotationCurveKey<T extends number | string>(this: void, spec : T,option? : RotationCurveKeyOption) : RotationCurveKey
    FloatCurveKey<T extends number | string>(this: void, spec : T,option? : FloatCurveKeyOption) : FloatCurveKey
    NumberSequence<T extends number | string>(this: void, spec : T,option? : NumberSequenceOption) : NumberSequence
    
    Array<T extends unknown>(this: void, array : UncompiledArray) : Array
    Struct<T extends unknown>(this: void, struct : UncompiledStruct) : Struct
    
    ["Dictionary"]: SchemaBuilder["Struct"]
}

interface Enumeration {
    ECP : "",
    BitstreamEnumeration : BitstreamEnumeration;
    SchemaBuilder : SchemaBuilder;

    fromValue(this: void, n: number): keyof BitstreamEnumeration;
    ChangeRuntimeVerificationState(this: void, state: boolean): void;
}

declare const Enumeration: Enumeration;
export = Enumeration;
