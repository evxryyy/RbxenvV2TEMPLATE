--!strict
--!native
--!optimize

const Reader = require("./Reader")
const Writer = require("./Writer")
const Extensions = require("./packages/Extensions")
const Constants = require("./packages/Constants")
const Resolver = require("./packages/Resolver")
const StructureCodec = require("./packages/StructureCodec")
const TypeHelper = require("./packages/TypeHelper")

type ArrayHeap = Resolver.ArrayHeap
type Descriptor = TypeHelper.Array | TypeHelper.Struct
type SizeFunction = (value : any,option : string?) -> number

type TypeIO = {
	name : string,    -- name used to find Component.write<name> / read<name>: "U8", "ColorSequenceF32"...
	length : number?, -- fixed length: {Type = "String",Length = 5} / "String(5)"
	option : string?, -- option of a family (ColorSequence, FloatCurveKey...), given to its size function
	fixed : number?,  -- fixed width in bytes
	sizeOf : SizeFunction?, -- dynamic width, depends on the value (and on the option)
	write : (b: Writer.Writer,value : any,length : number?) -> (),
	read : (b : buffer,offset : number,length : number?) -> any,
}

--[[
	Types with an option: REQUIRED_BYTES holds ONE entry for the whole family ("ColorSequence"), a function
	that takes the value and the option ("F32"). The other types ("CFrameF32", "Color3F24"...) have their own entry.
]]
const FAMILY_LIST : {string} = {"RotationCurveKey","FloatCurveKey","NumberSequence"}
const FAMILY_SET : {[string]: boolean} = {}
for _,family in FAMILY_LIST do FAMILY_SET[family] = true end

