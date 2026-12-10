import * as TypeHelper from "./TypeHelper"

declare namespace Resolver {
    type IterationCallback<A = unknown, T = TypeHelper.BitstreamTypeNames> = (typeName : T, value : A) => void
    
    interface HeapSlot {
        Pointer? : number
        Type? : TypeHelper.BitstreamTypeNames
        Count? : number
    }
    
    interface ArrayHeap {
        Records : HeapSlot[][]
    }

    const MAPPED_RBX_TYPES : {
        readonly CFrame : "CFrameF32"
        readonly Color3 : "Color3"
        readonly Region3 : "Region3CFrameF32"
        readonly RotationCurveKey : { Type : "RotationCurveKey", Option : "CFrameF32" }
        readonly FloatCurveKey : { Type : "FloatCurveKey", Option : "F32" }
        readonly ColorSequence : { Type : "ColorSequence", Option : "F32" }
        readonly NumberSequence : { Type : "NumberSequence", Option : "F32" }
    }
    
    function iterateArray<A extends defined>(
        arrayDescriptor : TypeHelper.Array,
        array : A[],
        callback : IterationCallback<A | A[]>
    ) : void
    
    function iterateStruct<A extends defined>(
        struct : TypeHelper.Struct,
        structValue : Record<string, unknown>,
        callback : IterationCallback<A | A[]>
    ) : void
    
    function compileArray(arrayDescriptor : TypeHelper.Array) : ArrayHeap
    function compileStruct(structDescriptor : TypeHelper.Struct) : ArrayHeap
    function heapToStructure(heap : ArrayHeap) : string
    function structureToHeap(structure : string) : ArrayHeap
}

export = Resolver