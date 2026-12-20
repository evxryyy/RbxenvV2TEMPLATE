--!strict
--!native
--!optimize 2

const Enumeration = require("./packages/Enumeration")
const Constants = require("./packages/Constants")
const Utilities = require("./packages/Utilities")
const Extensions = require("./packages/Extensions")

const decodef8 = Extensions.decodeF8
const decodef16 = Extensions.decodeF16
const decodef24 = Extensions.decodeF24
const quaternionToCFrame = Extensions.quaternionToCFrame

const PAYLOAD_LIST = Constants.REQUIRED_BYTES

const ensureReadable = Utilities.ensureReadable

export local enabledSafeMode = true
export const OUT_OF_BOUNDS_ERROR = "Reached the end of the buffer while reading %d bytes (current position: %d, buffer size: %d)"

const customReaders = {
	readi24 = function(b: buffer,offset: number) : number
		local value = bit32.bor(
			bit32.lshift(buffer.readu8(b,offset),16),
			bit32.lshift(buffer.readu8(b,offset + 1),8),
			buffer.readu8(b,offset + 2)
		)
		if value >= 8_388_608 then value -= 16_777_216 end
		return value
	end,
	readi40 = function(b: buffer,offset: number) : number
		local value = buffer.readu8(b,offset) * 4_294_967_296 +
		buffer.readu8(b,offset + 1) * 16_777_216 +
		buffer.readu8(b,offset + 2) * 65_536 +
		buffer.readu8(b,offset + 3) * 256 +
		buffer.readu8(b,offset + 4)
		if value >= 549_755_813_888 then value -= 1_099_511_627_776 end
		return value
	end,
	readi48 = function(b: buffer,offset: number) : number
		local value = buffer.readu8(b,offset) * 1_099_511_627_776 +
		buffer.readu8(b,offset + 1) * 4_294_967_296 +
		buffer.readu8(b,offset + 2) * 16_777_216 +
		buffer.readu8(b,offset + 3) * 65_536 +
		buffer.readu8(b,offset + 4) * 256 +
		buffer.readu8(b,offset + 5)
		if value >= 140_737_488_355_328 then value -= 281_474_976_710_656 end
		return value
	end,
	readi54 = function(b: buffer,offset: number) : number
		local value = bit32.band(buffer.readu8(b,offset)) * 281_474_976_710_656 +
		buffer.readu8(b,offset + 1) * 1_099_511_627_776 +
		buffer.readu8(b,offset + 2) * 4_294_967_296 +
		buffer.readu8(b,offset + 3) * 16_777_216 +
		buffer.readu8(b,offset + 4) * 65_536 +
		buffer.readu8(b,offset + 5) * 256 +
		buffer.readu8(b,offset + 6)
		if value >= 9_007_199_254_740_992 then value -= 18_014_398_509_481_984 end
		return value
	end,
	readu24 = function(b: buffer,offset: number) : number
		return bit32.bor(
			bit32.lshift(buffer.readu8(b,offset),16),
			bit32.lshift(buffer.readu8(b,offset + 1),8),
			buffer.readu8(b,offset + 2)
		)
	end,
	readu40 = function(b: buffer,offset: number) : number
		return buffer.readu8(b,offset) * 4_294_967_296 +
		buffer.readu8(b,offset + 1) * 16_777_216 +
		buffer.readu8(b,offset + 2) * 65_536 +
		buffer.readu8(b,offset + 3) * 256 +
		buffer.readu8(b,offset + 4)
	end,
	readu48 = function(b: buffer,offset: number) : number
		return buffer.readu8(b,offset) * 1_099_511_627_776 +
		buffer.readu8(b,offset + 1) * 4_294_967_296 +
		buffer.readu8(b,offset + 2) * 16_777_216 +
		buffer.readu8(b,offset + 3) * 65_536 +
		buffer.readu8(b,offset + 4) * 256 +
		buffer.readu8(b,offset + 5)
	end,
	readu54 = function(b: buffer,offset: number) : number
		return buffer.readu8(b,offset) * 281_474_976_710_656 +
		buffer.readu8(b,offset + 1) * 1_099_511_627_776 +
		buffer.readu8(b,offset + 2) * 4_294_967_296 +
		buffer.readu8(b,offset + 3) * 16_777_216 +
		buffer.readu8(b,offset + 4) * 65_536 +
		buffer.readu8(b,offset + 5) * 256 +
		buffer.readu8(b,offset + 6)
	end,
	readf8 = function(b: buffer,offset: number) : number
		return decodef8(buffer.readu8(b,offset))
	end,
	readf16 = function(b: buffer,offset: number) : number
		return decodef16(b,offset)
	end,
	readf24 = function(b: buffer,offset: number) : number
		return decodef24(
			bit32.bor(
				bit32.lshift(buffer.readu8(b,offset),16),
				bit32.lshift(buffer.readu8(b,offset + 1),8),
				buffer.readu8(b,offset + 2)
			)
		)
	end,
}

