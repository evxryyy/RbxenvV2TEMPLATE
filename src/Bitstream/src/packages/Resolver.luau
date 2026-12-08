--!strict
--!native
--!optimize 2

const Enumeration = require("./Enumeration")
const Constants = require("./Constants")
const Utilities = require("./Utilities")
const TypeHelper = require("./TypeHelper")

type RotationCurveKey<T = ""> = TypeHelper.RotationCurveKey<T>
type FloatCurveKey<T = ""> = TypeHelper.FloatCurveKey<T>
type ColorSequence<T = ""> = TypeHelper.ColorSequence<T>
type NumberSequence<T = ""> = TypeHelper.NumberSequence<T>

type IterationCallback<A = unknown,T = TypeHelper.BitstreamTypeNames> = (typeName : T,value : A) -> ()

type ResolveCallback<T = TypeHelper.BitstreamTypeNames> = (
	type: T,count: number?,adress: string?
) -> ()

const ERROR_LIST = {
	DEEPLY_NESTED_ARRAY = [[
		A deeply nested array was detected during iteration. Deeply nested arrays (e.g., [ [ [ 10 ] ] ] ) are not supported; 
		only one level of nesting (e.g., [ [ 10 ] ] ) is supported.
	]],
	DEEPLY_NESTED_STRUCT = [[
		A deeply nested struct was detected during iteration. 
        Deeply nested structs (e.g., [ Outer = [ Inner = [ Value = 10 ] ] ]) are not supported; 
        only one level of nesting (e.g., [ Inner = [ Value = 10 ] ]) is supported.
	]],
	ITERATE_STRUCT_IN_ARRAY = [[
		Cannot iterate a struct inside an array.
	]]
}

const VALID_PREFIXES : {string} = {"RotationCurveKey","ColorSequence","FloatCurveKey","NumberSequence"}

