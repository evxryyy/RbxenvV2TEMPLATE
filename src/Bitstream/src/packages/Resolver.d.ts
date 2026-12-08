import {
    Array, Struct,
    BitstreamTypeNames,
    
    RotationCurveKey, FloatCurveKey,
    ColorSequence, NumberSequence
} from "./TypeHelper";

type IterationCallback<A = unknown, T = BitstreamTypeNames> = (this: void, typeName: T, value: A) => void;

type ResolveCallback<T extends BitstreamTypeNames> =
    (type : T,count : number,hasNestedFlag? : boolean) => void

declare namespace Resolver {
    export const MAPPED_RBX_TYPES: {
        readonly CFrame: "CFrameF32";
        readonly Color3: "Color3";
        readonly Region3: "Region3CFrameF32";
        readonly RotationCurveKey: RotationCurveKey;
        readonly FloatCurveKey: FloatCurveKey;
        readonly ColorSequence: ColorSequence;
        readonly NumberSequence: NumberSequence;
    };

    export function iterateArray(
        this: void,
        arrayDescriptor: Array,
        array: unknown[],
        callback: IterationCallback,
    ): void;
    
    export function iterateStruct(
        this: void,
        structDescriptor: Struct,
        struct: Record<string,unknown>,
        callback: IterationCallback
    ): void;
    
    export function resolveArray<T extends BitstreamTypeNames>(
        this: void,
        arrayDescriptor: Array,
        callback : ResolveCallback<T>
    ): void;
}

export = Resolver;
