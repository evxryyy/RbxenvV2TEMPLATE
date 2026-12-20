import argparse

def parse_arguments() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Generate .luau or .d.ts Enumeration.BitstreamEnumeration table"
    )
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument(
        "--luau",
        action="store_true",
        help="Print Enumeration.BitstreamEnumeration table as Luau format",
    )
    mode.add_argument(
        "--ts",
        action="store_true",
        help="Print Enumeration.BitstreamEnumeration table as TypeScript format",
    )
    return parser.parse_args()


TYPE_NAMES : list[str] = """
I8 I16 I24 I32 I40 I48 I54
U1 U8 U16 U24 U32 U40 U48 U54
F8 F16 F24 F32 F64
String PrefixedString Bool1 Bool8
Vector2float24 Vector2float32 Vector2int16 Vector2uint16 Vector2
Vector3float24 Vector3float32 Vector3int16 Vector3uint16 Vector3
CFrameQuaternion CFrameF24 CFrameF32 CFrameF64 CFrameQuantized
Color3 UDim UDim2
RectFloat24 RectFloat32 Rect
Enum Region3 Region3Quaternion Region3CFrameF24 Region3CFrameF32
Region3Quantized RotationCurveKey RotationCurveKeyQuaternion
RotationCurveKeyCFrameF24 RotationCurveKeyCFrameF32 RotationCurveKeyQuantized
FloatCurveKey FloatCurveKeyF16 FloatCurveKeyF24 FloatCurveKeyF32
ColorSequence
NumberRange NumberRangeF16 NumberRangeF24 NumberRangeF64
NumberSequence NumberSequenceF16 NumberSequenceF24 NumberSequenceF64
Instance Array Struct Region3int16
""".split()

def showLuauFormat() -> None:
    TYPES : dict[str,int] = {}
    index = 0
    for name in TYPE_NAMES:
        TYPES[f'[\"{name}\"]'] = hex(index)
        index += 1
    
    TYPES_STR : str = str(TYPES).replace("{",'\n\t').replace(":"," =").replace('\'',"").replace(',',',\n\t').replace('}','\n}')

    PREFIX = "Enumeration.BitstreamEnumeration = {"
    SUFFIX = " :: {[BitstreamTypeNames]: number}"
    print(f"{PREFIX}{TYPES_STR}{SUFFIX}")

def showTypeScriptFormat() -> None:
    TYPES : dict[str,int] = {}
    index = 0
    for name in TYPE_NAMES:
        TYPES[name] = hex(index)
        index += 1
    
    TYPES_STR : str = str(TYPES).replace("{",'\n\t').replace('\'',"").replace(",",',\n\t').replace("}","\n}")
    PREFIX = "interface BitstreamEnumeration {"
    print(f"{PREFIX}{TYPES_STR}")
        

def main() -> None:
    args = parse_arguments()
    if args.luau:
        showLuauFormat()
    elif args.ts:
        showTypeScriptFormat()
    else:
        showLuauFormat()
        print("\n---------------------\n")
        showTypeScriptFormat()
        

if __name__ == "__main__":
    main()