export function readi8(b: buffer,offset: number) : number
	if enabledSafeMode then
		assert(ensureReadable(b,offset,PAYLOAD_LIST.I8),OUT_OF_BOUNDS_ERROR:format(PAYLOAD_LIST.I8,offset,buffer.len(b)))
	end
	return buffer.readi8(b,offset)
end

export function readi16(b: buffer,offset: number) : number
	if enabledSafeMode then
		assert(ensureReadable(b,offset,PAYLOAD_LIST.I16),OUT_OF_BOUNDS_ERROR:format(PAYLOAD_LIST.I16,offset,buffer.len(b)))
	end
	return buffer.readi16(b,offset)
end

export function readi24(b: buffer,offset: number) : number
	if enabledSafeMode then
		assert(ensureReadable(b,offset,PAYLOAD_LIST.I24),OUT_OF_BOUNDS_ERROR:format(PAYLOAD_LIST.I24,offset,buffer.len(b)))
	end
	return customReaders.readi24(b,offset)
end

export function readi32(b: buffer,offset: number) : number
	if enabledSafeMode then
		assert(ensureReadable(b,offset,PAYLOAD_LIST.I32),OUT_OF_BOUNDS_ERROR:format(PAYLOAD_LIST.I32,offset,buffer.len(b)))
	end
	return buffer.readi32(b,offset)
end

export function readi40(b: buffer,offset: number) : number
	if enabledSafeMode then
		assert(ensureReadable(b,offset,PAYLOAD_LIST.I40),OUT_OF_BOUNDS_ERROR:format(PAYLOAD_LIST.I40,offset,buffer.len(b)))
	end
	return customReaders.readi40(b,offset)
end

export function readi48(b: buffer,offset: number) : number
	if enabledSafeMode then
		assert(ensureReadable(b,offset,PAYLOAD_LIST.I48),OUT_OF_BOUNDS_ERROR:format(PAYLOAD_LIST.I48,offset,buffer.len(b)))
	end
	return customReaders.readi48(b,offset)
end

export function readi54(b: buffer,offset: number) : number
	if enabledSafeMode then
		assert(ensureReadable(b,offset,PAYLOAD_LIST.I54),OUT_OF_BOUNDS_ERROR:format(PAYLOAD_LIST.I54,offset,buffer.len(b)))
	end
	return customReaders.readi54(b,offset)
end

export function readu1(b: buffer,offset: number) : number
	if enabledSafeMode then
		assert(ensureReadable(b,offset,PAYLOAD_LIST.U1),OUT_OF_BOUNDS_ERROR:format(PAYLOAD_LIST.U1,offset,buffer.len(b)))
	end
	return buffer.readbits(b,offset * 8,1)
end

export function readu8(b: buffer,offset: number) : number
	if enabledSafeMode then
		assert(ensureReadable(b,offset,PAYLOAD_LIST.U8),OUT_OF_BOUNDS_ERROR:format(PAYLOAD_LIST.U8,offset,buffer.len(b)))
	end
	return buffer.readu8(b,offset)
end

export function readu16(b: buffer,offset: number) : number
	if enabledSafeMode then
		assert(ensureReadable(b,offset,PAYLOAD_LIST.U16),OUT_OF_BOUNDS_ERROR:format(PAYLOAD_LIST.U16,offset,buffer.len(b)))
	end
	return buffer.readu16(b,offset)
end

export function readu24(b: buffer,offset: number) : number
	if enabledSafeMode then
		assert(ensureReadable(b,offset,PAYLOAD_LIST.U24),OUT_OF_BOUNDS_ERROR:format(PAYLOAD_LIST.U24,offset,buffer.len(b)))
	end
	return customReaders.readu24(b,offset)
end

export function readu32(b: buffer,offset: number) : number
	if enabledSafeMode then
		assert(ensureReadable(b,offset,PAYLOAD_LIST.U32),OUT_OF_BOUNDS_ERROR:format(PAYLOAD_LIST.U32,offset,buffer.len(b)))
	end
	return buffer.readu32(b,offset)
end

export function readu40(b: buffer,offset: number) : number
	if enabledSafeMode then
		assert(ensureReadable(b,offset,PAYLOAD_LIST.U40),OUT_OF_BOUNDS_ERROR:format(PAYLOAD_LIST.U40,offset,buffer.len(b)))
	end
	return customReaders.readu40(b,offset)
end

export function readu48(b: buffer,offset: number) : number
	if enabledSafeMode then
		assert(ensureReadable(b,offset,PAYLOAD_LIST.U48),OUT_OF_BOUNDS_ERROR:format(PAYLOAD_LIST.U48,offset,buffer.len(b)))
	end
	return customReaders.readu48(b,offset)
end

