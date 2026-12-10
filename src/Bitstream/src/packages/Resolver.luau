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
	Key : string?,
	Type : TypeHelper.BitstreamTypeNames?,
	Count : number?,
}

export type ArrayHeap = {
	Records: {{HeapSlot}},
	IsStruct: {boolean},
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
	Adds the slot of one element of an array (key = nil) or one field of a struct (key = its name) to a record.
	A nested array or struct becomes a pointer slot and is queued: it gets the next counter, which is its position in the queue
	(minus the root).
	A descriptor with options and a count pattern ({Type = "String:3", ...}) is cloned without the count,
	so the callback always receives a clean type.
]]
@native const function addSlot(
	queue : {TypeHelper.Array | TypeHelper.Struct},
	slots : {HeapSlot},
	child : unknown,
	key : string?
)
	if(type(child) == "table") then
		const tableType = child :: TypeHelper.BitstreamTableType
		if(tableType.Type == "Array" or tableType.Type == "Struct") then
			table.insert(queue,child :: TypeHelper.Array | TypeHelper.Struct)
			table.insert(slots,{Pointer = #queue - 1,Key = key})
		else
			const typeName,count = catchCountPattern(tableType.Type)
			local descriptor : any = child
			if(count) then
				descriptor = table.clone(child :: any)
				descriptor.Type = typeName
			end
			table.insert(slots,{Type = descriptor :: TypeHelper.BitstreamTypeNames,Count = count,Key = key})
		end
	else
		const typeName,count = catchCountPattern(child :: string)
		table.insert(slots,{Type = (typeName :: unknown) :: TypeHelper.BitstreamTypeNames,Count = count,Key = key})
	end
end

--[[
	Flattens an array or struct descriptor into records, breadth-first, with a queue (no recursion, no depth limit).
	The count patterns are parsed here, once, instead of on every iteration.
	The fields of a struct are sorted by name, so the order of the values does not depend on `pairs`.
	A key can only hold letters, digits and "_" (255 characters max).
]]
@native const function compileHeap(rootDescriptor : TypeHelper.Array | TypeHelper.Struct) : ArrayHeap
	const records : {{HeapSlot}} = {}
	const structs : {boolean} = {}
	const queue : {TypeHelper.Array | TypeHelper.Struct} = {rootDescriptor}
	local head = 1

	while head <= #queue do
		const descriptor = queue[head]
		head += 1

		const slots : {HeapSlot} = {}
		if descriptor.Type == "Struct" then
			const fields = (descriptor :: TypeHelper.Struct).Fields
			const keys : {string} = {}
			for key in pairs(fields) do
				assert(
					#key <= 255 and string.match(key,"^[%w_]+$") ~= nil,
					`Invalid struct key "{key}": only letters, digits and "_" are allowed (255 characters max)`
				)
				table.insert(keys,key)
			end
			table.sort(keys)
			for i = 1,#keys do
				const key = keys[i]
				addSlot(queue,slots,fields[key] :: unknown,key)
			end
			table.insert(structs,true)
		else
			const childType = (descriptor :: TypeHelper.Array).Types
			for i =1,#childType do
				addSlot(queue,slots,childType[i] :: unknown,nil)
			end
			table.insert(structs,false)
		end
		table.insert(records,slots)
	end

	return {Records = records,IsStruct = structs}
end

--[[
	Compiled heaps are cached per descriptor (the descriptors built by `Enumeration.SchemaBuilder.Array` are reused).
	The cache assumes that a descriptor is not mutated after its first use.
]]
const heapCache = setmetatable({} :: {[any]: ArrayHeap},{__mode = "k"})

--[[
	Get the cached ArrayHeap from the descriptor otherwise it compile one and cache it.
]]
@native const function getHeap(descriptor : TypeHelper.Array | TypeHelper.Struct) : ArrayHeap
	local heap = heapCache[descriptor]
	if(heap == nil) then
		heap = compileHeap(descriptor)
		heapCache[descriptor] = heap
	end
	return heap
end

--[[
	Slot -> token of the structure string.
	A descriptor with options is written with its option as a suffix ({Type = "ColorSequence", Option = "F32"} -> "ColorSequenceF32",
	"Normal" being the default option: no suffix), a fixed length between parentheses ("String(5)"), then the count pattern (":3").
]]
const function slotToken(slot : HeapSlot) : string
	local token: string;
	const slotType = slot.Type
	if type(slotType) == "table" then
		const descriptor = slotType :: TypeHelper.BitstreamTableType
		token = descriptor.Type
		if descriptor.Option ~= nil and descriptor.Option ~= "Normal" then token ..= (descriptor.Option :: any) end;
		if descriptor.Length == nil then token ..= `({descriptor.Length})` :: any end;
	else
		token = slotType :: string
	end
	const count = slot.Count
	if count then token ..= `{count}` end
	return token

end
--[[
	Token of the structure string -> slot (the reverse of `slotToken`).
	The types with options come back as descriptors ("ColorSequenceF32" -> {Type = "ColorSequence", Option = "F32"}),
	a bare family name gets the default option "Normal".
]]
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

--[[
	Walks the records in order and calls the callback for every value, with the type of its slot.
	An array record reads its values by position, a struct record reads them by key.
	A pointer slot only stores the value of the child (its array or its struct) for when the walk reaches its record:
	a child always has a bigger counter than its parent, so its value is known before its record comes.
]]
@native const function iterateHeap(heap : ArrayHeap,root : any,callback : IterationCallback) : ()
	const records = heap.Records
	const structs = heap.IsStruct
	const valuesOf : {any} = {root}
	for i = 1,#records do
		const slots = records[i]
		const values : any = valuesOf[i]

		if structs[i] then
			for j = 1,#slots do
				const slot = slots[j]
				const key = slot.Key :: string
				const value = values[key]
				if value == nil then error(`Missing field "{key}" in struct {Addresses.toAddress(i - 1)}`) end;

				const pointer = slot.Pointer
				if pointer then
					assert(type(value == "table"),`The field "{key}" expects a table (nested array or struct)`)
					valuesOf[pointer + 1] = value
				else
					const typeName = slot.Type :: TypeHelper.BitstreamTypeNames
					const count = slot.Count
					if count then
					-- a count pattern on a field: the field holds a table of `count` values
						assert(type(value) == "table",`The field "{key}" expects a table of {count} values`)
						for i = 1,count do
							callback(typeName,value[i])
						end
					else
						callback(typeName,value)
					end
				end
			end
		else
			local valueIndex = 1
			for j = 1,#slots do
				const slot = slots[j]
				const pointer = slot.Pointer
				if pointer then
					const child = values[valueIndex]
					assert(type(child) == "table","An Array descriptor expects a nested array or struct as value")
					valuesOf[pointer + 1] = child
					valueIndex += 1
				else
					const typeName = slot.Type :: TypeHelper.BitstreamTypeNames
					const count = slot.Count
					if count then
						const first : any = values[valueIndex]
						if type(first) == "table" and typeName ~= "Bool8" then
							for k = 1,count do
								callback(typeName,first[k])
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

--[[
	Same as `compileArray` for a struct descriptor ("0A00&=Health=U8,Name=String(5)").
]]
function Resolver.compileStruct(structDescriptor: TypeHelper.Struct) : ArrayHeap
	return getHeap(structDescriptor)
end

--[[
	Heap -> structure string ("0A00=@1A01,@1A02|1A01=|1A02=U8,@1A03|1A03=U8").
	A struct record has a "&" after its address and its slots are written "Key=Token" ("0A00&=Health=U8,Stats=@1A01").
	This is the string that `StructureCodec.optimizePath` compresses before it is written in a buffer.
]]
@native function Resolver.heapToStructure(heap : ArrayHeap) : string
	const records = heap.Records
	const parts : {string} = table.create(#records,"")
	for i = 1,#records do
		const slots = records[i]
		const tokens : {string} = table.create(#slots,"")
		for j = 1,#slots do
			const slot = slots[j]
			const pointer = slot.Pointer
			local token : string
			if pointer then token = "@" .. Addresses.toAddress(pointer)
			else token = slotToken(slot) end;
			const key = slot.Key
			tokens[j] = if(key) then `{key}={token}` else token
		end
		parts[i] = Addresses.toAddress(i - 1) .. (if heap.IsStruct[i] then "&" else "") .. "=" .. table.concat(tokens,",")
	end
	return table.concat(parts,"|")
end

--[[
	Structure string -> heap (the reverse of `heapToStructure`), used to read a buffer that carries its own structure.
	Records must be numbered in order and a pointer must target a later record (that is what `heapToStructure` writes,
	and what the iteration relies on). 
	Cache the result by the compressed string if the same structure comes back often.
]]
@native function Resolver.structureToHeap(structure : string) : ArrayHeap
	const records : {{HeapSlot}} = {}
	const structs : {boolean} = {}
	for record in string.gmatch(structure,"[^|]+") do
		const address,marker,body = string.match(record,"^(%x+)(&?)=(.*)$")
		assert(address and marker and body,`Invalid record "{record}"`)
		const recordIndex = #records
		assert(
			Addresses.toIndex(address) == recordIndex,
			`Address "{address}" is not the expected "{Addresses.toAddress(recordIndex)}": records must be numbered in order`
		)

		const isStruct = marker == "&"
		const slots : {HeapSlot} = {}
		for token in string.gmatch(body,"[^,]+") do
			local key : string? = nil
			local content = token
			if isStruct then
				const fieldName,rest = string.match(token,"^([%w_]+)=(.+)$")
				assert(fieldName and rest,`Invalid struct field {token}`)
				key = fieldName
				content = rest
			end

			if string.byte(content,1) == 64 then -- @
				const target = Addresses.toIndex(string.sub(content,2))
				assert(target > recordIndex,`Pointer "{content}" must target a later record`)
				table.insert(slots,{Pointer = target,Key = key})
			else
				const slot = tokenToSlot(content)
				slot.Key = key
				table.insert(slots,slot)
			end
		end
		table.insert(records,slots)
		table.insert(structs,isStruct)
	end
	return {Records = records,IsStruct = structs}
end

--[[
	Iterates through the compiled array generated by `Enumeration.Array(...)`, including all types and compiled nested arrays
	and structs, at any depth.
	
	Each element is passed to the callback defined in `iterateArray`. 
	The first argument is the typename (`BitstreamTypeNames`), and the second is the array value (`unknown`).
	
	Please note that types containing arrays internally, such as `String` or `RotationCurveKey`, retain their original structure.
	If a count pattern is present, it is automatically removed to retrieve the direct type.
	
	Values are visited record by record, in the order of the fake addresses (0A00, 1A01, 1A02, ...):
	the whole root array first, then each nested array or struct (breadth-first, not depth-first).
	This is the order of the values in the buffer, and the order in which they must be read back.
	
	The callback should primarily be used for writing operations. 
	In most cases, if the callback is not used for writing, `iterateArray` should not be used unnecessarily
]]
function Resolver.iterateArray(
	arrayDescriptor : TypeHelper.Array,
	array : {any},
	callback : IterationCallback
) : ()
	iterateHeap(getHeap(arrayDescriptor),array,callback)
end

--[[
	Same as `iterateArray` for a compiled struct. The fields are visited sorted by name (not in `pairs` order),
	then the nested arrays and structs record by record.
	A field of the descriptor that is `nil` in `structValue` is an error (`Missing field "Key" in struct 0A00`):
	the structure is the schema of the reader, so it cannot skip a value. A field that is not in the descriptor is ignored.
]]
function Resolver.iterateStruct(
	struct : TypeHelper.Struct,
	structValue : {[string] : any},
	callback : IterationCallback
) : ()
	iterateHeap(getHeap(struct),structValue,callback)
end


return Resolver