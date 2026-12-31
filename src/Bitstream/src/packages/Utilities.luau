--!strict
const TypeHelper = require("./TypeHelper")

type TableKind = "Empty" | "Array" | "Struct" | "Mixed"

--[[
	Classifies a table in one pass over all its keys:
	- "Empty"  : no key
	- "Array"  : keys are exactly 1..n (no hole, no other key)
	- "Struct" : every key is a string
	- "Mixed"  : anything else (array part + struct keys, holes, float/negative/boolean keys...)
]]
@native function getTableKind(t : {[any] : any}) : TableKind
	local count = 0
	local maxIndex = 0
	local onlyIndexes = true -- every key is a positive integer
	local onlyStrings = true -- every key is a string
	for key in pairs(t) do
		count += 1
		if(type(key) == "string") then
			onlyIndexes = false
		else
			onlyStrings = false
			if(type(key) == "number" and key >= 1 and key % 1 == 0) then
				if(key > maxIndex) then maxIndex = key end
			else
				onlyIndexes = false
			end
		end
	end
	if(count == 0) then return "Empty" end
	-- distinct positive integers whose maximum equals their count are exactly 1..count
	if(onlyIndexes and maxIndex == count) then return "Array" end
	if(onlyStrings) then return "Struct" end
	return "Mixed"
end

@native function getBytesData(n : number,clampBits : boolean) : TypeHelper.BytesData
	if n == math.huge or n == -math.huge or n ~= n then
		error("Unable to get bytes data from this number")
	end
	if n < 0 then
		local bits = 1
		local value = -(n + 1)
		while value > 0 do
			value = math.floor(value / 2)
			bits += 1
		end
		const bytes = math.ceil(bits / 8)
		return {
			bits = if clampBits then bytes * 8 else bits,
			bytes = bytes,
			isUnsigned = false,
		}
	end
	if n == 0 then
		return {
			bits = 1,
			bytes = 1,
			isUnsigned = true,
		}
	end
	const bits = math.ceil(math.log(n + 1, 2))
	const bytes = math.ceil(bits / 8)
	return {
		bits = if clampBits then bytes * 8 else bits,
		bytes = bytes,
		isUnsigned = true,
	}
end

@native function ensureCapacity(b : buffer,offset : number,payload : number,perfomAutoAllocation : boolean) : buffer
	if offset < 0 or offset >= math.huge or offset % 1 ~= 0 then
		error("Offset must be a finite non-negative integer")
	end
	const bufferSize = buffer.len(b)
	const required = offset + payload
	if required <= bufferSize then
		return b
	end
	if not perfomAutoAllocation then
		error("Out of bounds detected: auto allocation is disabled.")
	end
	const newBuffer = buffer.create(required)
	buffer.copy(newBuffer, 0, b, 0, bufferSize)
	return newBuffer
end

@native function ensureReadable(b : buffer,offset : number,payload : number) : boolean
	if offset < 0 or offset >= math.huge or offset % 1 ~= 0 then return false end
	if payload < 0 or payload >= math.huge or payload % 1 ~= 0 then return false end
	const bufferSize = buffer.len(b)
	return offset <= bufferSize and payload <= bufferSize - offset
end

const Utilities = {}
Utilities.__index = Utilities

function Utilities.getEquivalentBytesInfoFromNumber(n : number, clampBits : boolean?) : TypeHelper.BytesData
	return getBytesData(n,clampBits or false)
end

function Utilities.getTableKind(t : {[any] : any}) : TableKind
	return getTableKind(t)
end

-- Exactly 8 booleans at 1..8 and nothing else (a struct part makes it false)
function Utilities.isBool8(bools : {boolean}) : boolean
	if(#bools ~= 8) then return false end
	for i = 1,8 do
		if(type(bools[i]) ~= "boolean") then return false end
	end
	local count = 0
	for _ in pairs(bools :: {[any] : any}) do count += 1 end
	return count == 8
end

-- Pure array only: a mixed table is NOT an array anymore (an empty table counts as an empty array)
function Utilities.isArray(values : {[any] : any}) : boolean
	const kind = getTableKind(values)
	return kind == "Array" or kind == "Empty"
end

-- Pure struct only: a mixed table is NOT a struct anymore
function Utilities.isStruct(struct : {[any] : any}) : boolean
	return getTableKind(struct) == "Struct"
end

function Utilities.ensureCapacity(b : buffer,offset : number,payload : number,perfomAutoAllocation : boolean?) : buffer
	return ensureCapacity(b, offset, payload, perfomAutoAllocation or false)
end

function Utilities.ensureReadable(b : buffer,offset : number,payload : number) : boolean
	return ensureReadable(b, offset, payload)
end

return Utilities