--[[
	Returns the family prefix of a type name (e.g., "RotationCurveKeyQuaternion" -> "RotationCurveKey"),
	or an empty string if the type does not belong to a prefixed family.
]]
const function getPrefixPart(valueType : string) : string
	for i = 1, #VALID_PREFIXES do
		const prefix = VALID_PREFIXES[i]
		if(string.sub(valueType,1,#prefix) == prefix) then return prefix end
	end
	return ""
end

--[[
	Returns what follows the family prefix of a type name (e.g., "RotationCurveKeyQuaternion" -> "Quaternion"),
	or an empty string if there is no prefix or nothing after it.
]]
const function getTechnicalPart(valueType : string) : string
	for i = 1, #VALID_PREFIXES do
		const prefix = VALID_PREFIXES[i]
		const prefixLength = #prefix
		if(#valueType > prefixLength and string.sub(valueType,1,prefixLength) == prefix) then
			return string.sub(valueType,prefixLength + 1)
		end
	end
	return ""
end

--[[
	Returns true if the array descriptor contains an Array or a Struct descriptor.
	Every descriptor is checked (the previous version stopped at the first table).
]]
const function containNestedArray(array : TypeHelper.Array) : boolean
	const childTypes = array.Types
	for i = 1,#childTypes do
		const elementType = childTypes[i]
		if(type(elementType) == "table") then
			const kind = (elementType :: TypeHelper.BitstreamTableType).Type
			if(kind == "Array" or kind == "Struct") then return true end
		end
	end
	return false
end

--[[
	Splits a type name and its count pattern (e.g., "Enum:2" -> "Enum", 2).
	Returns the name untouched and nil when there is no valid count pattern.
]]
const function catchCountPattern(typeName : string) : (string,number?)
	if const colonIdx = string.find(typeName,":",1,true) then
		if const num = tonumber(string.sub(typeName,colonIdx + 1)) then
			return string.sub(typeName,1,colonIdx - 1),num
		end
	end
	return typeName,nil
end

--[[
	Iterates a nested array: each descriptor consumes one value, or `count` consecutive values
	when it carries a count pattern.
]]
@native const function iterateNestedArray(
	elementType : TypeHelper.Array,
	elements : {unknown},
	callback : IterationCallback
)
	const childTypes = elementType.Types
	local index = 1
	for typeIndex = 1,#childTypes do
		const childElementType = childTypes[typeIndex]
		local rawName : unknown = childElementType
		if(type(childElementType) == "table") then
			if(childElementType.Type == "Array") then
				iterateNestedArray(childElementType,elements[index] :: {unknown},callback)
				continue
			else
				rawName = (childElementType :: TypeHelper.BitstreamTableType).Type
			end
		end
		const elementTypeName,hasCountPattern = catchCountPattern(rawName :: string)
		const typeName = (elementTypeName :: unknown) :: TypeHelper.BitstreamTypeNames
		if(hasCountPattern) then
			for _ = 1,hasCountPattern do
				callback(typeName,elements[index])
				index += 1
			end
		else
			callback(typeName,elements[index])
			index += 1
		end
	end
end

const function catchElement(
	elementType : TypeHelper.IndexType | TypeHelper.Array,
	element : unknown,
	callback : IterationCallback
) : ()
	if(type(element) == "table") then
		const elementTypeIs = elementType :: TypeHelper.BitstreamTableType
		if(elementTypeIs.Type == "Array") then
			iterateNestedArray(elementTypeIs,element :: {unknown},callback)
		elseif(elementTypeIs.Type == "Struct") then
			error(ERROR_LIST.ITERATE_STRUCT_IN_ARRAY)
		else
			callback((elementTypeIs :: unknown) :: TypeHelper.BitstreamTypeNames,element)
		end
	else
		callback((elementType :: unknown) :: TypeHelper.BitstreamTypeNames,element)
	end
end

const Resolver = {}
Resolver.__index = Resolver

--[[
	A dictionary representing the types directly mapped by the Resolver module. 
	These mappings are defined when the type originates directly from Roblox.
	For example, `Region3` is mapped to `Region3CFrameF32`, while `CFrame` is mapped to `CFrameF32`.
	For types that support options, the default option is `F32`, or `CFrameF32` for `RotationCurveKey`.
]]
Resolver.MAPPED_RBX_TYPES = {
	CFrame = "CFrameF32",
	Color3 = "Color3",
	Region3 = "Region3CFrameF32",
	RotationCurveKey = {Type = "RotationCurveKey",Option = "CFrameF32"} :: RotationCurveKey,
	FloatCurveKey = {Type = "FloatCurveKey",Option = "F32"} :: FloatCurveKey,
	ColorSequence = {Type = "ColorSequence",Option = "F32"} :: ColorSequence,
	NumberSequence = {Type = "NumberSequence",Option = "F32"} :: NumberSequence,
}

--[[
	Iterates through the compiled array generated by `Enumeration.Array(...)`, including all types and compiled nested arrays.
	
	Each element is passed to the callback defined in `iterateArray`. 
	The first argument is the typename (`BitstreamTypeNames`), and the second is the array value (`unknown`).
	
	Please note that types containing arrays internally, such as `String` or `RotationCurveKey`, retain their original structure.
	If a count pattern is present, it is automatically removed to retrieve the direct type.
	
	The callback should primarily be used for writing operations. 
	In most cases, if the callback is not used for writing, `iterateArray` should not be used unnecessarily
]]
function Resolver.iterateArray(
	arrayDescriptor : TypeHelper.Array,
	array : {any},
	callback : IterationCallback
) : ()
	const childTypes = arrayDescriptor.Types
	local valueIndex = 1
	for index = 1,#childTypes do
		const arrayType = childTypes[index]
		if(type(arrayType) == "string") then
			const elementTypeName,hasCountPattern = catchCountPattern((arrayType :: unknown) :: string)
			const typeName = (elementTypeName :: unknown) :: TypeHelper.BitstreamTypeNames
			if(hasCountPattern) then
			-- A count pattern reads either `count` consecutive values, or `count` values held in one sub-array
				if(type(array[valueIndex]) == "table") then
					const subArray = array[valueIndex] :: {unknown}
					for i = 1,hasCountPattern do
						callback(typeName,subArray[i])
					end
					valueIndex += 1
				else
					for _ = 1,hasCountPattern do
						callback(typeName,array[valueIndex])
						valueIndex += 1
					end
				end
			else
				callback(typeName,array[valueIndex])
				valueIndex += 1
			end
		else
			catchElement(arrayType,array[valueIndex],callback)
			valueIndex += 1
		end
	end
end

function Resolver.iterateStruct(
	struct : TypeHelper.Struct,
	structValue : {[string] : any},
	callback : IterationCallback
) : ()
	for key,value in pairs(struct.Fields) do
		if(structValue[key] == nil) then continue end
		if(type(value) == "table") then
			const _TEMPValue = value :: TypeHelper.BitstreamTableType
			if(_TEMPValue.Type == "Array") then
				Resolver.iterateArray(_TEMPValue,structValue[key],callback)
			elseif(_TEMPValue.Type == "Struct") then
				Resolver.iterateStruct(_TEMPValue,structValue[key],callback)
			else
				catchElement((value :: unknown) :: TypeHelper.IndexType,structValue[key],callback)
			end
		else
			catchElement((value :: unknown) :: TypeHelper.IndexType,structValue[key],callback)
		end
	end
end

function Resolver.resolveArray(
	array : TypeHelper.Array,
	callback : ResolveCallback,
	adress : string?
) : ()

end

return Resolver
