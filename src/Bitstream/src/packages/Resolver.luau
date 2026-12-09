--!strict
--!native
--!optimize 2

const Enumeration = require("./Enumeration")
const Constants = require("./Constants")
const Utilities = require("./Utilities")
const TypeHelper = require("./TypeHelper")
const Extensions = require("./Extensions")
const Addresses = require("./Addresses")

type RotationCurveKey<T = ""> = TypeHelper.RotationCurveKey<T>
type FloatCurveKey<T = ""> = TypeHelper.FloatCurveKey<T>
type ColorSequence<T = ""> = TypeHelper.ColorSequence<T>
type NumberSequence<T = ""> = TypeHelper.NumberSequence<T>

type IterationCallback<A = unknown,T = TypeHelper.BitstreamTypeNames> = (typeName : T,value : A) -> ()

type ResolveCallback<T = TypeHelper.BitstreamTypeNames> = (
	type: T,count: number?,adress: string?
) -> ()

export type HeapSlot = {
	Pointer : number?,
	Type : TypeHelper.BitstreamTypeNames?,
	Count : number?,
}

export type ArrayHeap = {
	Records: {{HeapSlot}}
}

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

const ROOT_ADDRESS,BASE_ADDRESS = Addresses.ROOT_ADDRESS,Addresses.BASE_ADDRESS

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
	Compile an array into an ArrayHeap using fake memory addresses for nested array localization.
	Slots can contain either types or nested arrays.

	Nested arrays contain a single key (Pointer) that references the index of their corresponding base array.
	Otherwise, slots store the type name and its count pattern, if present.

	Nested arrays can exist at any depth. The pointer is used to locate the actual data in the base array.
]]
@native const function compileArray(rootDescriptor : TypeHelper.Array) : ArrayHeap
	const records : {{HeapSlot}} = {}
	const queue : {TypeHelper.Array} = {rootDescriptor}
	local head = 1

	while head <= #queue do
		const childTypes = queue[head].Types
		head += 1

		const slots : {HeapSlot} = {}
		for i = 1,#childTypes do
			const childType = childTypes[i]
			if(type(childType) == "table") then
				const tableType = childType :: TypeHelper.BitstreamTableType
				if(tableType.Type == "Array") then
					table.insert(queue,childType)
					table.insert(slots,{Pointer = #queue - 1})
				elseif(tableType.Type == "Struct") then
					error(ERROR_LIST.ITERATE_STRUCT_IN_ARRAY)
				else
					const typeName,count = catchCountPattern(tableType.Type)
					local descriptor : any = childType
					if(count) then
						descriptor = table.clone(childType :: any)
						descriptor.Type = typeName
					end
					table.insert(slots,{Type = descriptor :: TypeHelper.BitstreamTypeNames,Count = count})
				end
			else
				const typeName,count = catchCountPattern((childType :: unknown) :: string)
				table.insert(slots,{Type = typeName :: TypeHelper.BitstreamTypeNames,Count = count})
			end
		end

		table.insert(records,slots)
	end

	return {Records = records}
end

--[[
	Compiled heaps are cached per descriptor (the descriptors built by `Enumeration.SchemaBuilder.Array` are reused).
	The cache assumes that a descriptor is not mutated after its first use.
]]
const heapCache = setmetatable({} :: {[TypeHelper.Array]: ArrayHeap},{__mode = "k"})

--[[
	Get the cached ArrayHeap from the descriptor otherwise it compile one and cache it.
]]
@native const function getHeap(arrayDescriptor : TypeHelper.Array) : ArrayHeap
	local heap = heapCache[arrayDescriptor]
	if(heap == nil) then
		heap = compileArray(arrayDescriptor)
		heapCache[arrayDescriptor] = heap
	end
	return heap
end

const function slotToToken(slot : HeapSlot) : string
	local token: string;
	const slotType = slot.Type
	if type(slotType) == "table" then
		const descriptor = slotType :: TypeHelper.BitstreamTableType
		token = descriptor.Type
		if descriptor.Option ~= nil and descriptor.Option ~= "Normal" then token ..= slotType.Option end;
		if descriptor.Length == nil then token ..= `({descriptor.Length})` :: any end;
	else
		token = slotType :: string
	end
	const count = slot.Count
	if count then token ..= `{count}` end
	return token
end

@native const function tokenToSlot(token : string) : HeapSlot
	const name,count = catchCountPattern(token)

	const base,length = string.match(name,"^([^%(]+)%((%d+)%)$")
	if base and length then
		return {Type = {Type = base,Length = tonumber(length)} :: any,Count = count}
	end

	if const prefix = getPrefixPart(name) ~= "" then
		const option = getTechnicalPart(name)
		return {Type = {Type = prefix,Option = (option == "") and "Normal" or option} :: any,Count = count}
	end
	
	return {Type = (name :: unknown) :: TypeHelper.BitstreamTypeNames,Count = count}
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
	Returns the flattened records of a compiled array descriptor (cached, compiled once per descriptor).
	Use it to build the structure string ("0A00=@1A01,@1A02|1A01=|1A02=U8,@1A03|1A03=U8") 
	or to know in which order the values are written.
]]
function Resolver.compileArray(arrayDescriptor: TypeHelper.Array) : ArrayHeap
	return getHeap(arrayDescriptor)
