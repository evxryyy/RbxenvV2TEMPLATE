declare namespace Writer {
    export type Writer = {
        buffer: buffer,
        size: number,
        offset: number,
        autoAllocation: boolean,
        enabledSafeMode: boolean,
    } 
    
    type Configuration = {
        size: number,
        autoAllocation?: boolean,
        enabledSafeMode?: boolean,
    }
    
    export function init(configuration: Configuration): Writer
    
    // Signed integers    
    export function writei8(writer: Writer,value: number) : void
    export function writei16(writer: Writer,value: number) : void
    export function writei24(writer: Writer,value: number) : void
    export function writei32(writer: Writer,value: number) : void
    export function writei40(writer: Writer,value: number) : void
    export function writei48(writer: Writer,value: number) : void
    export function writei54(writer: Writer,value: number) : void
    export function writeint(writer: Writer,value: number) : void
    
    // Unsigned integers
    export function writeu1(writer: Writer,value: number) : void
    export function writeu8(writer: Writer,value: number) : void
    export function writeu16(writer: Writer,value: number) : void
    export function writeu24(writer: Writer,value: number) : void
    export function writeu32(writer: Writer,value: number) : void
    export function writeu40(writer: Writer,value: number) : void
    export function writeu48(writer: Writer,value: number) : void
    export function writeu54(writer: Writer,value: number) : void
    export function writeuint(writer: Writer,value: number) : void
    
    // Floats
    export function writef8(writer: Writer,value: number) : void
    export function writef16(writer: Writer,value: number) : void
    export function writef24(writer: Writer,value: number) : void
    export function writef32(writer: Writer,value: number) : void
    export function writef64(writer: Writer,value: number) : void
    export function writefloat(writer: Writer,value: number) : void
    
    // Strings
    export function writestring(writer: Writer,value: string) : void
    export function writeprefixedstring(writer: Writer,value: string) : void
    
    // Booleans
    export function writebool1(writer: Writer,value: boolean) : void
    export function writebool8(writer: Writer,value: boolean[]) : void
    
    // Vector2
    export function writevector2float24(writer: Writer,value: Vector2) : void
    export function writevector2float32(writer: Writer,value: Vector2) : void
    export function writevector2int16(writer: Writer,value: Vector2int16) : void
    export function writevector2uint16(writer: Writer,value: Vector2) : void
    export function writevector2(writer: Writer,value: Vector2) : void
    
    // Vector3
    export function writevector3float24(writer: Writer,value: Vector3) : void
    export function writevector3float32(writer: Writer,value: Vector3) : void
    export function writevector3int16(writer: Writer,value: Vector3int16) : void
    export function writevector3uint16(writer: Writer,value: Vector3) : void
    export function writevector3(writer: Writer,value: Vector3) : void
    
    // CFrame
    export function writecframequaternion(writer: Writer,value: CFrame) : void
    export function writecframef24(writer: Writer,value: CFrame) : void
    export function writecframef32(writer: Writer,value: CFrame) : void
    export function writecframequantized(writer: Writer,value: CFrame) : void
    export function writecframef64(writer: Writer,value: CFrame) : void
    
    // UDim&2
    export function writeudim(writer: Writer,value: UDim) : void
    export function writeudim2(writer: Writer,value: UDim2) : void
    
    // Color3
    export function writecolor3(writer: Writer,value: Color3) : void
    
    // Rect
    export function writerectfloat24(writer: Writer,value: Rect) : void
    export function writerectfloat32(writer: Writer,value: Rect) : void
    export function writerect(writer: Writer,value: Rect) : void
    
    // Region3
    export function writeregion3(writer: Writer,value: Region3) : void
    export function writeregion3quaternion(writer: Writer,value: Region3) : void
    export function writeregion3cframef24(writer: Writer,value: Region3) : void
    export function writeregion3cframef32(writer: Writer,value: Region3) : void
    export function writeregion3int16(writer: Writer,value: Region3int16) : void
    export function writeregion3quantized(writer: Writer,value: Region3) : void
    
    // Enum
    export function writeenum(writer: Writer,value: EnumItem) : void
    
    // RotationCurveKey
    export function writerotationcurvekey(writer: Writer,value: RotationCurveKey) : void
    export function writerotationcurvekeyquaternion(writer: Writer,value: RotationCurveKey) : void
    export function writerotationcurvekeycframef24(writer: Writer,value: RotationCurveKey) : void
    export function writerotationcurvekeycframef32(writer: Writer,value: RotationCurveKey) : void
    export function writerotationcurvekeyquantized(writer: Writer,value: RotationCurveKey) : void
    
    // FloatCurveKey
    export function writefloatcurvekey(writer: Writer,value: FloatCurveKey) : void
    export function writefloatcurvekeyf24(writer: Writer,value: FloatCurveKey) : void
    export function writefloatcurvekeyf32(writer: Writer,value: FloatCurveKey) : void
    export function writefloatcurvekeyf16(writer: Writer,value: FloatCurveKey) : void
    
    // ColorSequence
    export function writecolorsequence(writer: Writer,value: ColorSequence) : void
    
    // NumberRange
    export function writenumberrange(writer: Writer,value: NumberRange) : void
    export function writenumberrangef16(writer: Writer,value: NumberRange) : void
    export function writenumberrangef24(writer: Writer,value: NumberRange) : void
    export function writenumberrangef64(writer: Writer,value: NumberRange) : void
    
    // NumberSequence
    export function writenumbersequence(writer: Writer,value: NumberSequence) : void
    export function writenumbersequencef16(writer: Writer,value: NumberSequence) : void
    export function writenumbersequencef24(writer: Writer,value: NumberSequence) : void
    export function writenumbersequencef64(writer: Writer,value: NumberSequence) : void
}

export = Writer