export function readu54(b: buffer,offset: number) : number
	if enabledSafeMode then
		assert(ensureReadable(b,offset,PAYLOAD_LIST.U54),OUT_OF_BOUNDS_ERROR:format(PAYLOAD_LIST.U54,offset,buffer.len(b)))
	end
	return customReaders.readu54(b,offset)
end

const READ_UINT_BY_BITS: {[number]: (b: buffer, offset: number) -> number} = table.freeze({
	[1] = readu1,
	[8] = readu8,
	[16] = readu16,
	[24] = readu24,
	[32] = readu32,
	[40] = readu40,
	[48] = readu48,
	[54] = readu54,
})

export function readf8(b: buffer,offset: number) : number
	if enabledSafeMode then
		assert(ensureReadable(b,offset,PAYLOAD_LIST.F8),OUT_OF_BOUNDS_ERROR:format(PAYLOAD_LIST.F8,offset,buffer.len(b)))
	end
	return customReaders.readf8(b,offset)
end

export function readf16(b: buffer,offset: number) : number
	if enabledSafeMode then
		assert(ensureReadable(b,offset,PAYLOAD_LIST.F16),OUT_OF_BOUNDS_ERROR:format(PAYLOAD_LIST.F16,offset,buffer.len(b)))
	end
	return customReaders.readf16(b,offset)
end

export function readf24(b: buffer,offset: number) : number
	if enabledSafeMode then
		assert(ensureReadable(b,offset,PAYLOAD_LIST.F24),OUT_OF_BOUNDS_ERROR:format(PAYLOAD_LIST.F24,offset,buffer.len(b)))
	end
	return customReaders.readf24(b,offset)
end

export function readf32(b: buffer,offset: number) : number
	if enabledSafeMode then
		assert(ensureReadable(b,offset,PAYLOAD_LIST.F32),OUT_OF_BOUNDS_ERROR:format(PAYLOAD_LIST.F32,offset,buffer.len(b)))
	end
	return buffer.readf32(b,offset)
end

export function readf64(b: buffer,offset: number) : number
	if enabledSafeMode then
		assert(ensureReadable(b,offset,PAYLOAD_LIST.F64),OUT_OF_BOUNDS_ERROR:format(PAYLOAD_LIST.F64,offset,buffer.len(b)))
	end
	return buffer.readf64(b,offset)
end

export function readstring(b: buffer,offset: number,length: number) : string
	if enabledSafeMode then
		assert(ensureReadable(b,offset,length),OUT_OF_BOUNDS_ERROR:format(length,offset,buffer.len(b)))
	end
	return buffer.readstring(b,offset,length)
end

export function readprefixedstring(b: buffer,offset: number) : string
	const enum = Enumeration.fromValue(readu8(b,offset))
	const bits = tonumber(string.sub(enum,2)) :: number
	const length = READ_UINT_BY_BITS[bits](b,offset + 1)
	offset += (1 + (PAYLOAD_LIST :: {[string]: number})[enum]);
	if enabledSafeMode then
		assert(ensureReadable(b,offset,length),OUT_OF_BOUNDS_ERROR:format(length,offset,buffer.len(b)))
	end
	return buffer.readstring(b,offset,length)
end

export function readbool1(b: buffer,offset: number) : boolean
	if enabledSafeMode then
		assert(ensureReadable(b,offset,PAYLOAD_LIST.Bool1),OUT_OF_BOUNDS_ERROR:format(PAYLOAD_LIST.Bool1,offset,buffer.len(b)))
	end
	return buffer.readbits(b,offset * 8,1) == 1
end

type bool8Like = {value: {boolean},majority : boolean}

export function readbool8(b: buffer,offset: number) : bool8Like
	const booleans = {}
	local tcount,fcount = 0,0
	if enabledSafeMode then
		assert(ensureReadable(b,offset,PAYLOAD_LIST.Bool8),OUT_OF_BOUNDS_ERROR:format(PAYLOAD_LIST.Bool8,offset,buffer.len(b)))
	end
	for i = 1,8 do
		const value = buffer.readbits(b,offset * 8 + i - 1,1) == 1
		if value then tcount += 1 else fcount += 1 end
		booleans[i] = value
	end
	return {value = booleans,majority = tcount > fcount}
end

type readvectorfunc = (b: buffer,offset: number) -> vector

const readvectorf32x2 : readvectorfunc = (buffer :: any).readvectorf32x2 or function(b: buffer,offset: number)
	return vector.create(buffer.readf32(b,offset),buffer.readf32(b,offset + 4))
end

const readvectorf32x3 : readvectorfunc = (buffer :: any).readvectorf32x3 or function(b: buffer,offset: number)
	return vector.create(buffer.readf32(b,offset),buffer.readf32(b,offset + 4),buffer.readf32(b,offset + 8))
end

export function readvector2float24(b: buffer,offset: number) : Vector2
	if enabledSafeMode then
		assert(ensureReadable(b,offset,PAYLOAD_LIST.Vector2float24),OUT_OF_BOUNDS_ERROR:format(PAYLOAD_LIST.Vector2float24,offset,buffer.len(b)))
	end
	return Vector2.new(customReaders.readf24(b,offset),customReaders.readf24(b,offset + 3))
