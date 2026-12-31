--!strict
const TypeHelper = require("./TypeHelper")

type ValidSignedIntegerBits = TypeHelper.ValidSignedIntegerBits
type ValidUnsignedIntegerBits = TypeHelper.ValidUnsignedIntegerBits
type ValidFloatBits = TypeHelper.ValidFloatBits
type BitstreamTypeNames = TypeHelper.BitstreamTypeNames
type IndexType = TypeHelper.IndexType

-- Objects Types --
type Int<T> = TypeHelper.Int<T>
type Uint<T> = TypeHelper.Uint<T>
type Float<T> = TypeHelper.Float<T>
type String<T> = TypeHelper.String<T>
type RotationCurveKey<T> = TypeHelper.RotationCurveKey<T>
type FloatCurveKey<T> = TypeHelper.FloatCurveKey<T>
type NumberSequence<T> = TypeHelper.NumberSequence<T>

-- Custom Objects Types --
type UncompiledArray = TypeHelper.UncompiledArray
type Array = TypeHelper.Array
type RbxDesc<T> = TypeHelper.RbxDesc<T>

-- Objects Options -- 
type RotationCurveKeyOption = TypeHelper.RotationCurveKeyOption
type FloatCurveKeyOption = TypeHelper.FloatCurveKeyOption
type NumberSequenceOption = TypeHelper.NumberSequenceOption

const VALID_INT: { [string]: boolean } = {
	["8"] = true, ["16"] = true, ["24"] = true, ["32"] = true,
	["40"] = true, ["48"] = true, ["54"] = true,
}
const VALID_UINT: { [string]: boolean } = {
	["1"] = true, ["8"] = true, ["16"] = true, ["24"] = true,
	["32"] = true, ["40"] = true, ["48"] = true, ["54"] = true,
}
const VALID_FLOAT: { [string]: boolean } = {
	["8"] = true, ["16"] = true, ["24"] = true, ["32"] = true, ["64"] = true,
}

const Enumeration = {}
Enumeration.__index = Enumeration

-- Subclassing for creating schema
Enumeration.SchemaBuilder = {}

-- Meaning : EmptyCountPattern for types
Enumeration.ECP = ""

-- Schema creation configuration
Enumeration.SchemaBuilder.Configuration = {
	-- Enables runtime type verification (default: `true`).
	-- Disable this if your input data is strictly guaranteed and predictable to eliminate overhead and maximize performance.
	EnableTypeVerification = true,
}

-- Registry of supported primitive and complex data type tags.
Enumeration.BitstreamEnumeration = {
	["I8"] = 0x0,
	["I16"] = 0x1,
	["I24"] = 0x2,
	["I32"] = 0x3,
	["I40"] = 0x4,
	["I48"] = 0x5,
	["I54"] = 0x6,
	["U1"] = 0x7,
	["U8"] = 0x8,
	["U16"] = 0x9,
	["U24"] = 0xa,
	["U32"] = 0xb,
	["U40"] = 0xc,
	["U48"] = 0xd,
	["U54"] = 0xe,
	["F8"] = 0xf,
	["F16"] = 0x10,
	["F24"] = 0x11,
	["F32"] = 0x12,
	["F64"] = 0x13,
	["String"] = 0x14,
	["PrefixedString"] = 0x15,
	["Bool1"] = 0x16,
	["Bool8"] = 0x17,
	["Vector2float24"] = 0x18,
	["Vector2float32"] = 0x19,
	["Vector2int16"] = 0x1a,
	["Vector2uint16"] = 0x1b,
	["Vector2"] = 0x1c,
	["Vector3float24"] = 0x1d,
	["Vector3float32"] = 0x1e,
	["Vector3int16"] = 0x1f,
	["Vector3uint16"] = 0x20,
	["Vector3"] = 0x21,
	["CFrameQuaternion"] = 0x22,
	["CFrameF24"] = 0x23,
	["CFrameF32"] = 0x24,
	["CFrameF64"] = 0x25,
	["CFrameQuantized"] = 0x26,
	["Color3"] = 0x27,
	["UDim"] = 0x28,
	["UDim2"] = 0x29,
	["RectFloat24"] = 0x2a,
	["RectFloat32"] = 0x2b,
	["Rect"] = 0x2c,
	["Enum"] = 0x2d,
	["Region3"] = 0x2e,
	["Region3Quaternion"] = 0x2f,
	["Region3CFrameF24"] = 0x30,
	["Region3CFrameF32"] = 0x31,
	["Region3Quantized"] = 0x32,
	["RotationCurveKey"] = 0x33,
	["RotationCurveKeyQuaternion"] = 0x34,
	["RotationCurveKeyCFrameF24"] = 0x35,
	["RotationCurveKeyCFrameF32"] = 0x36,
	["RotationCurveKeyQuantized"] = 0x37,
	["FloatCurveKey"] = 0x38,
	["FloatCurveKeyF16"] = 0x39,
	["FloatCurveKeyF24"] = 0x3a,
	["FloatCurveKeyF32"] = 0x3b,
	["ColorSequence"] = 0x3c,
	["NumberRange"] = 0x3d,
	["NumberRangeF16"] = 0x3e,
	["NumberRangeF24"] = 0x3f,
	["NumberRangeF64"] = 0x40,
	["NumberSequence"] = 0x41,
	["NumberSequenceF16"] = 0x42,
	["NumberSequenceF24"] = 0x43,
	["NumberSequenceF64"] = 0x44,
	["Instance"] = 0x45,
	["Array"] = 0x46,
	["Struct"] = 0x47,
	["Region3int16"] = 0x48
} :: {[BitstreamTypeNames]: number}

