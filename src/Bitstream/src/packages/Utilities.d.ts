import {
    ByteData
} from "./TypeHelper";
type TableKind = "Empty" | "Array" | "Struct" | "Mixed"

interface Utilities {
    
    getEquivalentBytesInfoFromNumber(n: number,clampBits? : boolean) : ByteData

    getTableKind(t: Record<string | number,unknown> | unknown[]) : TableKind
    isBool8(bools: boolean[]) : boolean
    isArray(values: unknown[]) : boolean
    isStruct(struct: Record<string,unknown>) : boolean

    ensureCapacity(b: buffer,offset: number,payload: number,performAutoAllocation? : boolean) : buffer
    ensureReadable(b: buffer,offset: number,payload: number) : boolean
}

declare const Utilities: Utilities;
export = Utilities;