end

export function readvector2float32(b: buffer,offset: number) : Vector2
	if enabledSafeMode then
		assert(ensureReadable(b,offset,PAYLOAD_LIST.Vector2float32),OUT_OF_BOUNDS_ERROR:format(PAYLOAD_LIST.Vector2float32,offset,buffer.len(b)))
	end
	const vect = readvectorf32x2(b,offset)
	return Vector2.new(vect.x,vect.y)
end

export function readvector2int16(b: buffer,offset: number) : Vector2int16
	if enabledSafeMode then
		assert(ensureReadable(b,offset,PAYLOAD_LIST.Vector2int16),OUT_OF_BOUNDS_ERROR:format(PAYLOAD_LIST.Vector2int16,offset,buffer.len(b)))
	end
	return Vector2int16.new(buffer.readi16(b,offset),buffer.readi16(b,offset + 2))
end

export function readvector2uint16(b: buffer,offset: number) : Vector2
	if enabledSafeMode then
		assert(ensureReadable(b,offset,PAYLOAD_LIST.Vector2uint16),OUT_OF_BOUNDS_ERROR:format(PAYLOAD_LIST.Vector2uint16,offset,buffer.len(b)))
	end
	return Vector2.new(buffer.readu16(b,offset),buffer.readu16(b,offset + 2))
end

export function readvector2(b: buffer,offset: number) : Vector2
	if enabledSafeMode then
		assert(ensureReadable(b,offset,PAYLOAD_LIST.Vector2),OUT_OF_BOUNDS_ERROR:format(PAYLOAD_LIST.Vector2,offset,buffer.len(b)))
	end
	return Vector2.new(buffer.readf64(b,offset),buffer.readf64(b,offset + 8))
end

export function readvector3float24(b: buffer,offset: number) : Vector3
	if enabledSafeMode then
		assert(ensureReadable(b,offset,PAYLOAD_LIST.Vector3float24),OUT_OF_BOUNDS_ERROR:format(PAYLOAD_LIST.Vector3float24,offset,buffer.len(b)))
	end
	return Vector3.new(customReaders.readf24(b,offset),customReaders.readf24(b,offset + 3),customReaders.readf24(b,offset + 6))
end

export function readvector3float32(b: buffer,offset: number) : Vector3
	if enabledSafeMode then
		assert(ensureReadable(b,offset,PAYLOAD_LIST.Vector3float32),OUT_OF_BOUNDS_ERROR:format(PAYLOAD_LIST.Vector3float32,offset,buffer.len(b)))
	end
	const vect = readvectorf32x3(b,offset)
	return Vector3.new(vect.x,vect.y,vect.z)
end

export function readvector3int16(b: buffer,offset: number) : Vector3int16
	if enabledSafeMode then
		assert(ensureReadable(b,offset,PAYLOAD_LIST.Vector3int16),OUT_OF_BOUNDS_ERROR:format(PAYLOAD_LIST.Vector3int16,offset,buffer.len(b)))
	end
	return Vector3int16.new(buffer.readi16(b,offset),buffer.readi16(b,offset + 2),buffer.readi16(b,offset + 4))
end

export function readvector3uint16(b: buffer,offset: number) : Vector3
	if enabledSafeMode then
		assert(ensureReadable(b,offset,PAYLOAD_LIST.Vector3uint16),OUT_OF_BOUNDS_ERROR:format(PAYLOAD_LIST.Vector3uint16,offset,buffer.len(b)))
	end
	return Vector3.new(buffer.readu16(b,offset),buffer.readu16(b,offset + 2),buffer.readu16(b,offset + 4))
end

export function readvector3(b: buffer,offset: number) : Vector3
	if enabledSafeMode then
		assert(ensureReadable(b,offset,PAYLOAD_LIST.Vector3),OUT_OF_BOUNDS_ERROR:format(PAYLOAD_LIST.Vector3,offset,buffer.len(b)))
	end
	return Vector3.new(buffer.readf64(b,offset),buffer.readf64(b,offset + 8),buffer.readf64(b,offset + 16))
end

export function readcframequaternion(b: buffer,offset: number) : CFrame
	if enabledSafeMode then
		assert(ensureReadable(b,offset,PAYLOAD_LIST.CFrameQuaternion),OUT_OF_BOUNDS_ERROR:format(PAYLOAD_LIST.CFrameQuaternion,offset,buffer.len(b)))
	end
	const pos = readvectorf32x3(b,offset)
	const quaternion,w = readvectorf32x3(b,offset + 12),buffer.readf32(b,offset + 24)
	return quaternionToCFrame(
		Vector3.new(pos.x,pos.y,pos.z),
		{x = quaternion.x,y = quaternion.y,z = quaternion.z,w = w}
	)
