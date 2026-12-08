--!strict
const TypeHelper = require("./TypeHelper")
const Enumeration = require("./Enumeration")
const Utilities = require("./Utilities")

const ROBLOX_TYPES = {
	["Enum"] = "EnumItem",
	["PrefixedString"] = "string",["String"] = "string",
	["Color3F32"] = "Color3",["Color3F64"] = "Color3",["Color3F24"] = "Color3",
	["RectFloat32"] = "Rect",["RectFloat24"] = "Rect",
	["CFrameF24"] = "CFrame",["CFrameF32"] = "CFrameF32",["CFrameF64"] = "CFrameF64",["CFrameQuantized"] = "CFrameQuantized",["CFrameQuaternion"] = "CFrame",
	["Vector3float24"] = "Vector3",["Vector3float32"] = "Vector3",["Vector3int16"] = "Vector3",["Vector3uint16"] = "Vector3",
	["Vector2float24"] = "Vector2",["Vector2float32"] = "Vector2",["Vector2int16"] = "Vector2",["Vector2uint16"] = "Vector3",
	["Region3CFrameF24"] = "Region3",["Region3CFrameF32"] = "Region3",["Region3Quantized"] = "Region3",["Region3Quaternion"] = "Region3",
	["NumberRangeF16"] = "NumberRange",["NumberRangeF24"] = "NumberRange",["NumberRangeF64"] = "NumberRange"
}

-- Fixed numbers (used for big-endian manual packing etc..)
const fNaN = 0x7E00 -- 32_256 (used for NaN in float16)
const fInfinity = 0x7C00 -- 31_744 (used for infinity in float16)
const fSubNormal = 0x3FF -- 1023 (used for subnormals in float16)
const f31bit = 0x1F -- 31 (used for 31 bit fixed numbers)
const f15bit = 0xF -- 15 (used for 15 bit fixed numbers)
const f10bit = 0x0A -- 10 (used for the exponent in f16)
const f24_exp_bits = 5 -- 5 (used for 24 bit fp fixed numbers)
const f24_mant_bits = 18 -- 18 (used for 24 bit fp fixed numbers)

--[[
	@function floatToBits
	
	@param : number -- The number to convert.
	
	@returns : number -- The number converted to bits.
	
	Convert a float to its unsigned 32-bit representation.
]]
@native
export function floatToBits(n) : number
	return string.unpack(">I4",string.pack(">f",n)) :: number
end

--[[
	@function bitsToFloat
	
	@param bits : number -- The number in bits to convert.
	@returns : number -- The number converted to float.
	
	Convert a 32-bit unsigned integer to a float.
]]
@native
export function bitsToFloat(bits) : number
	return string.unpack(">f",string.pack(">I4",bits)) :: number
end

--[[
	@function axisAngleToQuaternion
	
	@param axis : vector
	@param angle : number
	
	@returns {X : number, Y : number, Z : number, W : number} -- Quaternion
	Converts an axis-angle representation to a quaternion.
]]
@native
export function axisAngleToQuaterion(axis : Vector3,angle : number) : TypeHelper.Quaternion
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
	@function quaternionToCFrame
	
	@param pos : Vector3
	@param quaternion : {X : number, Y : number, Z : number, W : number}
	
	@returns : CFrame
	Converts a quaternion to a CFrame with the given position.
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
	@function toFloat16

	@param value : number
	The float32 value to convert.

	@returns Tuple(
		uint16: number,
		sign: number,
		mantissa: number,
		exponent: number
	)

	Returns the IEEE 754 half-precision floating-point representation.

	- uint16: The encoded 16-bit unsigned integer value.
	- sign: The sign bit (0 = positive, 1 = negative).
	- mantissa: The 10-bit mantissa field.
	- exponent: The 5-bit exponent field.
]]
@native
export function toFloat16(value : number) : (number,number,number,number)
	local sign,mantissa,exponent = 0,0,0
	if(value < 0) then
		sign = 1; value = -value
	elseif (value ~= value) then exponent = 31; mantissa = 512;
	elseif (value == math.huge) then exponent = 31;
	elseif (value == 0) then return 0,sign,0,0;
	elseif (value < (2 ^ -14)) then
		mantissa = math.floor(value * (2 ^ 24) + 0.5)
		if(exponent >= 1024) then exponent = 1; mantissa = 0 end;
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
	@function decodeF16
	
	@param buff : buffer
	The buffer containing the 16-bit float.
	@param offset : number
	The offset to start reading from.
	
	@returns : number
	Decodes a 16-bit IEEE 754 half-precision floating-point value from the buffer at the specified offset.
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
			const value = mantissa * 2 ^ 24;
			return if(sign == 0) then value else -value;
		end
	elseif(exponent == 31) then
		if(mantissa == 0) then
			return if(sign == 0) then math.huge else -math.huge;
		else
			return fNaN;
		end
	end
	const value = (1 + mantissa / 1024) * (2 ^ (exponent - f15bit))
	return if(sign == 0) then value else -value;
