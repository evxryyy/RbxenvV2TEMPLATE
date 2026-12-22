import {
    ByteData
} from "./TypeHelper";
type TableKind = "Empty" | "Array" | "Struct" | "Mixed"

interface Utilities {
    
    getEquivalentBytesInfoFromNumber(this: void,n: number,clampBits? : boolean) : ByteData

    getTableKind(this: void,t: Record<string | number,unknown> | unknown[]) : TableKind
    isBool8(this: void,bools: boolean[]) : boolean
    isArray(this: void,values: unknown[]) : boolean
    isStruct(this: void,struct: Record<string,unknown>) : boolean

    ensureCapacity(this: void,b: buffer,offset: number,payload: number,performAutoAllocation? : boolean) : buffer
    ensureReadable(this: void,b: buffer,offset: number,payload: number) : boolean
}

declare const Utilities: Utilities;
export = Utilities;