end

export function readcframef24(b: buffer,offset: number) : CFrame
	if enabledSafeMode then
		assert(ensureReadable(b,offset,PAYLOAD_LIST.CFrameF24),OUT_OF_BOUNDS_ERROR:format(PAYLOAD_LIST.CFrameF24,offset,buffer.len(b)))
	end
	const pos = Vector3.new(customReaders.readf24(b,offset),customReaders.readf24(b,offset + 3),customReaders.readf24(b,offset + 6))
	const rx,ry,rz = customReaders.readf24(b,offset + 9),customReaders.readf24(b,offset + 12),customReaders.readf24(b,offset + 15)
	return CFrame.Angles(rx,ry,rz) + pos
end

export function readcframef32(b: buffer,offset: number) : CFrame
	if enabledSafeMode then
		assert(ensureReadable(b,offset,PAYLOAD_LIST.CFrameF32),OUT_OF_BOUNDS_ERROR:format(PAYLOAD_LIST.CFrameF32,offset,buffer.len(b)))
	end
	const pos = readvectorf32x3(b,offset)
	const rot = readvectorf32x3(b,offset + 12)
	return CFrame.Angles(rot.x,rot.y,rot.z) + Vector3.new(pos.x,pos.y,pos.z)
end

export function readcframequantized(b: buffer,offset: number) : CFrame
	if enabledSafeMode then
		assert(ensureReadable(b,offset,PAYLOAD_LIST.CFrameQuantized),OUT_OF_BOUNDS_ERROR:format(PAYLOAD_LIST.CFrameQuantized,offset,buffer.len(b)))
	end
	return CFrame.new(
		buffer.readi16(b,offset) / 1_000,
		buffer.readi16(b,offset + 2) / 1_000,
		buffer.readi16(b,offset + 4) / 1_000
	) * CFrame.fromEulerAnglesXYZ(
		buffer.readi16(b,offset + 6) / 10_430.38,
		buffer.readi16(b,offset + 8) / 10_430.38,
		buffer.readi16(b,offset + 10) / 10_430.38
	)
end

export function readcframef64(b: buffer,offset: number) : CFrame
	if enabledSafeMode then
		assert(ensureReadable(b,offset,PAYLOAD_LIST.CFrameF64),OUT_OF_BOUNDS_ERROR:format(PAYLOAD_LIST.CFrameF64,offset,buffer.len(b)))
	end
	const pos = Vector3.new(buffer.readf64(b,offset),buffer.readf64(b,offset + 8),buffer.readf64(b,offset + 16))
	const rx,ry,rz = buffer.readf64(b,offset + 24),buffer.readf64(b,offset + 32),buffer.readf64(b,offset + 40)
	return CFrame.Angles(rx,ry,rz) + pos
end

export function readudim(b: buffer,offset: number) : UDim
	if enabledSafeMode then
		assert(ensureReadable(b,offset,PAYLOAD_LIST.UDim),OUT_OF_BOUNDS_ERROR:format(PAYLOAD_LIST.UDim,offset,buffer.len(b)))
	end
	return UDim.new(buffer.readf32(b,offset),buffer.readi32(b,offset + 4))
end

export function readudim2(b: buffer,offset: number) : UDim2
	if enabledSafeMode then
		assert(ensureReadable(b,offset,PAYLOAD_LIST.UDim2),OUT_OF_BOUNDS_ERROR:format(PAYLOAD_LIST.UDim2,offset,buffer.len(b)))
	end
	return UDim2.new(buffer.readf32(b,offset),buffer.readi32(b,offset + 4),buffer.readf32(b,offset + 8),buffer.readi32(b,offset + 12))
end

export function readcolor3(b: buffer,offset: number) : Color3
	if enabledSafeMode then
		assert(ensureReadable(b,offset,PAYLOAD_LIST.Color3),OUT_OF_BOUNDS_ERROR:format(PAYLOAD_LIST.Color3,offset,buffer.len(b)))
	end
	return Color3.fromRGB(buffer.readu8(b,offset)/255,buffer.readu8(b,offset + 1)/255,buffer.readu8(b,offset + 2)/255)
end

export function readrectfloat24(b: buffer,offset: number) : Rect
	if enabledSafeMode then
		assert(ensureReadable(b,offset,PAYLOAD_LIST.RectFloat24),OUT_OF_BOUNDS_ERROR:format(PAYLOAD_LIST.RectFloat24,offset,buffer.len(b)))
	end
	return Rect.new(
		customReaders.readf24(b,offset),
		customReaders.readf24(b,offset + 3),
		customReaders.readf24(b,offset + 6),
		customReaders.readf24(b,offset + 9)
	)
end

