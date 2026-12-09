--!strict
--!native
--!optimize 2

const Addresses = require("./Addresses")
const Enumeration = require("./Enumeration")

--[[
	Compresses the structure string of an array ("0A00=@1A01,@1A02|1A01=|1A02=U8,@1A03|1A03=U8")
	with a static Huffman code, token by token (a token = a whole type name, not a character).

	The addresses are not stored: records are numbered in order (0A00, 1A01, 1A02, ...) and the k-th pointer of the
	stream always targets the record k, so `unoptimizePath` rebuilds the exact same string.
	`optimizePath` throws if the structure is not numbered like that.

	Symbols (ids are 1-based):
	- PTR "@"      : pointer to the next record (its address is implicit)
	- SEP "|"      : end of a record, the next one starts
	- END "%"      : end of the structure
	- COLON ":"    : a count pattern follows ("U8:3"), written as digit symbols
	- DIGIT 0-9    : digits of the count
	- ESC          : a token that is not in the table (unknown type, extra option...) is written raw:
	                 8 bits of length, then 8 bits per byte
	- one symbol per Bitstream type name

	Bits are written starting from the lowest bit of each byte (LSB first), the last byte is padded with zeros,
	the decoder stops on END so the padding is ignored.

	WARNING: TYPE_NAMES and CODE_LENGTHS are part of the wire format. Never reorder or edit them,
	otherwise buffers written before cannot be read anymore. New types simply go through ESC until you
	regenerate the table (and then it is a new format version).
]]

-- Symbol ids
const PTR = 1
const SEP = 2
const END = 3
const COLON = 4
const DIGIT0 = 5 -- digit d -> DIGIT0 + d (5..14)
const ESC = 15
const FIRST_TYPE = 16 -- type number i (1-based, same order as BitstreamEnumeration) -> FIRST_TYPE + i - 1