end

@native function Resolver.heapToStructure(heap : ArrayHeap) : string
	const records = heap.Records
	const parts : {string} = table.create(#records,"")
	for i = 1,#records do
		const slots = records[i]
		const tokens : {string} = table.create(#slots,"")
		for j = 1,#slots do
			const slot = slots[j]
			const pointer = slot.Pointer
			if pointer then tokens[j] = "@" .. Addresses.toAddress(pointer)
			else tokens[j] = slotToToken(slot) end;
		end
		parts[i] = Addresses.toAddress(i - 1) .. "=" .. table.concat(tokens,",")
	end
	return table.concat(parts,"|")
end

@native function Resolver.structureToHeap(structure : string) : ArrayHeap
	const records : {{HeapSlot}} = {}
	for record in string.gmatch(structure,"[^|]+") do
		const address,body = string.match(record,"^(%x+)=(.*)$")
		assert(address and body, "Invalid record "..record)
		const recordIndex = #records
		assert(
			Addresses.toIndex(address) == recordIndex,
			`Address "{address}" is not the expected "{Addresses.toAddress(recordIndex)}": records must be numbered in order`
		)
		const slots : {HeapSlot} = {}
		for token in string.gmatch(body,"[^,]+") do
			if string.byte(token,1) == 64 then
				const target = Addresses.toIndex(string.sub(token,2))
				assert(target > recordIndex,`Pointer "{token}" must target a later record`)
				table.insert(slots,{Pointer = target})
			else
				table.insert(slots,tokenToSlot(token))
			end
		end
		table.insert(records,slots)
	end
	return {Records = records}
end

--[[
	Iterates through the compiled array generated by `Enumeration.Array(...)`, including all types and compiled nested arrays,
	at any depth.
	
	Each element is passed to the callback defined in `iterateArray`. 
	The first argument is the typename (`BitstreamTypeNames`), and the second is the array value (`unknown`).
	
	Please note that types containing arrays internally, such as `String` or `RotationCurveKey`, retain their original structure.
	If a count pattern is present, it is automatically removed to retrieve the direct type.
	
	Values are visited record by record, in the order of the fake addresses (0A00, 1A01, 1A02, ...):
	the whole root array first, then each nested array (breadth-first, not depth-first).
	This is the order of the values in the buffer, and the order in which they must be read back.
	
	The callback should primarily be used for writing operations. 
	In most cases, if the callback is not used for writing, `iterateArray` should not be used unnecessarily
]]
function Resolver.iterateArray(
	arrayDescriptor: TypeHelper.Array,
	array: {any},
	callback: IterationCallback
) : ()
	const records = getHeap(arrayDescriptor).Records
	const valuesOf : {{any}} = {array}
	for i = 1,#records do
		const slots,values = records[i],valuesOf[i]
		local valueIndex = 1
		for j = 1,#slots do
			const slot = slots[j]
			const pointer = slot.Pointer
			if(pointer) then
				const child = values[valueIndex]
				assert(type(child) == "table","An Array Descriptor expects a nested array as value")
				valuesOf[pointer + 1] = child :: {any}
				valueIndex += 1
			else
				const typeName = slot.Type :: TypeHelper.BitstreamTypeNames
				const count = slot.Count
				if(count) then
					const first : any = values[valueIndex]
					if(type(first) == "table" and typeName ~= "Bool8") then
						for k = 1,count do
							callback(typeName,first[i])
						end
						valueIndex += 1
					else
						for _ = 1,count do
							callback(typeName,values[valueIndex])
							valueIndex += 1
						end
					end
				else
					callback(typeName,values[valueIndex])
					valueIndex += 1
				end
			end
		end
	end
end

--[[
	Iterates through the compiled array generated by `Enumeration.Struct(...)`, including all types and compiled nested arrays,
	at any depth.
	
	Each element is passed to the callback defined in `iterateStruct`. 
	The first argument is the typename (`BitstreamTypeNames`), and the second is the value (`unknown`).
	
	The callback should primarily be used for writing operations. 
	In most cases, if the callback is not used for writing, `iterateStruct` should not be used unnecessarily
]]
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
				callback((value :: unknown) :: TypeHelper.BitstreamTypeNames,structValue[key])
			end
		else
			callback((value :: unknown) :: TypeHelper.BitstreamTypeNames,structValue[key])
		end
	end
end

return Resolver