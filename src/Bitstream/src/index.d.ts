import * as TypeHelper from "./packages/TypeHelper"
import Resolver from "./packages/Resolver";
import Writer from "./Writer";

type ArrayHeap = Resolver.ArrayHeap
type Descriptor = TypeHelper.Array | TypeHelper.Struct
type Structure = {Data: Writer.Writer,Structure: string}

declare namespace Bitstream {
    export function encode(descriptor: Descriptor,root: Record<string | number,unknown> | unknown[]) : LuaTuple<[string,Writer.Writer]>
    export function decode(structure: string,data: buffer): Record<string | number,unknown> | unknown[]
    export function encodeAny<T extends Writer.Writer | Structure | undefined>(value: unknown,writer?: Writer.Writer): T
    
    export function shrink(writer: Writer.Writer) : void
    export function getRemainingSpace(writer: Writer.Writer) : number
    export function getBufferSize(writer: Writer.Writer) : number
    export function clearbuffer(writer: Writer.Writer) : void
    export function copyfrom(writer: Writer.Writer) : buffer
    export function clean(writer: Writer.Writer) : void
}

export = Bitstream;