export function readrectfloat32(b: buffer,offset: number) : Rect
	if enabledSafeMode then
		assert(ensureReadable(b,offset,PAYLOAD_LIST.RectFloat32),OUT_OF_BOUNDS_ERROR:format(PAYLOAD_LIST.RectFloat32,offset,buffer.len(b)))
	end
	const min,max = readvectorf32x2(b,offset),readvectorf32x2(b,offset + 8)
	return Rect.new(min.x,min.y,max.x,max.y)
end

export function readrect(b: buffer,offset: number) : Rect
	if enabledSafeMode then
		assert(ensureReadable(b,offset,PAYLOAD_LIST.Rect),OUT_OF_BOUNDS_ERROR:format(PAYLOAD_LIST.Rect,offset,buffer.len(b)))
	end
	return Rect.new(
		buffer.readf64(b,offset),
		buffer.readf64(b,offset + 8),
		buffer.readf64(b,offset + 16),
		buffer.readf64(b,offset + 24)
	)
end

export function readregion3(b: buffer,offset: number) : Region3
	const cf = readcframef64(b,offset)
	const size = readvector3(b,offset + 48)
	return Region3.new(
		cf.Position - (size * 0.5),
		cf.Position + (size * 0.5)
	)
end

export function readregion3quaternion(b: buffer,offset: number) : Region3
	const cf = readcframequaternion(b,offset)
	const size = readvector3(b,offset + 28)
	return Region3.new(
		cf.Position - (size * 0.5),
		cf.Position + (size * 0.5)
	)
end

export function readregion3cframef24(b: buffer,offset: number) : Region3
	const cf = readcframef24(b,offset)
	const size = readvector3(b,offset + 18)
	return Region3.new(
		cf.Position - (size * 0.5),
		cf.Position + (size * 0.5)
	)
end

export function readregion3cframef32(b: buffer,offset: number) : Region3
	const cf = readcframef32(b,offset)
	const size = readvector3(b,offset + 24)
	return Region3.new(
		cf.Position - (size * 0.5),
		cf.Position + (size * 0.5)
	)
end

export function readregion3int16(b: buffer,offset: number) : Region3int16
	const min = readvector3int16(b,offset)
	const max = readvector3int16(b,offset + 6)
	return Region3int16.new(min,max)
end

export function readregion3quantized(b: buffer,offset: number) : Region3
	const cf = readcframequantized(b,offset)
	const size = readvector3(b,offset + 12)
	return Region3.new(
		cf.Position - (size * 0.5),
		cf.Position + (size * 0.5)
	)
end

export function readenum(b: buffer,offset: number) : EnumItem
	if enabledSafeMode then
		assert(ensureReadable(b,offset,PAYLOAD_LIST.Enum),OUT_OF_BOUNDS_ERROR:format(PAYLOAD_LIST.Enum,offset,buffer.len(b)))
	end
	return Constants.EnumItemList[buffer.readu16(b,offset)]
end

export function readrotationcurvekey(b: buffer,offset: number) : RotationCurveKey
	if enabledSafeMode then assert(ensureReadable(b,offset,4),OUT_OF_BOUNDS_ERROR:format(4,offset,buffer.len(b))) end
	const t,cf,enum = buffer.readf32(b,offset),readcframef64(b,offset + 4),readenum(b,offset + 52)
	const rotKey = RotationCurveKey.new(t,cf,enum :: Enum.KeyInterpolationMode)
	if enum == Enum.KeyInterpolationMode.Cubic then
		const tangents = readvector2float32(b,offset + 54)
		rotKey.LeftTangent = tangents.X
		rotKey.RightTangent = tangents.Y
	end
	return rotKey
end

export function readrotationcurvekeyquaternion(b: buffer,offset: number) : RotationCurveKey
	if enabledSafeMode then assert(ensureReadable(b,offset,4),OUT_OF_BOUNDS_ERROR:format(4,offset,buffer.len(b))) end
	const t,cf,enum = buffer.readf32(b,offset),readcframequaternion(b,offset + 4),readenum(b,offset + 32)
	const rotKey = RotationCurveKey.new(t,cf,enum :: Enum.KeyInterpolationMode)
	if enum == Enum.KeyInterpolationMode.Cubic then
		const tangents = readvector2float32(b,offset + 34)
		rotKey.LeftTangent = tangents.X
		rotKey.RightTangent = tangents.Y
	end
	return rotKey
end

export function readrotationcurvekeycframef24(b: buffer,offset: number) : RotationCurveKey
	if enabledSafeMode then assert(ensureReadable(b,offset,4),OUT_OF_BOUNDS_ERROR:format(4,offset,buffer.len(b))) end
	const t,cf,enum = buffer.readf32(b,offset),readcframef24(b,offset + 4),readenum(b,offset + 22)
	const rotKey = RotationCurveKey.new(t,cf,enum :: Enum.KeyInterpolationMode)
	if enum == Enum.KeyInterpolationMode.Cubic then
		const tangents = readvector2float32(b,offset + 24)
		rotKey.LeftTangent = tangents.X
		rotKey.RightTangent = tangents.Y
	end
	return rotKey