const TYPE_NAMES : {string} = {}
for name,_ in pairs(Enumeration.BitstreamEnumeration) do
	TYPE_NAMES[#TYPE_NAMES + 1] = name
end

-- Code length in bits of every symbol, by id (1..94)
const CODE_LENGTHS : {number} = {
	-- PTR, SEP, END, COLON, digits 0 to 9, ESC
	5, 5, 5, 6, 8, 8, 7, 7, 8, 9, 8, 9, 8, 9, 9,
	-- types
	6, 5, 8, 4, 9, 9, 9, 7, 3, 4,  -- I8 ... U16
	7, 5, 9, 9, 9, 9, 6, 8, 4, 5,  -- U24 ... F64
	4, 5, 5, 7, 9, 9, 9, 9, 6, 9,  -- String ... Vector3float24
	9, 9, 9, 5, 8, 7, 5, 8, 8, 6,  -- Vector3float32 ... Color3
	9, 9, 9, 8, 7, 9, 9, 9, 6, 9,  -- Color3F24 ... Region3
	9, 9, 9, 9, 9, 9, 9, 9, 9, 9,  -- Region3Quaternion ... FloatCurveKey
	9, 9, 9, 9, 9, 9, 9, 9, 9, 9,  -- FloatCurveKeyF16 ... NumberRangeF24
	9, 9, 8, 8, 8, 8, 8, 8, 8,  -- NumberRangeF64 ... Region3int16
}

-- Map id to type name
const TYPE_ID : {[string] : number} = {}
for i = 1,#TYPE_NAMES do
	TYPE_ID[TYPE_NAMES[i]] = FIRST_TYPE + i - 1
end

const SYMBOL_COUNT = #CODE_LENGTHS

--[[
	Canonical codes: symbols sorted by (length,id), consecutive codes inside a length.
	Codes are stored reversed, so that the first bit of a code its the lowest bit. (LSB)
]]
const CODES : {number} = table.create(SYMBOL_COUNT,0)
local maxLength = 0
do
	const order : {number} = table.create(SYMBOL_COUNT,0)
	for id = 1,SYMBOL_COUNT do
		order[id] = id
		maxLength = math.max(maxLength,CODE_LENGTHS[id])
	end
	table.sort(order,function(a : number,b : number) : boolean
		const lengthA,lengthB = CODE_LENGTHS[a],CODE_LENGTHS[b]
		if lengthA ~= lengthB then return lengthA < lengthB end
		return a < b
	end)

	local code = 0
	local previousLength = 0
	for i = 1,SYMBOL_COUNT do
		const id = order[i]
		const length = CODE_LENGTHS[id]
		code = bit32.lshift(code,length - previousLength)
		local reversed = 0
		for bit = 0,length - 1 do
			if(bit32.band(bit32.rshift(code,bit),1) == 1) then
				reversed = bit32.bor(reversed,bit32.lshift(1,length - 1 - bit))
			end
		end
		CODES[id] = reversed
		code += 1
		previousLength = length
	end
end

const MAX_LENGTH = maxLength
const TABLE_SIZE = bit32.lshift(1,MAX_LENGTH)
const TABLE_MASK = TABLE_SIZE - 1

--[[
	Decode table: map the first 2^n bits of a bitstream to a symbol.
	
	the next MAX_LENGTH bits -> symbol id. 
	A code shorter than MAX_LENGTH fills every entry that starts with it.
]]
const DECODE : {number} = table.create(TABLE_SIZE,0)
for id = 1,SYMBOL_COUNT do
	for index = CODES[id],TABLE_SIZE - 1,bit32.lshift(1,CODE_LENGTHS[id]) do
		DECODE[index + 1] = id
	end
end

const StructureCodec = {}
StructureCodec.__index = StructureCodec

--[[
	Compresses a structure string. The result is a string of raw bytes (it can contain any byte, "\0" included),
	meant to be written with `buffer.writestring` after a `u16` that holds its length.
	It is a one-time cost per schema: cache the result next to the compiled array (`Resolver.compileArray`).
]]
function StructureCodec.optimizePath(structure : string) : string
	const ops : {number | string} = {}
	local recordIndex = 0
	local pointerCount = 0

	for record in string.gmatch(structure,"[^|]+") do
		const address,body = string.match(record,"^(%x+)=(.*)$")
		assert(address and body,`Invalid record "{record}"`)
		assert(
			address == Addresses.toAddress(recordIndex),
			`Address "{address}" is not the expected "{Addresses.toAddress(recordIndex)}": records must be numbered in order`
		)
		if recordIndex > 0 then table.insert(ops,SEP) end

		for token in string.gmatch(body,"[^,]+") do
			if string.byte(token,1) == 64 then -- "@"
				pointerCount += 1
				assert(
					string.sub(token,2) == Addresses.toAddress(pointerCount),
					`Pointer "{token}" is not the expected "@{Addresses.toAddress(pointerCount)}": pointers must target the records in order`
				)
				table.insert(ops,PTR)
			else
				local name = token
				local count : string? = nil
				const colon = string.find(token,":",1,true)
				if colon then
					name = string.sub(token,1,colon - 1)
					count = string.sub(token,colon + 1)
				end

				const typeId = TYPE_ID[name]
				if typeId and (count == nil or string.match(count,"^%d+$")) then
					table.insert(ops,typeId)
					if count then
						table.insert(ops,COLON)
						for i = 1,#count do
							table.insert(ops,DIGIT0 + string.byte(count,i) - 48)
						end
					end
				else
					assert(#token <= 255,`Token too long for ESC (max 255 bytes): "{token}"`)
					table.insert(ops,ESC)
					table.insert(ops,token)
				end
			end
		end
		recordIndex += 1
	end
	table.insert(ops,END)

	local totalBits = 0
	for i = 1,#ops do
		const op = ops[i]
		if type(op) == "number" then
			totalBits += CODE_LENGTHS[op]
		else
			totalBits += 8 + 8 * #op
		end
	end

	const output = buffer.create(math.ceil(totalBits / 8))
	local bytePos = 0
	local acc = 0
	local accBits = 0

	const function writeBits(value : number,count : number)
		acc = bit32.bor(acc,bit32.lshift(value,accBits))
		accBits += count
		while accBits >= 8 do
			buffer.writeu8(output,bytePos,bit32.band(acc,255))
			bytePos += 1
			acc = bit32.rshift(acc,8)
			accBits -= 8
		end
	end

	for i = 1,#ops do
		const op = ops[i]
		if type(op) == "number" then
			writeBits(CODES[op],CODE_LENGTHS[op])
		else
			writeBits(#op,8)
			for j = 1,#op do
				writeBits(string.byte(op,j),8)
			end
		end
	end
	if accBits > 0 then
		buffer.writeu8(output,bytePos,bit32.band(acc,255))
	end

	return buffer.readstring(output,0,buffer.len(output))
end

--[[
	Rebuilds the structure string (with its addresses) from the output of `optimizePath`.
]]
function StructureCodec.unoptimizePath(compressed : string) : string
	const length = #compressed
	const records : {string} = {}
	local tokens : {string} = {}
	local recordIndex = 0
	local pointerCount = 0
	local counting = false
	local countText = ""
	local acc = 0
	local accBits = 0
	local bytePos = 1

	while true do
		-- keep at least MAX_LENGTH bits in the accumulator (missing bytes read as zeros)
		while accBits < MAX_LENGTH do
			acc = bit32.bor(acc,bit32.lshift(string.byte(compressed,bytePos) or 0,accBits))
			bytePos += 1
			accBits += 8
		end
		if bytePos > length + 3 then
			error("Corrupted structure: the end symbol was not found")
		end

		const symbol = DECODE[bit32.band(acc,TABLE_MASK) + 1]
		const codeLength = CODE_LENGTHS[symbol]
		acc = bit32.rshift(acc,codeLength)
		accBits -= codeLength

		if symbol >= DIGIT0 and symbol < DIGIT0 + 10 then
			assert(counting,"Corrupted structure: a digit outside of a count pattern")
			countText ..= tostring(symbol - DIGIT0)
			continue
		end
		if counting then
			tokens[#tokens] ..= ":" .. countText
			counting = false
		end

		if symbol == PTR then
			pointerCount += 1
			table.insert(tokens,"@" .. Addresses.toAddress(pointerCount))
		elseif symbol == COLON then
			counting = true
			countText = ""
		elseif symbol == ESC then
			while accBits < 8 do
				acc = bit32.bor(acc,bit32.lshift(string.byte(compressed,bytePos) or 0,accBits))
				bytePos += 1
				accBits += 8
			end
			const rawLength = bit32.band(acc,255)
			acc = bit32.rshift(acc,8)
			accBits -= 8

			const chars : {string} = table.create(rawLength,"")
			for i = 1,rawLength do
				while(accBits < 8) do
					acc = bit32.bor(acc,bit32.lshift(string.byte(compressed,bytePos) or 0,accBits))
					bytePos += 1
					accBits += 8
				end
				chars[i] = string.char(bit32.band(acc,255))
				acc = bit32.rshift(acc,8)
				accBits -= 8
			end
			table.insert(tokens,table.concat(chars))
		elseif symbol == SEP or symbol == END then
			table.insert(records,Addresses.toAddress(recordIndex) .. "=" .. table.concat(tokens,","))
			recordIndex += 1
			tokens = {}
			if symbol == END then break end
		else
			table.insert(tokens,TYPE_NAMES[symbol - FIRST_TYPE + 1])
		end
	end

	return table.concat(records,"|")
end

return StructureCodec