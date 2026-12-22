--!strict
const TypeHelper = require("./TypeHelper")
const Enumeration = require("./Enumeration")
const Utilities = require("./Utilities")

const ROBLOX_TYPES = {
	["Enum"] = "EnumItem",
	["PrefixedString"] = "string",["String"] = "string",
	["RectFloat32"] = "Rect",["RectFloat24"] = "Rect",
	["CFrameF24"] = "CFrame",["CFrameF32"] = "CFrame",["CFrameF64"] = "CFrame",["CFrameQuantized"] = "CFrame",["CFrameQuaternion"] = "CFrame",
	["Vector3float24"] = "Vector3",["Vector3float32"] = "Vector3",["Vector3int16"] = "Vector3",["Vector3uint16"] = "Vector3",
	["Vector2float24"] = "Vector2",["Vector2float32"] = "Vector2",["Vector2int16"] = "Vector2",["Vector2uint16"] = "Vector2",
	["Region3CFrameF24"] = "Region3",["Region3CFrameF32"] = "Region3",["Region3Quantized"] = "Region3",["Region3Quaternion"] = "Region3",
	["NumberRangeF16"] = "NumberRange",["NumberRangeF24"] = "NumberRange",["NumberRangeF64"] = "NumberRange"
}

-- Different mapped types table from Resolver
const MAPPED_TYPES = {
	CFrame = "CFrameF32",
	Color3 = "Color3",
	Region3 = "Region3CFrameF32",
	RotationCurveKey = {Type = "RotationCurveKey",Option = "CFrameF32"} :: TypeHelper.RotationCurveKey,
	FloatCurveKey = {Type = "FloatCurveKey",Option = "F32"} :: TypeHelper.FloatCurveKey,
	NumberSequence = {Type = "NumberSequence",Option = "Normal"} :: TypeHelper.NumberSequence,
	string = function(str: string) return {Type = "String",Length = #str} :: TypeHelper.String end,
	table = function<T>(t: {[any]: any})
		const kind = Utilities.getTableKind(t)
		if kind == "Mixed" then
			error("A table cannot hold an array part and struct keys at the same time")
		elseif kind == "Empty" then
			return {Type = "Array",Types = {}}
		elseif kind == "Struct" then
			return {Type = "Struct",Fields = {}} :: T
		elseif kind == "Array" then
			return {Type = "Array",Types = {}} :: T
		end
		error("Unknow table kind")
	end,
	EnumItem = "Enum"
}

const buf = buffer.create(4)
const floatSelectionBuffer = buffer.create(4)

-- Fixed numbers (used for big-endian manual packing etc..)
const fInfinity = 0x7C00 -- 31_744 (used for infinity in float16)
const fSubNormal = 0x03FF -- 1023 (used for subnormals in float16)
const f31bit = 0x1F -- 31 (used for 31 bit fixed numbers)
const f15bit = 0xF -- 15 (used for 15 bit fixed numbers)
const f10bit = 0x0A -- 10 (used for the exponent in f16)
const f24_exp_bits = 5 -- 5 (used for 24 bit fp fixed numbers)
const f24_mant_bits = 18 -- 18 (used for 24 bit fp fixed numbers)

--[[
	Represents a floats to its unsigned int32 equivalent.
	
	floatToBits(3.14) --> 1078523331
	
	@return : number
]]
@native
export function floatToBits(n: number): number
	buffer.writef32(buf, 0, n)
	return buffer.readu32(buf, 0)
end

--[[
	Represents the opposite effect of floatToBits()
	
	bitsToFloat(1078523331) --> 3.14
	
	@return : number
]]
@native
export function bitsToFloat(bits: number): number
	buffer.writeu32(buf, 0, bits)
	return buffer.readf32(buf, 0)
end

--[[
	Transform a basic [axis: Vector3,angle: number], mostly returned by CFrame:ToAxisAngle()
	and convert it to a full quaternion.
	
	example: 
		const axis,number = workspace.Baseplate.CFrame:ToAxisAngle()
		print(Extensions.axisAngleToQuaternion(axis,number)) -- {x =  0,y = 0 z = 0 w = 1}
		
	@returns : {x : number, y : number, z : number, w : number}
	The converted quaternion.
]]
@native
export function axisAngleToQuaternion(axis : Vector3,angle : number) : TypeHelper.Quaternion
	const halfAngle = angle / 2
	const s = math.sin(halfAngle)
	const c = math.cos(halfAngle)
	return {
		x = axis.X * s,
		y = axis.Y * s,
		z = axis.Z * s,
		w = c
	}
end

--[[
	From the position and the converted quaternion from axisAngleToQuaterion()
	It convert it back to a CFrame.
	
	example:
		const axis,number = workspace.Baseplate.CFrame:ToAxisAngle()
		const quat = Extensions.axisAngleToQuaterion(axis,number)

		print(Extensions.quaternionToCFrame(workspace.Baseplate.Position,quat)) -- 0, -8, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1 
		-- Exactly the same as workspace.Baseplate.CFrame
		
	@return : CFrame
	The CFrame made from the position and the quaternion.
]]
@native
export function quaternionToCFrame(pos : Vector3,quaternion : TypeHelper.Quaternion) : CFrame
	const xx,yy,zz =
		quaternion.x*quaternion.x,
		quaternion.y*quaternion.y,
		quaternion.z*quaternion.z
	const xy,xz,yz =
		quaternion.x*quaternion.y,
		quaternion.x*quaternion.z,
		quaternion.y*quaternion.z
	const wx,wy,wz =
		quaternion.w*quaternion.x,
		quaternion.w*quaternion.y,
		quaternion.w*quaternion.z
	return CFrame.new(pos.X,pos.Y,pos.Z,
		1 - 2 * (yy + zz), 2 * (xy - wz), 2 * (xz + wy),
		2 * (xy + wz), 1 - 2 * (xx + zz), 2 * (yz - wx),
		2 * (xz - wy), 2 * (yz + wx), 1 - 2 * (xx + yy)
	)
end

--[[
	Encode a 16-bit floating point number from a default 32-bit foat
	FP/16 / Half-precision floating-point format (1-5-10).
	
	NaN/Inf are supported and directly returned as NaN or huge
	
	example: 
		const uint = Extensions.toFloat16(3.14) 
		-- only the uint16 is needed, (uint = 16_968),(sign = 0),(mantissa = 584),(exponent = 16)
		buffer.writeu16(b,offset,uint)
		
	@returns : number
	the decoded 16-bit float
]]
@native
export function toFloat16(value : number) : (number,number,number,number)
	local sign,mantissa,exponent = 0,0,0
	if value < 0 or (value == 0 and 1 / value == -math.huge) then
		sign = 1; value = -value
	end
	if (value ~= value) then exponent = 31; mantissa = 512;
	elseif (value == math.huge) then exponent = 31;
	elseif (value == 0) then return bit32.lshift(sign, 15), sign, 0, 0
	elseif (value < (2 ^ -14)) then
		mantissa = math.floor(value * (2 ^ 24) + 0.5)
		if(mantissa >= 1024) then exponent = 1; mantissa = 0 end;
	else
		const e = math.floor(math.log(value) / math.log(2))
		mantissa = math.floor((((value / 2 ^ e)) - 1) * 1024 + 0.5)
		exponent = e + 15
		if(mantissa >= 1024) then mantissa = 0; exponent += 1; end
		if(exponent >= 31) then exponent = 31; mantissa = 0; end
	end
	const uint16 = bit32.bor(bit32.lshift(sign,15),bit32.lshift(exponent,10),mantissa)
	return uint16,sign,mantissa,exponent
end

--[[
	Decode a 16-bit floating point number from a buffer at a given offset.
	FP16 / Half-precision floating-point format (1-5-10).
	
	NaN/Inf are supported and directly returned as NaN or huge
	
	example: 
		const uint = Extensions.toFloat16(3.14) 
		-- only the uint16 is needed, (uint = 16_968),(sign = 0),(mantissa = 584),(exponent = 16)
		buffer.writeu16(b,offset,uint)
		
		print(Extensions.decodeF16(b,offset)) --> 3.140625
		
	@returns : number
	the decoded 16-bit float
]]
@native
export function decodeF16(buff : buffer,offset : number) : number
	const uint16 = buffer.readu16(buff,offset)
	const sign = bit32.rshift(uint16,f15bit)
	const exponent = bit32.band(bit32.rshift(uint16, f10bit),f31bit)
	const mantissa = bit32.band(uint16,fSubNormal)
	if(exponent == 0) then
		if(mantissa == 0) then return if(sign == 0) then 0 else -0;
		else
			const value = mantissa * (2 ^ -24);
			return if(sign == 0) then value else -value;
		end
	elseif(exponent == 31) then
		if(mantissa == 0) then
			return if(sign == 0) then math.huge else -math.huge;
		else
			return 0/0;
		end
	end
	const value = (1 + mantissa / 1024) * (2 ^ (exponent - f15bit))
	return if(sign == 0) then value else -value;
end

--[[
	Searches for a type identifier in the `BitstreamEnumeration` table and returns the corresponding type name.
	
	searchEnumTypeIdentifier(0) -> "I8"
	searchEnumTypeIdentifier(15) -> "F8"
	
	An error is thrown if the type identifier is not found.
]]
@native
export function searchEnumTypeIdentifier<T>(typeIdentifier : number) : TypeHelper.BitstreamTypeNames
	return Enumeration.fromValue(typeIdentifier) :: T
end


--[[
	Convert a string type name to a literal type.
	
	bitstreamTypesToLiteralTypes("I8") -> "number"
	bitstreamTypesToLiteralTypes("String") -> "string"
	bitstreamTypesToLiteralTypes(RotationCurveKeyType) -> "RotationCurveKey"
	
	if the type name is already by default a type for roblox like "UDim" will directly be "UDim"
	Otherwise its check for the `ROBLOX_TYPES` table. (i.e "CFrameF32" -> "CFrame") etc... (look at the `ROBLOX_TYPES` table)
]]
export function bitstreamTypesToLiteralTypes(typeName : string) : string
	if const rbxlType = ROBLOX_TYPES[typeName] then
		return rbxlType
	end
	const symbol = string.sub(typeName,1,1)
	const isOnly3Letters = (#typeName <= 3)
	if (symbol == "U" or symbol == "I" or symbol == "F") and isOnly3Letters then
		return "number"
	elseif symbol == "B" then
		return "boolean"
	end
	return typeName
end

--[[
	Encode a 32-bit float into a encoded 24-bit float using the 1-8-15 format
	NaN or Inf/-Inf is handled as 8_388_607 (Maximum, decoded ouput will be : 65_535.875 or negative -65_535.875)
	
	```luau
	const list = {10.124,11.255,11.365,1.234,0/0,math.huge} -- (two last marked as NaN/Inf for testing)

	for n in list do 
		print(Extensions.encodeF24(list[n]))
	end
	```
	
	@returns : number -- 24-bit float
]]
@native
export function encodeF24(float : number) : number
	local sign = 0
	if(float < 0) then
		sign = 1; float = -float;
	elseif (float == 0) then return 0;
	end
	const bits = floatToBits(float)
	const exponent32 = bit32.extract(bits,23,8)
	const mantissa32 = bit32.extract(bits,0,23)
	local exponent = exponent32 - 127 + 16
	local mantissa = 0
	if(exponent32 == 255) then return bit32.bor(bit32.lshift(sign, 23),0x7FFFFF) end;
	if(exponent <= 0) then
		mantissa = math.floor(float * (2 ^ 33) + 0.5)
		if(mantissa >= 262_144) then return bit32.bor(bit32.lshift(sign, 23),bit32.lshift(1,18)) end;
		return bit32.bor(bit32.lshift(sign, 23),mantissa)
	end
	mantissa = math.floor(mantissa32 / 32 + 0.5)
	if(mantissa == 262_144) then
		mantissa = 0; exponent += 1
	end
	if(exponent > 31) then return bit32.bor(bit32.lshift(sign,23),0x7FFFFF) end;
	return bit32.bor(bit32.lshift(sign, 23),bit32.lshift(exponent, 18),mantissa)
end

--[[
	Decode a 24-bit float from the encoded 24-bit float.
	We use 1-8-15 format for the 24-bit float close enough to the default 32-bit float format.
	
	```luau
	const list = {10.124,11.255,11.365,1.234}

	for n in list do 
		print(Extensions.decodeF24(Extensions.encodeF24(list[n]))) 
	end
	
	-- Results:
	  [1]: 10.123992919921875
	  [2]: 11.2550048828125
	  [3]: 11.364990234375
	  [4]: 1.2340011596679688
	```
	
	@returns : number
	the decoded 24-bit float.
]]
@native
export function decodeF24(b24: number) : number
	const sign = bit32.extract(b24,23,1)
	const exponent = bit32.extract(b24,f24_mant_bits,f24_exp_bits)
	const mantissa = bit32.extract(b24,0,f24_mant_bits)
	if(exponent == 0 and mantissa == 0) then return 0 end;
	local value = 0
	if(exponent == 0) then
		value = mantissa * (2 ^ -33)
	else
		value = (1 + mantissa / 262_144) * (2 ^ (exponent - 16))
	end
	return if(sign == 1) then -value else value;
end

--[[
	Encode a 8-bit float from the original 32bit-float
	This encode format refer to the E4M3 (exponent 4-bit, mantissa 3-bit) and as usual 1 for the sign.
	NaN or Inf/-Inf is handled between 127 if the sign is 0, 255 if the sign is 1.
	
	```luau
	const list = {10.124,11.255,0.365,1.234}

	for n in list do 
		print((Extensions.encodeF8(list[n]))) 
	end
	
	-- Results are : 82,83,44,58
	```
	
	@returns : number
	the encoded 8-bit float.
]]
@native
export function encodeF8(float: number) : number
	local sign = 0
	if float < 0 then
		sign = 1
		float = -float
	end
	if float == 0 then return 0 end
	if float ~= float or float == math.huge then
		return bit32.bor(bit32.lshift(sign, 7), 0x7F)
	end
	local exponent = math.floor(math.log(float) / math.log(2))
	local mantissa = math.floor((((float / (2 ^ exponent))) - 1) * 8 + 0.5)
	if(exponent < -7) then return bit32.lshift(sign, 7) end;
	if(mantissa >= 8) then
		mantissa = 0; exponent += 1;
	end
	exponent += 7
	if(exponent > 15) then
		exponent = 15;
		mantissa = 7;
	end
	return bit32.bor(bit32.lshift(sign,7),bit32.lshift(exponent,3),mantissa)
end

--[[
	Decode a 8-bit float from the input.
	the format that encoded the number should refer to the E4M3 (exponent 4-bit, mantissa 3-bit) and as usual 1 for the sign.


	```luau
		const list = {10.124,11.255,0.365,1.234}

		for n in list do
			print(
				Extensions.decodeF8(Extensions.encodeF8(list[n]))
			)
		end

		-- Results are : 10,11,0.375,1.25
	```
	
	@returns : number
	the decoded 8-bit float.
]]

@native
export function decodeF8(b8: number) : number
	const sign = bit32.rshift(b8,7)
	const exponent = bit32.band(bit32.rshift(b8,3),f15bit)
	const mantissa = bit32.band(b8,0x7)
	if(exponent == 0 and mantissa == 0) then return 0 end;
	const value = (1 + mantissa / 8) * (2 ^ (exponent - 7))
	return if(sign == 1) then -value else value;
end

--[[
	Formats a number as a zero-padded, 4-digit, uppercase hexadecimal string.

	hex(0)     -> "0000"
	hex(10)    -> "000A"
	hex(255)   -> "00FF"
	hex(65535) -> "FFFF"

	The fixed width of 4 characters lets a reader cut addresses out of a structure string at fixed positions
	(5 characters per address plus its separator, see `hex4`).

	`address` must be a non-negative integer: a number with a fractional part makes `string.format` error.
	Above 0xFFFF the result is longer than 4 characters (it is not truncated), so such an address
	would not round-trip with a 4-character reader.
	
	@returns : string the hexadecimal representation of the address.
]]
@native
export function hex(address: number) : string return string.format("%04X",address) end

--[[
	Converts the byte (character code) of an uppercase hexadecimal digit to its value.

	hexDigit(string.byte("0")) -> 0
	hexDigit(string.byte("9")) -> 9
	hexDigit(string.byte("A")) -> 10
	hexDigit(string.byte("F")) -> 15

	It is the reverse of one digit written by `hex`, which only produces "0-9" and "A-F".
	A branch on `b <= 57` ("9") is enough: the digits "0-9" start at 48, the letters "A-F" start at 65.

	There is no validation, to keep it fast (it is meant for a loop over a structure string):
	- lowercase letters are NOT supported: hexDigit(string.byte("a")) gives 42, not 10;
	- any other byte gives a meaningless number (":" gives 3, "G" gives 16).
	Check or uppercase the input first if it does not come from `hex`.
	
	@returns : number the value of the hexadecimal digit.
]]
export function hexDigit(b: number) : number return (b <= 57) and b - 48 or b - 55 end

--[[
	Reads 4 hexadecimal characters of a string and returns the number they write.
	It is the reverse of `hex`: hex4(hex(n),1) == n for 0 <= n <= 0xFFFF.

	hex4("0000",1)      -> 0
	hex4("00FF",1)      -> 255
	hex4("FFFF",1)      -> 65535
	hex4("0A00=U8",1)   -> 2560   (only the 4 characters from `i` are read)
	hex4("@1A01",2)     -> 6657   (`i` is 1-based, so 2 skips the "@" of a pointer)

	Parameters:
	- s : the string that holds the address (a structure string for example).
	- i : position of the first of the 4 characters (1-based).

	The 4 bytes are fetched with a single `string.byte` call, then combined digit by digit:
	((d1 * 16 + d2) * 16 + d3) * 16 + d4, which avoids `tonumber` and any substring allocation.
	It is meant to be called in a loop over a structure string.

	There is no validation, same limits as `hexDigit`:
	- uppercase digits only ("0-9", "A-F"), as written by `hex`;
	- less than 4 characters left from `i` makes `string.byte` return nil, and the call errors
	  (comparison of nil with a number);
	- a character that is not a hex digit gives a meaningless number.
	
	@returns: number
	the number written by the 4 hexadecimal characters.
]]
@native
export function hex4(s: string,i: number) : number
	const a,b,c,d = string.byte(s,i,i + 3)
	return ((hexDigit(a) * 16 + hexDigit(b)) * 16 + hexDigit(c)) * 16 + hexDigit(d)
end

@native
export function selectFloatBits(value: number,relativeTolerance: number?,absoluteTolerance: number?) : number
	const relative = relativeTolerance or 0.001
	const absolute = absoluteTolerance or 0

	if relative < 0 or relative >= math.huge or relative ~= relative then
		error("Relative tolerance must be finite and non-negative")
	end
	if absolute < 0 or absolute >= math.huge or absolute ~= absolute then
		error("Absolute tolerance must be finite and non-negative")
	end

	if value ~= value or value == math.huge or value == -math.huge then return 64 end
	if value == 0 then return if 1 / value == -math.huge then 64 else 8 end

	const magnitude = math.abs(value)
	const function acceptable(decoded: number): boolean
		if decoded ~= decoded or decoded == math.huge or decoded == -math.huge then
			return false
		end
		const difference = math.abs(value - decoded)
		return difference <= absolute or difference / magnitude <= relative
	end
	if magnitude <= 480 then
		if acceptable(decodeF8(encodeF8(value))) then
			return 8
		end
	end
	if magnitude <= 65_504 then
		const encoded = toFloat16(value)
		buffer.writeu16(floatSelectionBuffer, 0, encoded)
		if acceptable(decodeF16(floatSelectionBuffer, 0)) then
			return 16
		end
	end
	if magnitude <= 65_535.875 then
		if acceptable(decodeF24(encodeF24(value))) then
			return 24
		end
	end
	buffer.writef32(floatSelectionBuffer, 0, value)
	if acceptable(buffer.readf32(floatSelectionBuffer, 0)) then
		return 32
	end
	return 64
end

@native
export function kindOf<T>(value: any) : T
	local t = type(value)
	if t == "userdata" then t = typeof(value) end
	if t == "number" then
		if value ~= value or value == math.huge or value == -math.huge then return "F64" :: T end
		if value == 0 and 1 / value == -math.huge then return "F64" :: T end
		if value % 1 ~= 0 or value < -(2^53) or value >= 2^54 then
			return ("F" .. selectFloatBits(value)) :: T
		end
		const data = Utilities.getEquivalentBytesInfoFromNumber(value, true)
		const bits = if data.bits > 54 then 54 else data.bits
		if data.isUnsigned then
			return ("U" .. bits) :: T
		end
		return ("I" .. bits) :: T
	elseif t == "boolean" then return "Bool1" :: T;
	elseif t == "string" then
		assert(#value <= 65_535, "string too long (max 65_535 bytes)")
		return {Type = "String",Length = #value} :: T;
	elseif t == "table" then
		const result = MAPPED_TYPES.table(value) :: any
		if const resultType = result.Type then
			interceptKindOfElement(value,result)
		end
		return result :: T
	elseif const mappedType = MAPPED_TYPES[t] then
		return mappedType :: T
	end
	return t :: T
end

@native function interceptKindOfElement(src: {[any]: any} | {any},dest : TypeHelper.BitstreamTableType) : ()
	if dest.Type == "Array" then
		for i = 1,#src do
			(dest.Types :: any)[i] = kindOf(src[i])
		end
	elseif dest.Type == "Struct" then
		for name,value in pairs(src) do
			(dest.Fields :: any)[name] = kindOf(value)
		end
	end
end


--[[
	Returns the content of a buffer as a string of hexadecimal bytes separated by a space.
	Debug helper: it prints what `encode` wrote, byte by byte.

	dump(buffer containing {10, 15})  -> "0A 0F"
	dump(buffer containing {0, 255})  -> "00 FF"
	dump(buffer.create(0))            -> ""   (an empty buffer gives an empty string)

	Each byte is written as 2 uppercase digits (so it is the same format as `hex`, but on 8 bits),
	in the order of the buffer: the first byte (offset 0) comes first.

	It reads the whole buffer with `buffer.readu8`, so it never errors on a valid buffer, whatever its content.
	It allocates one string per byte: use it to inspect a result, not in a hot path.
	For a large buffer, the output is as long as 3 times its size.
	
	@returns: string
	the hexadecimal representation of the buffer.
]]
@native
export function dump(b: buffer) : string
	const bytes: {string} = {}
	for i = 0, buffer.len(b) - 1 do
		table.insert(bytes,string.format("%02X",buffer.readu8(b,i)))
	end
	return table.concat(bytes," ")
end

--[[
	Compares two values recursively. Test helper: checks that `decode(encode(x))` gives back `x`.

	deepEqual(1,1)                    -> true
	deepEqual({1,{2,3}},{1,{2,3}})    -> true
	deepEqual({1,{2,3}},{1,{2,4}})    -> false
	deepEqual({1,2},{1,2,3})          -> false   (different lengths)
	deepEqual(1,"1")                  -> false   (no coercion)

	- Two values that are not both tables are compared with `==`.
	- Two tables are equal when they have the same length (`#`) and their elements, from 1 to `#`, are equal
	  (recursively). Tables are compared by content, never by reference.

	LIMITATION: only the array part is compared. The keys that are not 1..#t are ignored, so two structs
	(dictionaries) always look equal: deepEqual({Health = 1},{Health = 2}) -> true, because #a == #b == 0.
	Use it for arrays only.

	Other limits:
	- `NaN` is never equal to itself (`NaN == NaN` is false).
	- A table that contains itself makes it recurse forever.
	
	@returns: boolean
]]
export function deepEqual(a: any,b: any) : boolean
	if type(a) ~= "table" or type(b) ~= "table" then return a == b end;
	if(#a ~= #b) then return false end;
		for i = 1,#a do
		if not deepEqual(a[i],b[i]) then return false end;
	end
	return true
end