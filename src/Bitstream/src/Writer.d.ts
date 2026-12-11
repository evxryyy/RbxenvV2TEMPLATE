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
    export function writei8(this: Writer,value: number) : void
    export function writei16(this: Writer,value: number) : void
    export function writei24(this: Writer,value: number) : void
    export function writei32(this: Writer,value: number) : void
    export function writei40(this: Writer,value: number) : void
    export function writei48(this: Writer,value: number) : void
    export function writei54(this: Writer,value: number) : void
}

export = Writer