declare global {

    /// Added Mutable type
    type Mutable<T, K extends keyof T> =
    	// Take all properties from T EXCEPT the ones in K
        Omit<T, K> & {
            // Re-create the properties in K
		    // but remove the readonly modifier using -readonly
            -readonly [P in K]: T[P];
        };

    // Added .Interpolation for FloatCurveKey
    interface FloatCurveKey {
        Interpolation : Enum.KeyInterpolationMode,   
    }

    type EditableFloatCurveKey = Mutable<FloatCurveKey, "RightTangent" | "LeftTangent">;

    // Added .Interpolation for RotationCurveKey
    interface RotationCurveKey {
        Interpolation : Enum.KeyInterpolationMode,
        LeftTangent : number,
        RightTangent : number,
    }

    // Added the following types :
    /**
     * RotationCurveKey
     * FloatCurveKey
     */
    interface CheckableTypes {
        RotationCurveKey : RotationCurveKey,
        FloatCurveKey : FloatCurveKey,
    }
    
}

// Add missing services.
declare module "@rbxts/services" {
    export const EncodingService: EncodingService;
}

export {}