import {
    BitstreamTypeNames,
    Quaternion
} from "./TypeHelper";

declare namespace Extensions {
    export function floatToBits(n: number) : number
    export function bitsToFloat(bits : number) : number
    export function axisAngleToQuaternion(axis : Vector3,angle : number) : Quaternion
    export function quaternionToCFrame(pos: Vector3,quaternion: Quaternion) : CFrame
    export function toFloat16(value: number) : LuaTuple<[number,number,number,number]>
    export function decodeF16(buff: buffer,offset: number) : number
    export function searchEnumTypeIdentifier<T extends BitstreamTypeNames>(typeIdentifier: number) : T
    export function bitstreamTypesToLiteralTypes(typeName: string) : string
    export function encodeF24(float: number) : number
    export function decodeF24(b24: number) : number
    export function encodeF8(float: number) : number
    export function decodeF8(b8: number) : number
    export function hex(address: number) : string
    export function hexDigit(b: number) : number
    export function hex4(s: string,i: number) : number
    export function selectFloatBits(
        value: number,
        relativeTolerance?: number,
        absoluteTolerance?: number
    ) : 8 | 16 | 24 | 32 | 64
    export function kindOf<T extends BitstreamTypeNames>(value: unknown) : T
    export function dump(b: buffer) : string
    export function deepEqual(a: unknown, b: unknown) : boolean
}

export = Extensions