-- "ColorSequenceF32" -> "ColorSequence","F32" | "ColorSequence" -> "ColorSequence","Normal" | "U8" -> "U8",nil
const function splitFamily(name : string) : (string,string?)
	for i = 1,#FAMILY_LIST do
		const family = FAMILY_LIST[i]
		if string.sub(name,1,#family) == family then
			const option = string.sub(name,#family + 1)
			return family, (option == "" and "Normal" or option)
		end
	end
	return name,nil
end

--[[
	Slot type (string "U8" / "ColorSequenceF32" or descriptor {Type = "ColorSequence",Option = "F32"} / {Type = "String",Length = 5})
	-> size + reader/writer. Both forms give the same result. The option is appended to the name for the reader/writer
	("ColorSequence" + "F32" -> "ColorSequenceF32"), "Normal" being the default option (no suffix).
	Cached: a descriptor table is the same instance for every iteration.
]]
const typeCache = setmetatable({} :: {[any] : TypeIO},{__mode = "k"})

--[[
	Resolves a slot type into everything needed to size, write and read its values.

	`slotType` is what the heap stores in `slot.Type`, in one of these forms:
	- a type name: "U8", "Vector3", "NumberSequenceF16"
	- a descriptor table: {Type = "NumberSequence",Option = "F16"} or {Type = "String",Length = 5}
	For a type with an option, both forms give the same result.

	Returns a `TypeIO`:
	- name   : the full name of the type, the family followed by its option ("ColorSequence" + "F32" -> "ColorSequenceF32").
	           "Normal" is the default option and adds no suffix. This is the name used to find the writer and the reader.
	- length : fixed length of a `String(n)`, nil for the other types.
	- option : option of a family (RotationCurveKey, FloatCurveKey, NumberSequence), nil for the other types.
	           A family without an option gets "Normal".
	- fixed  : width in bytes, when `Constants.REQUIRED_BYTES[family]` is a number.
	- sizeOf : `(value,option) -> number`, when `Constants.REQUIRED_BYTES[family]` is a function
	           (String, PrefixedString, curves, sequences).
	- write  : `(b,offset,value,length?) -> ()`
	- read   : `(b,offset,length?) -> (value,newOffset)`

	The size is looked up with the FAMILY name, not with the full name: REQUIRED_BYTES has a single entry for "NumberSequence"
	(a function that takes the option), but one entry per variant for the other types ("CFrameF32", ...).
	Errors if the type has no entry in `Constants.REQUIRED_BYTES`.

	The result is cached by `slotType` in a weak-key table: a descriptor table is released with the heap that holds it,
	a string key stays in the cache.

	NOTE: `write` and `read` are currently u8 placeholders for every type. Replace them with the writer and the reader
	found from `name` (the assert below checks that both exist), otherwise only the 1-byte types round-trip correctly.
]]
const function resolveType(slotType : any) : TypeIO
	if const cached = typeCache[slotType] then return cached end

	local family : string
	local option : string? = nil
	local length : number? = nil

	if type(slotType) == "table" then
		family = slotType.Type
		option = slotType.Option
		length = slotType.Length
		if option == nil and FAMILY_SET[family] then option = "Normal" end
	else
		family,option = splitFamily(slotType)
	end

	const name = (option and option ~= "Normal") and family .. option or family
	
	const entry : any = (Constants.REQUIRED_BYTES :: any)[family]
	assert(entry,`Unknown size for the type "{family}"`)
	
	const write = (Writer :: {[string]: (...any) -> ()})[("write"..name :: string):lower()]
	const read = (Reader :: {[string]: (...any) -> any})[("read"..name :: string):lower()]
	assert(write and read,`Unsupported type "{name}": Component.write{name} and Component.read{name} are required`)

	const info : TypeIO = {
		name = name,
		length = length,
		option = option,
		fixed = (type(entry) == "number") and entry or nil,
		sizeOf = (type(entry) == "function") and entry or nil :: any,
		write = write,
		read = read,
	}
	typeCache[slotType] = info
	return info
end

-- Number of bytes written by a value. Needed before the writing to allocate the buffer once.
const function widthOf(info : TypeIO,value : any) : number
	if const fixed = info.fixed then return fixed end
	const length = info.length
	if length ~= nil and info.name == "String" then
		assert(
			#value == length,
			`Expected a string of {length} bytes, got {#value}`
		)
		return length
	end
	return (info.sizeOf :: SizeFunction)(value, info.option)
end

const structureCache = setmetatable({} :: {[any]: string},{__mode = "k"})

-- compressed structure -> heap (bounded, the schemas read are usually few)
const MAX_CACHED_STRUCTURE = 64
const heapByStructure : {[string]: ArrayHeap} = {}
local cachedStructures = 0

--[[
	Return the cached heap for a structure, or create a new one.
	`structure` is a string describing the structure of the array or struct, like
	"0A00&=Health=U8,Items=@1A01|1A01=U16,U16,U16"
]]
const function heapOf(structure : string) : ArrayHeap
	if const cached = heapByStructure[structure] then return cached end
	const heap = Resolver.structureToHeap(StructureCodec.unoptimizePath(structure))
	if cachedStructures >= MAX_CACHED_STRUCTURE then
		table.clear(heapByStructure)
		cachedStructures = 0
	end
	heapByStructure[structure] = heap
	cachedStructures += 1
	return heap
end

--[[
	Serializes a value described by an Array or a Struct descriptor.

	Returns two values:
	- structure : the schema of the value (e.g. "0A00&=Health=U8,Items=@1A01|1A01=U16,U16,U16"), compressed by
	  `StructureCodec.optimizePath`. It is a string of raw bytes (it can contain "\0"), store it next to `data`,
	  for example with `buffer.writestring` behind a `u16` that holds its length.
	- data : a buffer with the values only, written record by record (0A00, 1A01, 1A02, ...), breadth-first,
	  the same order as `Resolver.iterateArray` / `Resolver.iterateStruct`.
	  The fields of a struct are written sorted by name, not in `pairs` order.

	`decode(structure,data)` rebuilds the value from these two results, without the descriptor.

	Parameters:
	- descriptor : an Array (`{Type = "Array",Types = {...}}`) or a Struct (`{Type = "Struct",Fields = {...}}`) descriptor.
	               The kind is read from `descriptor.Type`. Nested arrays and structs can be nested at any depth.
	- root       : the value to write, a table that matches the descriptor
	               (an array for an Array descriptor, a dictionary for a Struct descriptor).

	A slot with a count pattern ("U8:3") reads its `count` values either consecutively in the parent array,
	or from a nested table (struct fields always use a table).

	Errors:
	- `root` is not a table.
	- A value is missing (nil) for a slot of the descriptor, or a struct field is missing.
	- A type has no entry in `Constants.REQUIRED_BYTES`, or no writer/reader.

	Performance: the compressed structure is cached per descriptor (the descriptor must not be mutated after its first use).
	The values are collected first to compute the size, then the buffer is allocated once and filled.
]]
export function encode(descriptor : Descriptor,root : {[any]: any}) : (string,Writer.Writer)
	assert(type(root) == "table","encode expects a table (array or struct) as value")
	const isStruct = descriptor.Type == "Struct"

	local structure: string? = structureCache[descriptor]
	if structure == nil then
		const heap = (isStruct) and Resolver.compileStruct(descriptor :: TypeHelper.Struct) or
		Resolver.compileArray(descriptor :: TypeHelper.Array)
		structure = StructureCodec.optimizePath(Resolver.heapToStructure(heap))
		structureCache[descriptor] = structure
	end

	const infos : {TypeIO} = {}
	const values : {any} = {}
	const widths : {number} = {}
	local count,size = 0,0

	const function collect(slotType : any,value : any)
		const info = resolveType(slotType)
		if value == nil then error(`Missing value for a {info.name} (value n°{count + 1})`) end
		const width = widthOf(info,value)
		count += 1
		infos[count] = info
		values[count] = value
		widths[count] = width
		size += width
	end

	if isStruct then
		Resolver.iterateStruct(descriptor :: TypeHelper.Struct,root,collect)
	else
		Resolver.iterateArray(descriptor :: TypeHelper.Array,root :: {any},collect)
	end

	const data = Writer.init({
		size = size,
		autoAllocation = false
	})
	local offset = 0
	for i = 1,count do
		const info = infos[i]
		info.write(data,values[i],info.length)
		offset += widths[i]
	end

	return structure :: string,data
end

--[[
	Rebuilds the value by walking the records in the same order as `Resolver.iterateHeap`.
	A pointer slot creates the child table right away: its record always comes later (a child has a bigger index
	than its parent), so the table exists when the walk reaches it.
	The offset comes from the readers (they return the new offset), so the dynamic widths need no computation here.
]]
export function decode(structure : string,data : buffer) : {[any] : any}
	const heap = heapOf(structure)
	const records = heap.Records
	const structs = heap.IsStruct

	const root : {[any] : any} = {}
	const valuesOf : {any} = {root}
	local offset = 0

	for i = 1,#records do
		const slots = records[i]
		const values : any = valuesOf[i]
		assert(values ~= nil,`Corrupted structure: the record {i - 1} is not targeted by any pointer`)

		if structs[i] then
			for j = 1,#slots do
				const slot = slots[j]
				const key = slot.Key :: string
				const pointer = slot.Pointer
				if pointer then
					const child = {}
					valuesOf[pointer + 1] = child
					values[key] = child
				else
					assert(slot.Type ~= nil,`Corrupted structure: the field "{key}" has no type`)
					const info = resolveType(slot.Type)
					const count = slot.Count
					if count then
						-- count pattern on a field: a table of `count` values
						const list : {any} = table.create(count)
						for k = 1,count do
							list[k] = info.read(data,offset,info.length)
							offset += widthOf(info,list[k])
						end
						values[key] = list
					else
						values[key] = info.read(data,offset,info.length)
						offset += widthOf(info,values[key])
					end
				end
			end
		else
			local index = 1
			for j = 1,#slots do
				const slot = slots[j]
				const pointer = slot.Pointer
				if pointer then
					const child = {}
					valuesOf[pointer + 1] = child
					values[index] = child
					index += 1
				else
					assert(slot.Type ~= nil,`Corrupted structure: the slot {j} of the record {i - 1} has no type`)
					const info = resolveType(slot.Type)
					const count = slot.Count
					if count then
						-- count pattern in an array: `count` consecutive values
						for _ = 1,count do
							values[index] = info.read(data,offset,info.length)
							offset += widthOf(info,values[index])
							index += 1
						end
					else
						values[index] = info.read(data,offset,info.length)
						offset += widthOf(info,values[index])
						index += 1
					end
				end
			end
		end
	end

	return root
end

export function encodeAny<T>(value: any,writer: Writer.Writer?) : T
	const kindOf = Extensions.kindOf(value)
	const typeKindOf = type(kindOf)
	if typeKindOf == "string" then
		const func = (Writer :: {[string]: (...any) -> ()})["write"..(kindOf :: string):lower()]
		if not func then error(`The kind "{kindOf}" is not supported`) end
		if not writer then
			writer = Writer.init({size = 0})
			func(writer,value)
			return writer :: T
		else
			func(writer,value)
			return nil :: T
		end
	elseif typeKindOf == "table" then
		if const info = (kindOf :: any).Type then
			if info == "String" then
				const t = (kindOf :: any)
				if not writer then
					writer = Writer.init({size = 0})
					Writer.writestring(writer,value)
					return writer :: T
				else
					Writer.writestring(writer,value)
					return nil :: T
				end
			elseif info == "Array" or info == "Struct" then
				const structure,data = encode(kindOf :: any,value :: {[any] : any})
				return {Structure = structure,Data = data} :: T
			else
				const option = ((kindOf :: any).Option:lower() == "normal") and "" or (kindOf :: any).Option:lower()
				const func = (Writer :: {[string]: (...any) -> ()})["write"..(info :: string):lower()..option]
				if not writer then
					writer = Writer.init({size = 0})
					func(writer,value)
					return writer :: T
				else
					func(writer,value)
					return nil :: T
				end
			end
		else
			error(`The kind "{kindOf}" is not supported`)
		end
	end
	error("The kind of the value is not supported")
end

export function shrink(writer: Writer.Writer) : ()
	if buffer.len(writer.buffer) <= writer.offset then return end
	const b = buffer.create(writer.offset)
	if writer.offset > 0 then buffer.copy(b,0,writer.buffer,0,writer.offset) end
	writer.buffer = b
	writer.size = writer.offset
end

export function getRemainingSpace(writer: Writer.Writer) : number
	return buffer.len(writer.buffer) - writer.offset
end

export function getBufferSize(writer: Writer.Writer) : number
	return buffer.len(writer.buffer)
end

export function clearbuffer(writer: Writer.Writer) : ()
	writer.buffer = buffer.create(buffer.len(writer.buffer))
	writer.offset = 0
	writer.size = buffer.len(writer.buffer)
end

export function copyfrom(writer: Writer.Writer) : buffer
	const copy = buffer.create(writer.offset)
	buffer.copy(copy,0,writer.buffer,0,writer.offset)
	return copy
end

export function clean(writer: Writer.Writer) : ()
	clearbuffer(writer)
	table.clear(writer)
	writer = nil :: any
end