--[[
	Constructs dynamic numeric type representations (e.g., `Int`, `Float`, `Uint`).
    Performs runtime syntax and bit-width validation when `EnableTypeVerification` is enabled.
    
    Fast-path: Directly returns concatenated type specifier if verification is disabled.
]]
@native const function makeNumeric<T>(prefix: string, valid: { [string]: boolean }, spec: string): T
	if(not Enumeration.SchemaBuilder.Configuration.EnableTypeVerification) then return (prefix .. spec) :: T end
	local bits, count = string.match(spec, "^(%d+):(%d+)$")
	if(bits == nil) then
		bits = string.match(spec, "^(%d+)$")
	end
	if(bits == nil or not valid[bits]) then
		error(`Invalid bits in "{spec}" for {prefix}`)
	end
	if(count ~= nil) then
		local n = tonumber(count)
		if n == nil or n <= 1 or string.sub(count, 1, 1) == "0" then
			error(`Invalid count in "{spec}"`)
		end
	end
	return (prefix .. spec) :: T
end

--[[
    Validates and resolves a Roblox primitive or custom type specification (e.g., "Vector3" or "Vector3:16").
    Performs runtime validation against registered type tags when `EnableTypeVerification` is enabled.

    Fast-path: Directly returns the specification string if verification is disabled.
]]
@native const function makeRbx<T>(spec: string): T
	if(not Enumeration.SchemaBuilder.Configuration.EnableTypeVerification) then return spec :: T end
	local name = spec
	local count = ""
	const colon = string.find(spec, ":", 1, true)
	if(colon ~= nil) then
		name = string.sub(spec, 1, colon - 1)
		count = string.sub(spec, colon)
	end
	if(not Enumeration.BitstreamEnumeration[name :: BitstreamTypeNames]) then
		error(`Unknown type name "{name}" in "{spec}"`)
	end
	if(count ~= "") then
		const digits = string.match(count, "^:(%d+)$")
		if digits == nil then
			error(`Invalid count in "{spec}" (expected "Name:N")`)
		end
		const n = tonumber(digits)
		if(n == nil or n <= 1 or string.sub(digits, 1, 1) == "0") then
			error(`Invalid count in "{spec}" (N > 1, no leading zero)`)
		end
	end
	return spec :: T
end

function Enumeration.SchemaBuilder.Int<T>(spec : T | ValidSignedIntegerBits) : Int<T> return makeNumeric<<Int<T>>>("I", VALID_INT, spec) end;
function Enumeration.SchemaBuilder.Uint<T>(spec : T | ValidUnsignedIntegerBits) : Uint<T> return makeNumeric<<Uint<T>>>("U", VALID_UINT, spec) end;
function Enumeration.SchemaBuilder.Float<T>(spec : T | ValidFloatBits) : Float<T> return makeNumeric<<Float<T>>>("F", VALID_FLOAT, spec) end;
function Enumeration.SchemaBuilder.RbxType<S>(spec: S | BitstreamTypeNames): RbxDesc<S> return makeRbx<<RbxDesc<S>>>((spec)) end;

const DESCRIPTOR_OPTIONS : {[string]: {[string]: boolean}} = {
	RotationCurveKey = {Normal = true, Quaternion = true, Quantized = true, CFrameF32 = true, CFrameF24 = true},
	FloatCurveKey = {Normal = true, F16 = true, F24 = true, F32 = true},
	NumberSequence = {Normal = true, F16 = true, F24 = true, F64 = true},
}

const function validateDescriptor(descriptor: any)
	const typeName = descriptor.Type
	assert(type(typeName) == "string", "Descriptor.Type must be a string")
	const base = string.match(typeName, "^([^:]+)") :: string
	if base == "String" then
		const length = descriptor.Length
		assert(
			type(length) == "number" and length >= 0 and length < math.huge and length % 1 == 0,
			`Invalid descriptor for "{typeName}": Length must be a finite non-negative integer. Use PrefixedString for variable-length text.`
		)
	end
	const options = DESCRIPTOR_OPTIONS[base]
	if options then
		const option = descriptor.Option
		assert(option == nil or (type(option) == "string" and options[option] == true), `Invalid option for "{typeName}"`)
	end