end

export function readrotationcurvekeycframef32(b: buffer,offset: number) : RotationCurveKey
	if enabledSafeMode then assert(ensureReadable(b,offset,4),OUT_OF_BOUNDS_ERROR:format(4,offset,buffer.len(b))) end
	const t,cf,enum = buffer.readf32(b,offset),readcframef32(b,offset + 4),readenum(b,offset + 28)
	const rotKey = RotationCurveKey.new(t,cf,enum :: Enum.KeyInterpolationMode)
	if enum == Enum.KeyInterpolationMode.Cubic then
		const tangents = readvector2float32(b,offset + 30)
		rotKey.LeftTangent = tangents.X
		rotKey.RightTangent = tangents.Y
	end
	return rotKey
end

export function readrotationcurvekeyquantized(b: buffer,offset: number) : RotationCurveKey
	if enabledSafeMode then assert(ensureReadable(b,offset,4),OUT_OF_BOUNDS_ERROR:format(4,offset,buffer.len(b))) end
	const t,cf,enum = buffer.readf32(b,offset),readcframequantized(b,offset + 4),readenum(b,offset + 16)
	const rotKey = RotationCurveKey.new(t,cf,enum :: Enum.KeyInterpolationMode)
	if enum == Enum.KeyInterpolationMode.Cubic then
		const tangents = readvector2float32(b,offset + 18)
		rotKey.LeftTangent = tangents.X
		rotKey.RightTangent = tangents.Y
	end
	return rotKey
end

export function readfloatcurvekey(b: buffer,offset: number) : FloatCurveKey
	if enabledSafeMode then assert(ensureReadable(b,offset,12),OUT_OF_BOUNDS_ERROR:format(12,offset,buffer.len(b))) end
	const t,v,enum = buffer.readf32(b,offset),buffer.readf64(b,offset + 4),readenum(b,offset + 12)
	const floatKey = FloatCurveKey.new(t,v,enum :: Enum.KeyInterpolationMode)
	if enum == Enum.KeyInterpolationMode.Cubic then
		const tangents = readvector2float32(b,offset + 14)
		floatKey.LeftTangent = tangents.X
		floatKey.RightTangent = tangents.Y
	end
	return floatKey
end

export function readfloatcurvekeyf24(b: buffer,offset: number) : FloatCurveKey
	if enabledSafeMode then assert(ensureReadable(b,offset,8),OUT_OF_BOUNDS_ERROR:format(8,offset,buffer.len(b))) end
	const t,v,enum = buffer.readf32(b,offset),customReaders.readf24(b,offset + 4),readenum(b,offset + 7)
	const floatKey = FloatCurveKey.new(t,v,enum :: Enum.KeyInterpolationMode)
	if enum == Enum.KeyInterpolationMode.Cubic then
		const tangents = readvector2float32(b,offset + 9)
		floatKey.LeftTangent = tangents.X
		floatKey.RightTangent = tangents.Y
	end
	return floatKey
end

export function readfloatcurvekeyf32(b: buffer,offset: number) : FloatCurveKey
	if enabledSafeMode then assert(ensureReadable(b,offset,8),OUT_OF_BOUNDS_ERROR:format(8,offset,buffer.len(b))) end
	-- data.x = Time,data.y = Value
	const data,enum = readvectorf32x2(b,offset),readenum(b,offset + 8)
	const floatKey = FloatCurveKey.new(data.x,data.y,enum :: Enum.KeyInterpolationMode)
	if enum == Enum.KeyInterpolationMode.Cubic then
		const tangents = readvector2float32(b,offset + 14)
		floatKey.LeftTangent = tangents.X
		floatKey.RightTangent = tangents.Y
	end
	return floatKey
end

export function readfloatcurvekeyf16(b: buffer,offset: number) : FloatCurveKey
	if enabledSafeMode then assert(ensureReadable(b,offset,8),OUT_OF_BOUNDS_ERROR:format(8,offset,buffer.len(b))) end
	const t,v,enum = buffer.readf32(b,offset),customReaders.readf16(b,offset + 4),readenum(b,offset + 6)
	const floatKey = FloatCurveKey.new(t,v,enum :: Enum.KeyInterpolationMode)
	if enum == Enum.KeyInterpolationMode.Cubic then
		const tangents = readvector2float32(b,offset + 8)
		floatKey.LeftTangent = tangents.X
		floatKey.RightTangent = tangents.Y
	end
	return floatKey
end

export function readcolorsequence(b: buffer,offset: number) : ColorSequence
	if enabledSafeMode then assert(ensureReadable(b,offset,1),OUT_OF_BOUNDS_ERROR:format(1,offset,buffer.len(b))) end
	const count = buffer.readu8(b,offset); offset += 1;
	const keypoints = table.create(count) :: {ColorSequenceKeypoint}
	for i = 1,count do
		if enabledSafeMode then assert(ensureReadable(b,offset,4),OUT_OF_BOUNDS_ERROR:format(4,offset,buffer.len(b))) end
		table.insert(keypoints,ColorSequenceKeypoint.new(buffer.readf32(b,offset),readcolor3(b,offset + 4)))
		offset += 7
	end
	return ColorSequence.new(keypoints)
