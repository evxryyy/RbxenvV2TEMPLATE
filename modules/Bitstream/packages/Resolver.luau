--!strict
--!native

const Enumeration = require("./Enumeration")
const Constants = require("./Constants")
const Utilities = require("./Utilities")
const TypeHelper = require("./TypeHelper")

type RotationCurveKey<T = ""> = TypeHelper.RotationCurveKey<T>
type FloatCurveKey<T = ""> = TypeHelper.FloatCurveKey<T>
type ColorSequence<T = ""> = TypeHelper.ColorSequence<T>
type NumberSequence<T = ""> = TypeHelper.NumberSequence<T>

type IterationCallback<A = unknown,T = TypeHelper.BitstreamTypeNames> = (type : T,value : A) -> ()

const strmatch = string.match; const strsub = string.sub;
const strrep = string.rep; const strlen = string.len;

const tblinsert = table.insert; const tblclone = table.clone;
const tblclear = table.clear; const tblconcat = table.concat;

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

const VALID_PREFIX_PART_REGEX = {"RotationCurveKey","ColorSequence","FloatCurveKey","NumberSequence"}

const extractCountPatternRegex = ":(%d+)"
const removeCountPatternRegex = "([^:]+)"

const function getPrefixPartRegex(valueType : TypeHelper.BitstreamTypeNames) : string | ""
	local result = ""
	for i = 1, #VALID_PREFIX_PART_REGEX do
		result = strmatch(valueType,`^({VALID_PREFIX_PART_REGEX[i]})`)
		if(result) then return result end;
	end
	return result
end

const function getTechnicalPartRegex(valueType : TypeHelper.BitstreamTypeNames) : string | ""
	local result = ""
	for i = 1, #VALID_PREFIX_PART_REGEX do
		result = strmatch(valueType,`^{VALID_PREFIX_PART_REGEX[i]}(.+)`)
		if(result) then return result end;
	end
	return result
end

const function containNestedArray(array : TypeHelper.Array) : boolean
	for i = 1,#array.Types do
		const elementType = array.Types[i]
		if(type(elementType) == "table") then
			return ((elementType :: any).Type == "Array" or (elementType :: any).Type == "Struct" and true or false);
		end
	end
	return false
end

const function catchCountPattern(elementType : TypeHelper.IndexType) : (TypeHelper.IndexType | string,number?)
	const countStr = strmatch((elementType :: unknown) :: string,extractCountPatternRegex)
	if(countStr == nil) then return elementType,nil end;
	const typeHasCount = tonumber(countStr)
	const formatted = strmatch((elementType :: unknown) :: string,removeCountPatternRegex)
	return formatted,typeHasCount
end

const function iterateNestedArray()

end

const function catchElement(
	elementType : TypeHelper.IndexType | TypeHelper.Array,
	element : unknown,
	callback : IterationCallback
) : ()
	const typeOfElement = type(element)
	if(typeOfElement == "table") then
		--TODO: impliment BitstreamTableType from resolver.ts
		const elementTypeIs = elementType :: any
		if(elementTypeIs.Type == "Array") then
			if(containNestedArray(elementTypeIs.Types)) then error(ERROR_LIST.DEEPLY_NESTED_ARRAY) end;
		end
	else
		callback((elementType :: unknown) :: TypeHelper.BitstreamTypeNames,element)
	end
end

const Resolver = {}
Resolver.__index = Resolver

Resolver.MAPPED_RBX_TYPES = {
	CFrame = "CFrameF32",
	Color3 = "Color3",
	Region3 = "Region3CFrameF32",
	RotationCurveKey = {Type = "RotationCurveKey",Option = "CFrameF32"} :: RotationCurveKey,
	FloatCurveKey = {Type = "FloatCurveKey",Option = "F32"} :: FloatCurveKey,
	ColorSequence = {Type = "ColorSequence",Option = "F32"} :: ColorSequence,
	NumberSequence = {Type = "NumberSequence",Option = "F32"} :: NumberSequence,
}

function Resolver.iterateArray(
	arrayDescriptor : TypeHelper.Array,
	array : {unknown},
	callback : IterationCallback
) : ()
	local array_value_index = 1
	for index = 1, #arrayDescriptor.Types do
		const arrayType = arrayDescriptor.Types[index]
		if(type(arrayType) == "string") then
			const elementTypeName,hasCountPattern = catchCountPattern((arrayType :: unknown) :: TypeHelper.IndexType)
			if(hasCountPattern) then
				local subArrayIndex = 1
				const actualArrayIsNested = type(array[array_value_index]) == "table"
				for i = 1,hasCountPattern do
					if(actualArrayIsNested) then
						callback(
							elementTypeName :: TypeHelper.BitstreamTypeNames,
							(array[array_value_index] :: {unknown})[subArrayIndex]
						)
						subArrayIndex += 1;
					else
						callback(elementTypeName :: TypeHelper.BitstreamTypeNames,array[array_value_index])
						array_value_index += 1;
					end
				end
				if(actualArrayIsNested) then array_value_index += 1 end;
			else
				callback(elementTypeName :: TypeHelper.BitstreamTypeNames,array[array_value_index])
				array_value_index += 1;
			end
		else
			--TODO: impliment nested array control
		end
	end
end

return Resolver