end

@native
export function searchEnumTypeIdentifier<EnumItem>(typeIdentifier : number) : EnumItem
	return Enumeration.fromValue(typeIdentifier)
end

export function bitstreamTypesToLiteralTypes(typeName) : string
	if const rbxlType = ROBLOX_TYPES[typeName] then
		return rbxlType
	end
	const symbol = string.sub(typeName,1,1)
	const isOnly3Letters = (#typeName == 3)
	if (symbol == "U" or symbol == "I" or symbol == "F") and isOnly3Letters then
		return "number"
	elseif symbol == "B" then
		return "boolean"
	end
	return typeName
end


@native
export function encodeF24(float : number) : number
	local sign = 0
	if(float < 0) then
		sign = 1; float = -float;
	elseif (float == 0) then return 0;
	end
	const bits = floatToBits(float)
	const exponent32 = bit32.extract(bits,23,0)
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

@native
export function decodeF24(b24 : number) : number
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

@native
export function encodeF8(float : number) : number
	local sign = 0
	if(float < 0) then
		sign = 1; float = -float;
	elseif(float == 0) then return 0;
	elseif(float ~= float or float == math.huge) then return bit32.bor(bit32.lshift(sign, 7),0x7F);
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

@native
export function decodeF8(b8 : number) : number
	const sign = bit32.rshift(b8,7)
	const exponent = bit32.band(bit32.rshift(b8,3),f15bit)
	const mantissa = bit32.band(b8,0x7)
	if(exponent == 0 and mantissa == 0) then return 0 end;
	const value = (1 + mantissa / 8) * (2 ^ (exponent - 7))
	return if(sign == 1) then -value else value;
end

@native
export function hex(address: number) : string return string.format("%04X",address) end

export function hexDigit(b: number) : number return (b <= 57) and b - 48 or b - 55 end

@native
export function hex4(s: string,i: number) : number
	const a,b,c,d = string.byte(s,i,i + 3)
	return ((hexDigit(a) * 16 + hexDigit(b)) * 16 + hexDigit(c)) * 16 + hexDigit(d)
end

@native
export function kindOf(value: any) : TypeHelper.BitstreamTypeNames
	local t = type(value)
	if t == "number" then
		const data = Utilities.getEquivalentBytesInfoFromNumber(value :: number,true)
		if(data.isUnsigned) then
			return ("U"..data.bits) :: TypeHelper.BitstreamTypeNames
		elseif(value % 1 ~= 0) then
			if(data.bits < 32 and data.bits > 64) then data.bits = 32 end
			return ("F"..data.bits) :: TypeHelper.BitstreamTypeNames
		end
		return ("I"..data.bits) :: TypeHelper.BitstreamTypeNames
	elseif t == "boolean" then return "Bool1" ;
	elseif t == "string" then
		assert(#value <= 65_535, "string too long (max 65_535 bytes)")
		return "String";
	end
	-- Templates until others types are supported
	error("Could not find a valid type for "..t)
end

@native
export function dump(b: buffer) : string
	const bytes: {string} = {}
	for i = 0, buffer.len(b) - 1 do
		table.insert(bytes,string.format("%02X",buffer.readu8(b,i)))
	end
	return table.concat(bytes," ")
end

export function deepEqual(a: any,b: any) : boolean
	if type(a) ~= "table" or type(b) ~= "table" then return a == b end;
	if(#a ~= #b) then return false end;
	for i = 1,#a do
		if not deepEqual(a[i],b[i]) then return false end;
	end
	return true
end