end

export function readnumberrange(b: buffer,offset: number) : NumberRange
	if enabledSafeMode then
		assert(ensureReadable(b,offset,PAYLOAD_LIST.NumberRange),OUT_OF_BOUNDS_ERROR:format(PAYLOAD_LIST.NumberRange,offset,buffer.len(b)))
	end
	-- data.x = Min,data.y = Max
	const data = readvectorf32x2(b,offset)
	return NumberRange.new(data.x,data.y)
end

export function readnumberrangef16(b: buffer,offset: number) : NumberRange
	if enabledSafeMode then
		assert(ensureReadable(b,offset,PAYLOAD_LIST.NumberRangeF16),OUT_OF_BOUNDS_ERROR:format(PAYLOAD_LIST.NumberRangeF16,offset,buffer.len(b)))
	end
	return NumberRange.new(customReaders.readf16(b,offset),customReaders.readf16(b,offset + 2))
end

export function readnumberrangef24(b: buffer,offset: number) : NumberRange
	if enabledSafeMode then
		assert(ensureReadable(b,offset,PAYLOAD_LIST.NumberRangeF24),OUT_OF_BOUNDS_ERROR:format(PAYLOAD_LIST.NumberRangeF24,offset,buffer.len(b)))
	end
	return NumberRange.new(customReaders.readf24(b,offset),customReaders.readf24(b,offset + 3))
end

export function readnumberrangef64(b: buffer,offset: number) : NumberRange
	if enabledSafeMode then
		assert(ensureReadable(b,offset,PAYLOAD_LIST.NumberRangeF64),OUT_OF_BOUNDS_ERROR:format(PAYLOAD_LIST.NumberRangeF64,offset,buffer.len(b)))
	end
	return NumberRange.new(buffer.readf64(b,offset),buffer.readf64(b,offset + 8))
end

export function readnumbersequence(b: buffer,offset: number) : NumberSequence
	if enabledSafeMode then assert(ensureReadable(b,offset,1),OUT_OF_BOUNDS_ERROR:format(1,offset,buffer.len(b))) end
	const count = buffer.readu8(b,offset); offset += 1;
	const keypoints = table.create(count) :: {NumberSequenceKeypoint}
	for i = 1,count do
		-- data.x = Time,data.y = Value,data.z = Envelope
		const data = readvectorf32x3(b,offset)
		table.insert(keypoints,NumberSequenceKeypoint.new(data.x,data.y,data.z))
		offset += 12
	end
	return NumberSequence.new(keypoints)
end

export function readnumbersequencef16(b: buffer,offset: number) : NumberSequence
	if enabledSafeMode then assert(ensureReadable(b,offset,1),OUT_OF_BOUNDS_ERROR:format(1,offset,buffer.len(b))) end
	const count = buffer.readu8(b,offset); offset += 1;
	const keypoints = table.create(count) :: {NumberSequenceKeypoint}
	for i = 1,count do
		const t,v,e = buffer.readf32(b,offset),customReaders.readf16(b,offset + 4),buffer.readf32(b,offset + 6)
		table.insert(keypoints,NumberSequenceKeypoint.new(t,v,e))
		offset += 10
	end
	return NumberSequence.new(keypoints)
end

export function readnumbersequencef24(b: buffer,offset: number) : NumberSequence
	if enabledSafeMode then assert(ensureReadable(b,offset,1),OUT_OF_BOUNDS_ERROR:format(1,offset,buffer.len(b))) end
	const count = buffer.readu8(b,offset); offset += 1;
	const keypoints = table.create(count) :: {NumberSequenceKeypoint}
	for i = 1,count do
		const t,v,e = buffer.readf32(b,offset),customReaders.readf24(b,offset + 4),buffer.readf32(b,offset + 7)
		table.insert(keypoints,NumberSequenceKeypoint.new(t,v,e))
		offset += 11
	end
	return NumberSequence.new(keypoints)
end

export function readnumbersequencef64(b: buffer,offset: number) : NumberSequence
	if enabledSafeMode then assert(ensureReadable(b,offset,1),OUT_OF_BOUNDS_ERROR:format(1,offset,buffer.len(b))) end
	const count = buffer.readu8(b,offset); offset += 1;
	const keypoints = table.create(count) :: {NumberSequenceKeypoint}
	for i = 1,count do
		const t,v,e = buffer.readf32(b,offset),buffer.readf64(b,offset + 4),buffer.readf32(b,offset + 12)
		table.insert(keypoints,NumberSequenceKeypoint.new(t,v,e))
		offset += 16
	end
	return NumberSequence.new(keypoints)
end