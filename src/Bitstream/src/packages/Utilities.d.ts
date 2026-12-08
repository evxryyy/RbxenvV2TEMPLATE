import {
    ByteData
} from "./TypeHelper";

interface Utilities {
    getEquivalentBytesInfoFromNumber(n: number,clampBits? : boolean) : ByteData
    
    isBool8(bools: boolean[]) : boolean
    isArray(values: unknown[]) : boolean
    isStruct(struct: Record<string,unknown>) : boolean

    ensureCapacity(b: buffer,offset: number,payload: number,performAutoAllocation? : boolean) : buffer
    ensureReadable(b: buffer,offset: number,payload: number) : boolean
}

declare const Utilities: Utilities;
export = Utilities;