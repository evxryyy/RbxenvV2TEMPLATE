export interface ConstructorConfiguration {
    UseAutoAllocation : boolean,
    Size? : number,
    MaximumAllowedSize? : number,
    SourceBuffer? : buffer,
}

export interface ByteData {
    bits : number,
    bytes : number,
    isUnsigned : boolean,
}

export type Quaternion = {
    x : number,
    y : number,
    z : number,
    w : number,
}

export type RotationCurveKeyOption = "Quaternion" | "Normal" | "Quantized" | "CFrameF32" | "CFrameF24"
export type FloatCurveKeyOption = "Normal" | "F32" | "F16" | "F24"
export type ColorSequenceOption = "Normal" | "F32" | "F64" | "F24"
export type NumberSequenceOption = "Normal" | "F16" | "F64" | "F24"

export type ValidSignedIntegerBits = 8 | 16 | 24 | 32 | 40 | 48 | 54
export type ValidUnsignedIntegerBits = 1 | 8 | 16 | 24 | 32 | 40 | 48 | 54
export type ValidFloatBits = 8 | 16 | 24 | 32 | 64

export type Int = `I${ValidSignedIntegerBits}` | `I${ValidSignedIntegerBits}:${number}`
export type Uint = `U${ValidUnsignedIntegerBits}` | `U${ValidUnsignedIntegerBits}:${number}`
export type Float = `F${ValidFloatBits}` | `F${ValidFloatBits}:${number}`

export type String = {Type : "String" | `String:${number}`,Length : number}
export type PrefixedString = "PrefixedString" | `PrefixedString:${number}`

export type Bool1 = "Bool1" | `Bool1:${number}`
export type Bool8 = "Bool8" | `Bool8:${number}`

export type Vector2 = 
    "Vector2float24" | `Vector2float24:${number}` |
    "Vector2float32" | `Vector2float32:${number}` |
    "Vector2int16" | `Vector2int16:${number}` |
    "Vector2uint16" | `Vector2uint16:${number}` |
    "Vector2" | `Vector2:${number}`

export type Vector3 =
    "Vector3float24" | `Vector3float24:${number}` |
    "Vector3float32" | `Vector3float32:${number}` |
    "Vector3int16" | `Vector3int16:${number}` |
    "Vector3uint16" | `Vector3uint16:${number}` |
    "Vector3" | `Vector3:${number}`

export type CFrame = 
    "CFrameF64" | `CFrameF64:${number}` |
    "CFrameF32" | `CFrameF32:${number}` |
    "CFrameF24" | `CFrameF24:${number}` |
    "CFrameQuaternion" | `CFrameQuaternion:${number}` |
    "CFrameQuantized" | `CFrameQuantized:${number}`

export type Color3 = 
    "Color3" | `Color3:${number}` |
    "Color3F24" | `Color3F24:${number}` |
    "Color3F32" | `Color3F32:${number}` |
    "Color3F64" | `Color3F64:${number}`

export type UDim = "UDim" | `UDim:${number}`
export type UDim2 = "UDim2" | `UDim2:${number}`

export type Rect = 
    "RectFloat24" | `RectFloat24:${number}` |
    "RectFloat32" | `RectFloat32:${number}` |
    "Rect" | `Rect:${number}`

export type Enum = "Enum" | `Enum:${number}`

export type Region3 = 
    "Region3" | `Region3:${number}` |
    "Region3Quaternion" | `Region3Quaternion:${number}` |
    "Region3CFrameF32" | `Region3CFrameF32:${number}` |
    "Region3CFrameF24" | `Region3CFrameF24:${number}` | 
    "Region3Quantized" | `Region3Quantized:${number}` |
    "Region3int16" | `Region3int16:${number}`

export type RotationCurveKey =
    {Type : "RotationCurveKey" | `RotationCurveKey:${number}`, Option : RotationCurveKeyOption }

export type FloatCurveKey =
    {Type : "FloatCurveKey" | `FloatCurveKey:${number}`, Option : FloatCurveKeyOption }

export type ColorSequence =
    "ColorSequence" | `ColorSequence:${number}`

export type NumberSequence =
    {Type : "NumberSequence" | `NumberSequence:${number}`, Option : NumberSequenceOption }

export type NumberRange = 
    "NumberRange" | `NumberRange:${number}` |
    "NumberRangeF16" | `NumberRangeF16:${number}` |
    "NumberRangeF24" | `NumberRangeF24:${number}` |
    "NumberRangeF64" | `NumberRangeF64:${number}`

export type Instance = "Instance" | `Instance:${number}`

export type UncompiledArray = readonly (BitstreamTypeNames | UncompiledArray)[];
export type UncompiledStruct = {readonly [key: string]: Exclude<BitstreamTypeNames,"Struct"> | UncompiledStruct}

export type Array = {
    Type : "Array",
    Types : BitstreamTypeNames[]
}

export type Struct = {
    Type : "Struct",
    Fields : Record<string,BitstreamTypeNames>
}

export type BitstreamTypeNames = 
    Int | Uint | Float |
    String | PrefixedString |
    Bool1 | Bool8 |
    Vector2 | Vector3 |
    CFrame |
    Color3 |
    UDim | UDim2 |
    Rect |
    Enum |
    Region3 | 
    RotationCurveKey | FloatCurveKey |
    ColorSequence | NumberSequence |
    NumberRange |
    Instance |
    Array | Struct
    