end

function Enumeration.SchemaBuilder.String<T>(spec : T | "", len : number) : String<T>
	const descriptor = { Type = makeRbx<<T>>(`String{spec}`), Length = len }
	validateDescriptor(descriptor)
	return descriptor
end

function Enumeration.SchemaBuilder.RotationCurveKey<T>(spec : T | "",option : RotationCurveKeyOption?) : RotationCurveKey<T>
	const descriptor = { Type = makeRbx<<T>>(`RotationCurveKey{spec}`), Option = if option == nil then "Normal" else option}
	validateDescriptor(descriptor)
	return descriptor
end

function Enumeration.SchemaBuilder.FloatCurveKey<T>(spec : T | "",option : FloatCurveKeyOption?) : FloatCurveKey<T>
	const descriptor = { Type = makeRbx<<T>>(`FloatCurveKey{spec}`), Option = if option == nil then "Normal" else option}
	validateDescriptor(descriptor)
	return descriptor
end

function Enumeration.SchemaBuilder.NumberSequence<T>(spec : T | "",option : NumberSequenceOption?) : NumberSequence<T>
	const descriptor = { Type = makeRbx<<T>>(`NumberSequence{spec}`), Option = if option == nil then "Normal" else option}
	validateDescriptor(descriptor)
	return descriptor
end

const restricted_raw_types : {[string]: boolean} = {
	String = true, RotationCurveKey = true, FloatCurveKey = true, NumberSequence = true,
}

const function validateRawType(typeName: string)
	const base = string.match(typeName, "^([^:]+)") :: string
	if restricted_raw_types[base] then
		error(`Invalid descriptor for "{typeName}": expected a table with the required fields. Check the type's schema definition.`)
	end
end

@native function Enumeration.SchemaBuilder.Array<T>(array : UncompiledArray) : Array
	const compiledArray = {
		Type = "Array",
		Types = table.create(#array)
	}
	for i = 1,#array do
		const typeName = array[i]
		const valueType = type(typeName)
		if(valueType == "string") then
			validateRawType(typeName :: string)
			compiledArray.Types[i] = typeName
		elseif(valueType == "function") then
			const resolved = ((typeName :: unknown) :: () -> string)()
			validateRawType(resolved)
			compiledArray.Types[i] = resolved
		elseif(valueType == "table") then
			const desc = typeName :: UncompiledArray
			if((desc :: any).Type) then
				validateDescriptor(desc)
			compiledArray.Types[i] = desc
			else
			compiledArray.Types[i] = Enumeration.SchemaBuilder.Array(desc)
			end
		end
	end
	return compiledArray :: T
end

@native function Enumeration.SchemaBuilder.Struct<T>(struct : TypeHelper.UncompiledStruct) : TypeHelper.Struct
	const compiledStruct = {
		Type = "Struct",
		Fields = {}
	}
	for field,fieldType in pairs(struct) do
		const fieldTypeName = type(fieldType)
		if(fieldTypeName == "function") then
			const resolved = ((fieldType :: unknown) :: () -> string)()
			validateRawType(resolved)
			compiledStruct.Fields[field] = resolved
		elseif(fieldTypeName == "table") then
			const desc = fieldType :: TypeHelper.UncompiledStruct
			if((desc :: any).Type) then
				validateDescriptor(desc)
				compiledStruct.Fields[field] = desc :: any
			else
				compiledStruct.Fields[field] = Enumeration.SchemaBuilder.Struct(desc)
			end
		elseif fieldTypeName == "string" then
			validateRawType(fieldType :: string)
			compiledStruct.Fields[field] = fieldType :: any
		end
	end
	return compiledStruct
end

-- Alias for struct
Enumeration.SchemaBuilder.Dictionary = Enumeration.SchemaBuilder.Struct

-- Given the specified number n, searches the list for the exact corresponding type (e.g., 0 → I8).
function Enumeration.fromValue(n : number) : keyof<typeof(Enumeration.BitstreamEnumeration)>
	for k,v in pairs(Enumeration.BitstreamEnumeration) do
		if(v == n) then
			return k :: keyof<typeof(Enumeration.BitstreamEnumeration)>
		end
	end
	error("Could not find a valid Bitstream type.")
end

function Enumeration.ChangeRuntimeVerificationState(newState : boolean)
	Enumeration.SchemaBuilder.Configuration.EnableTypeVerification = newState
end

return table.freeze(Enumeration)