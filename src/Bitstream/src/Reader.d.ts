declare namespace Reader {
    export let enabledSafeMode: boolean;
    export const OUT_OF_BOUNDS_ERROR: string;

    // Signed integers
    export function readi8(b: buffer,offset: number) : number
    export function readi16(b: buffer,offset: number) : number
    export function readi24(b: buffer,offset: number) : number
    export function readi32(b: buffer,offset: number) : number
    export function readi40(b: buffer,offset: number) : number
    export function readi48(b: buffer,offset: number) : number
    export function readi54(b: buffer,offset: number) : number
    
    // Unsigned integers
    export function readu1(b: buffer,offset: number) : number
    export function readu8(b: buffer,offset: number) : number
    export function readu16(b: buffer,offset: number) : number
    export function readu24(b: buffer,offset: number) : number
    export function readu32(b: buffer,offset: number) : number
    export function readu40(b: buffer,offset: number) : number
    export function readu48(b: buffer,offset: number) : number
    export function readu54(b: buffer,offset: number) : number
    
    // Floats
    export function readf8(b: buffer,offset: number) : number
    export function readf16(b: buffer,offset: number) : number
    export function readf24(b: buffer,offset: number) : number
    export function readf32(b: buffer,offset: number) : number
    export function readf64(b: buffer,offset: number) : number
    
    // Strings
    export function readstring(b: buffer,offset: number,length: number) : string
    export function readprefixedstring(b: buffer,offset: number) : string
    
    // Booleans
    export function readbool1(b: buffer,offset: number) : boolean
    export function readbool8(b: buffer,offset: number) : {value: boolean[],majority: boolean}
    
    // Vector2
    export function readvector2float24(b: buffer,offset: number) : Vector2
    export function readvector2float32(b: buffer,offset: number) : Vector2
    export function readvector2int16(b: buffer,offset: number) : Vector2int16
    export function readvector2uint16(b: buffer,offset: number) : Vector2
    export function readvector2(b: buffer,offset: number) : Vector2
    
    // Vector3
    export function readvector3float24(b: buffer,offset: number) : Vector3
    export function readvector3float32(b: buffer,offset: number) : Vector3
    export function readvector3int16(b: buffer,offset: number) : Vector3int16
    export function readvector3uint16(b: buffer,offset: number) : Vector3
    export function readvector3(b: buffer,offset: number) : Vector3
    
    // CFrame
    export function readcframequaternion(b: buffer,offset: number) : CFrame
    export function readcframef24(b: buffer,offset: number) : CFrame
    export function readcframef32(b: buffer,offset: number) : CFrame
    export function readcframequantized(b: buffer,offset: number) : CFrame
    export function readcframef64(b: buffer,offset: number) : CFrame

    // UDim&2
    export function readudim(b: buffer,offset: number) : UDim
    export function readudim2(b: buffer,offset: number) : UDim2
    
    // Color3
    export function readcolor3(b: buffer,offset: number) : Color3
    
    // Rect
    export function readrectfloat24(b: buffer,offset: number) : Rect
    export function readrectfloat32(b: buffer,offset: number) : Rect
    export function readrect(b: buffer,offset: number) : Rect
    
    // Region3
    export function readregion3(b: buffer,offset: number) : Region3
    export function readregion3quaternion(b: buffer,offset: number) : Region3
    export function readregion3cframef24(b: buffer,offset: number) : Region3
    export function readregion3cframef32(b: buffer,offset: number) : Region3
    export function readregion3int16(b: buffer,offset: number) : Region3int16
    export function readregion3quantized(b: buffer,offset: number) : Region3
    
    // Enum
    export function readenum<T extends EnumItem>(b: buffer,offset: number) : T
    
    // RotationCurveKey
    export function readrotationcurvekey(b: buffer,offset: number) : RotationCurveKey
    export function readrotationcurvekeyquaternion(b: buffer,offset: number) : RotationCurveKey
    export function readrotationcurvekeycframef24(b: buffer,offset: number) : RotationCurveKey
    export function readrotationcurvekeycframef32(b: buffer,offset: number) : RotationCurveKey
    export function readrotationcurvekeyquantized(b: buffer,offset: number) : RotationCurveKey
    
    // FloatCurveKey
    export function readfloatcurvekey(b: buffer,offset: number) : FloatCurveKey
    export function readfloatcurvekeyf24(b: buffer,offset: number) : FloatCurveKey
    export function readfloatcurvekeyf32(b: buffer,offset: number) : FloatCurveKey
    export function readfloatcurvekeyf16(b: buffer,offset: number) : FloatCurveKey
    
    // ColorSequence
    export function readcolorsequence(b: buffer,offset: number) : ColorSequence
    
    // NumberRange
    export function readnumberrange(b: buffer,offset: number) : NumberRange
    export function readnumberrangef16(b: buffer,offset: number) : NumberRange
    export function readnumberrangef24(b: buffer,offset: number) : NumberRange
    export function readnumberrangef64(b: buffer,offset: number) : NumberRange
    
    // NumberSequence
    export function readnumbersequence(b: buffer,offset: number) : NumberSequence
    export function readnumbersequencef16(b: buffer,offset: number) : NumberSequence
    export function readnumbersequencef24(b: buffer,offset: number) : NumberSequence
    export function readnumbersequencef64(b: buffer,offset: number) : NumberSequence
}

export = Reader;
