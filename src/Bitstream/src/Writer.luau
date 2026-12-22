--!strict
--!native
--!optimize 2

const Enumeration = require("./packages/Enumeration")
const Utilities = require("./packages/Utilities")
const Extensions = require("./packages/Extensions")
const Constants = require("./packages/Constants")

const encodef8 = Extensions.encodeF8
const encodef16 = Extensions.toFloat16
const encodef24 = Extensions.encodeF24
const axisAngleToQuaternion = Extensions.axisAngleToQuaternion
const selectFloatBits = Extensions.selectFloatBits

const ensureCapacity = Utilities.ensureCapacity
const isBool8 = Utilities.isBool8

const PAYLOAD_LIST = Constants.REQUIRED_BYTES
const BUFFER_MAX_SIZE = 1_073_741_824

export type Writer = {
	buffer: buffer,
	size: number,
	offset: number,
	autoAllocation: boolean,
	enabledSafeMode: boolean
}

type Configuration = {
	size: number,
	autoAllocation: boolean?,
	enabledSafeMode: boolean?
}

const customBuffer = table.freeze({
	-- Signed integers --
	writei24 = function(self: Writer,value: number) : ()
		buffer.writeu8(self.buffer,self.offset,bit32.extract(value,16,8))
		buffer.writeu8(self.buffer,self.offset + 1,bit32.extract(value,8,8))
		buffer.writeu8(self.buffer,self.offset + 2,bit32.extract(value,0,8))
	end,
	writei40 = function(self: Writer,value: number) : ()
		if value < 0 then value += 1_099_511_627_776 end
		const remainder = value % 4_294_967_296
		buffer.writeu8(self.buffer,self.offset,math.floor(value / 4_294_967_296) % 256)
		buffer.writeu8(self.buffer,self.offset + 1,bit32.extract(remainder,24,8))
		buffer.writeu8(self.buffer,self.offset + 2,bit32.extract(remainder,16,8))
		buffer.writeu8(self.buffer,self.offset + 3,bit32.extract(remainder,8,8))
		buffer.writeu8(self.buffer,self.offset + 4,bit32.extract(remainder,0,8))
	end,
	writei48 = function(self: Writer,value: number) : ()
		if value < 0 then value += 281_474_976_710_656 end
		const remainder = value % 4_294_967_296
		buffer.writeu8(self.buffer,self.offset,math.floor(value / 1_099_511_627_776) % 256)
		buffer.writeu8(self.buffer,self.offset + 1,math.floor(value / 4_294_967_296) % 256)
		buffer.writeu8(self.buffer,self.offset + 2,bit32.extract(remainder,24,8))
		buffer.writeu8(self.buffer,self.offset + 3,bit32.extract(remainder,16,8))
		buffer.writeu8(self.buffer,self.offset + 4,bit32.extract(remainder,8,8))
		buffer.writeu8(self.buffer,self.offset + 5,bit32.extract(remainder,0,8))
	end,
	writei54 = function(self: Writer,value: number) : ()
		if value < 0 then value += 18_014_398_509_481_984 end
		const remainder = value % 4_294_967_296
		buffer.writeu8(self.buffer,self.offset,math.floor(value / 281_474_976_710_656) % 256)
		buffer.writeu8(self.buffer,self.offset + 1,math.floor(value / 1_099_511_627_776) % 256)
		buffer.writeu8(self.buffer,self.offset + 2,math.floor(value / 4_294_967_296) % 256)
		buffer.writeu8(self.buffer,self.offset + 3,bit32.extract(remainder,24,8))
		buffer.writeu8(self.buffer,self.offset + 4,bit32.extract(remainder,16,8))
		buffer.writeu8(self.buffer,self.offset + 5,bit32.extract(remainder,8,8))
		buffer.writeu8(self.buffer,self.offset + 6,bit32.extract(remainder,0,8))
	end,
	-- Unsigned integers --
	writeu24 = function(self: Writer,value: number) : ()
		buffer.writeu8(self.buffer,self.offset,bit32.extract(value,16,8))
		buffer.writeu8(self.buffer,self.offset + 1,bit32.extract(value,8,8))
		buffer.writeu8(self.buffer,self.offset + 2,bit32.extract(value,0,8))
	end,
	writeu40 = function(self: Writer,value: number) : ()
		const remainder = value % 4_294_967_296
		buffer.writeu8(self.buffer,self.offset,math.floor(value / 4_294_967_296) % 256)
		buffer.writeu8(self.buffer,self.offset + 1,bit32.extract(remainder,24,8))
		buffer.writeu8(self.buffer,self.offset + 2,bit32.extract(remainder,16,8))
		buffer.writeu8(self.buffer,self.offset + 3,bit32.extract(remainder,8,8))
		buffer.writeu8(self.buffer,self.offset + 4,bit32.extract(remainder,0,8))
	end,
	writeu48 = function(self: Writer,value: number) : ()
		const remainder = value % 4_294_967_296
		buffer.writeu8(self.buffer,self.offset,math.floor(value / 1_099_511_627_776) % 256)
		buffer.writeu8(self.buffer,self.offset + 1,math.floor(value / 4_294_967_296) % 256)
		buffer.writeu8(self.buffer,self.offset + 2,bit32.extract(remainder,24,8))
		buffer.writeu8(self.buffer,self.offset + 3,bit32.extract(remainder,16,8))
		buffer.writeu8(self.buffer,self.offset + 4,bit32.extract(remainder,8,8))
		buffer.writeu8(self.buffer,self.offset + 5,bit32.extract(remainder,0,8))
	end,
	writeu54 = function(self: Writer,value: number) : ()
		const remainder = value % 4_294_967_296
		buffer.writeu8(self.buffer,self.offset,math.floor(value / 281_474_976_710_656) % 256)
		buffer.writeu8(self.buffer,self.offset + 1,math.floor(value / 1_099_511_627_776) % 256)
		buffer.writeu8(self.buffer,self.offset + 2,math.floor(value / 4_294_967_296) % 256)
		buffer.writeu8(self.buffer,self.offset + 3,bit32.extract(remainder,24,8))
		buffer.writeu8(self.buffer,self.offset + 4,bit32.extract(remainder,16,8))
		buffer.writeu8(self.buffer,self.offset + 5,bit32.extract(remainder,8,8))
		buffer.writeu8(self.buffer,self.offset + 6,bit32.extract(remainder,0,8))
	end,
	-- Floats --
	writef8 = function(self: Writer,value: number) : ()
		buffer.writeu8(self.buffer,self.offset,encodef8(value))
	end,
	writef16 = function(self: Writer,value: number) : ()
		const uint16 = encodef16(value)
		buffer.writeu16(self.buffer,self.offset,uint16)
	end,
	writef24 = function(self: Writer,value: number)
		const fp24 = encodef24(value)
		buffer.writeu8(self.buffer,self.offset,bit32.extract(fp24,16,8))
		buffer.writeu8(self.buffer,self.offset + 1,bit32.extract(fp24,8,8))
		buffer.writeu8(self.buffer,self.offset + 2,bit32.extract(fp24,0,8))
	end,
	writemanyf24 = function(self: Writer,values: {number})
		local offset = self.offset
		for i = 1,#values do
			const encode = encodef24(values[i])
			buffer.writeu8(self.buffer,offset,bit32.extract(encode,16,8))
			buffer.writeu8(self.buffer,offset + 1,bit32.extract(encode,8,8))
			buffer.writeu8(self.buffer,offset + 2,bit32.extract(encode,0,8))
			offset += 3
		end
	end,
})

export function init(config : Configuration) : Writer
	config.size = (config.size :: number > BUFFER_MAX_SIZE or config.size :: number <= 0) and 0 or config.size :: number
	config.autoAllocation = (config.autoAllocation == nil) and true or config.autoAllocation
	config.enabledSafeMode = (config.enabledSafeMode == nil) and true or config.enabledSafeMode
	return {
		buffer = buffer.create(config.size),
		size = config.size,
		offset = 0,
		autoAllocation = config.autoAllocation :: boolean,
		enabledSafeMode = config.enabledSafeMode :: boolean
	}
end

export function writei8(self: Writer,value: number) : ()
	if self.enabledSafeMode then
		self.buffer = ensureCapacity(self.buffer,self.offset,PAYLOAD_LIST.I8,self.autoAllocation)
	end
	buffer.writei8(self.buffer,self.offset,value)
	self.offset += PAYLOAD_LIST.I8
end

export function writei16(self: Writer,value: number) : ()
	if self.enabledSafeMode then
		self.buffer = ensureCapacity(self.buffer,self.offset,PAYLOAD_LIST.I16,self.autoAllocation)
	end
	buffer.writei16(self.buffer,self.offset,value)
	self.offset += PAYLOAD_LIST.I16
end

export function writei24(self: Writer,value: number) : ()
	if self.enabledSafeMode then
		self.buffer = ensureCapacity(self.buffer,self.offset,PAYLOAD_LIST.I24,self.autoAllocation)
	end
	customBuffer.writei24(self,value)
	self.offset += PAYLOAD_LIST.I24
end

export function writei32(self: Writer,value: number) : ()
	if self.enabledSafeMode then
		self.buffer = ensureCapacity(self.buffer,self.offset,PAYLOAD_LIST.I32,self.autoAllocation)
	end
	buffer.writei32(self.buffer,self.offset,value)
	self.offset += PAYLOAD_LIST.I32
end

export function writei40(self: Writer,value: number) : ()
	if self.enabledSafeMode then
		self.buffer = ensureCapacity(self.buffer,self.offset,PAYLOAD_LIST.I40,self.autoAllocation)
	end
	customBuffer.writei40(self,value)
	self.offset += PAYLOAD_LIST.I40
end

export function writei48(self: Writer,value: number) : ()
	if self.enabledSafeMode then
		self.buffer = ensureCapacity(self.buffer,self.offset,PAYLOAD_LIST.I48,self.autoAllocation)
	end
	customBuffer.writei48(self,value)
	self.offset += PAYLOAD_LIST.I48
end

export function writei54(self: Writer,value: number) : ()
	if self.enabledSafeMode then
		self.buffer = ensureCapacity(self.buffer,self.offset,PAYLOAD_LIST.I54,self.autoAllocation)
	end
	customBuffer.writei54(self,value)
	self.offset += PAYLOAD_LIST.I54
end

const WRITE_INT_BY_BITS: { [number]: (self: Writer, value: number) -> () } = table.freeze({
	[8] = writei8,
	[16] = writei16,
	[24] = writei24,
	[32] = writei32,
	[40] = writei40,
	[48] = writei48,
	[54] = writei54,
})

export function writeint(self: Writer,value: number)
	if value ~= value or value < Constants.MIN_INT54 or value > Constants.MAX_INT54 or value % 1 ~= 0 then
		error("Expected an integer in the signed 54-bit range")
	end
	const valueSize = Utilities.getEquivalentBytesInfoFromNumber(value,false)
	local bits = valueSize.bits
	if value > 0 then bits += 1 end
	bits = math.ceil(bits / 8) * 8
	-- Correct a possible logarithm rounding-down at a positive boundary.
	if value > 0 and bits < 54 and value >= 2 ^ (bits - 1) then bits += 8 end
	if bits > 54 then bits = 54 end
	WRITE_INT_BY_BITS[bits](self, value)
end

export function writeu1(self: Writer,value: number) : ()
	if self.enabledSafeMode then
		self.buffer = ensureCapacity(self.buffer,self.offset,PAYLOAD_LIST.U1,self.autoAllocation)
	end
	buffer.writebits(self.buffer,self.offset * 8,1,value)
	self.offset += PAYLOAD_LIST.U1
end

export function writeu8(self: Writer,value: number) : ()
	if self.enabledSafeMode then
		self.buffer = ensureCapacity(self.buffer,self.offset,PAYLOAD_LIST.U8,self.autoAllocation)
	end
	buffer.writeu8(self.buffer,self.offset,value)
	self.offset += PAYLOAD_LIST.U8
end

export function writeu16(self: Writer,value: number) : ()
	if self.enabledSafeMode then
		self.buffer = ensureCapacity(self.buffer,self.offset,PAYLOAD_LIST.U16,self.autoAllocation)
	end
	buffer.writeu16(self.buffer,self.offset,value)
	self.offset += PAYLOAD_LIST.U16
end

export function writeu24(self: Writer,value: number) : ()
	if self.enabledSafeMode then
		self.buffer = ensureCapacity(self.buffer,self.offset,PAYLOAD_LIST.U24,self.autoAllocation)
	end
	customBuffer.writeu24(self,value)
	self.offset += PAYLOAD_LIST.U24
end

export function writeu32(self: Writer,value: number) : ()
	if self.enabledSafeMode then
		self.buffer = ensureCapacity(self.buffer,self.offset,PAYLOAD_LIST.U32,self.autoAllocation)
	end
	buffer.writeu32(self.buffer,self.offset,value)
	self.offset += PAYLOAD_LIST.U32
end

export function writeu40(self: Writer,value: number) : ()
	if self.enabledSafeMode then
		self.buffer = ensureCapacity(self.buffer,self.offset,PAYLOAD_LIST.U40,self.autoAllocation)
	end
	customBuffer.writeu40(self,value)
	self.offset += PAYLOAD_LIST.U40
end

export function writeu48(self: Writer,value: number) : ()
	if self.enabledSafeMode then
		self.buffer = ensureCapacity(self.buffer,self.offset,PAYLOAD_LIST.U48,self.autoAllocation)
	end
	customBuffer.writeu48(self,value)
	self.offset += PAYLOAD_LIST.U48
end

export function writeu54(self: Writer,value: number) : ()
	if self.enabledSafeMode then
		self.buffer = ensureCapacity(self.buffer,self.offset,PAYLOAD_LIST.U54,self.autoAllocation)
	end
	customBuffer.writeu54(self,value)
	self.offset += PAYLOAD_LIST.U54
end

const WRITE_UINT_BY_BITS: { [number]: (self: Writer, value: number) -> () } = table.freeze({
	[1] = writeu1,
	[8] = writeu8,
	[16] = writeu16,
	[24] = writeu24,
	[32] = writeu32,
	[40] = writeu40,
	[48] = writeu48,
	[54] = writeu54,
})

export function writeuint(self: Writer,value: number) : ()
	if value ~= value or value < 0 or value > Constants.MAX_UINT54 or value % 1 ~= 0 then
		error("Expected an integer in the supported unsigned 54-bit range")
	end
	const valueSize = Utilities.getEquivalentBytesInfoFromNumber(value,true)
	-- Correct a possible logarithm rounding-down at a positive boundary.
	if valueSize.bits < 54 and value >= 2 ^ valueSize.bits then valueSize.bits += 8 end
	valueSize.bits = (valueSize.bits > 54) and 54 or valueSize.bits
	WRITE_UINT_BY_BITS[valueSize.bits](self,value)
end

export function writef8(self: Writer,value: number) : ()
	if self.enabledSafeMode then
		self.buffer = ensureCapacity(self.buffer,self.offset,PAYLOAD_LIST.F8,self.autoAllocation)
	end
	customBuffer.writef8(self,value)
	self.offset += PAYLOAD_LIST.F8
end

export function writef16(self: Writer,value: number) : ()
	if self.enabledSafeMode then
		self.buffer = ensureCapacity(self.buffer,self.offset,PAYLOAD_LIST.F16,self.autoAllocation)
	end
	customBuffer.writef16(self,value)
	self.offset += PAYLOAD_LIST.F16
end

export function writef24(self: Writer,value: number) : ()
	if self.enabledSafeMode then
		self.buffer = ensureCapacity(self.buffer,self.offset,PAYLOAD_LIST.F24,self.autoAllocation)
	end
	customBuffer.writef24(self,value)
	self.offset += PAYLOAD_LIST.F24
end

export function writef32(self: Writer,value: number) : ()
	if self.enabledSafeMode then
		self.buffer = ensureCapacity(self.buffer,self.offset,PAYLOAD_LIST.F32,self.autoAllocation)
	end
	buffer.writef32(self.buffer,self.offset,value)
	self.offset += PAYLOAD_LIST.F32
end

export function writef64(self: Writer,value: number) : ()
	if self.enabledSafeMode then
		self.buffer = ensureCapacity(self.buffer,self.offset,PAYLOAD_LIST.F64,self.autoAllocation)
	end
	buffer.writef64(self.buffer,self.offset,value)
	self.offset += PAYLOAD_LIST.F64
end

const WRITE_FLOAT_BY_BITS: { [number]: (self: Writer, value: number) -> () } = table.freeze({
	[8] = writef8,
	[16] = writef16,
	[24] = writef24,
	[32] = writef32,
	[64] = writef64,
})

export function writefloat(self: Writer, value: number)
	const bits = selectFloatBits(value)
	WRITE_FLOAT_BY_BITS[bits](self, value)
end

export function writestring(self: Writer,value: string) : ()
	const len = #value
	if self.enabledSafeMode then
		self.buffer = ensureCapacity(self.buffer,self.offset,len,self.autoAllocation)
	end
	buffer.writestring(self.buffer,self.offset,value)
	self.offset += len
end

export function writeprefixedstring(self: Writer,value: string) : ()
	const len = #value
	const data = Utilities.getEquivalentBytesInfoFromNumber(len,true)
	const id = Enumeration.BitstreamEnumeration[Enumeration.SchemaBuilder.Uint(tostring(data.bits))]
	const total = 1 + data.bytes + len
	if self.enabledSafeMode then
		self.buffer = ensureCapacity(self.buffer,self.offset,total,self.autoAllocation)
	end
	buffer.writeu8(self.buffer,self.offset,id)
	self.offset += 1
	WRITE_UINT_BY_BITS[data.bits](self,len)
	buffer.writestring(self.buffer,self.offset,value,len)
	self.offset += len
end

export function writebool1(self: Writer,value: boolean) : ()
	if self.enabledSafeMode then
		self.buffer = ensureCapacity(self.buffer,self.offset,PAYLOAD_LIST.Bool1,self.autoAllocation)
	end
	buffer.writebits(self.buffer,self.offset * 8,1,(value) and 1 or 0)
	self.offset += PAYLOAD_LIST.Bool1
end

export function writebool8(self: Writer,value : {boolean}) : ()
	if self.enabledSafeMode then
		assert(isBool8(value),"Expected a list of 8 booleans.")
		self.buffer = ensureCapacity(self.buffer,self.offset,PAYLOAD_LIST.Bool8,self.autoAllocation)
	end
	for i = 1,8 do
		buffer.writebits(self.buffer,self.offset * 8 + i - 1,1,(value[i]) and 1 or 0)
	end
	self.offset += PAYLOAD_LIST.Bool8
end

type writevectorfunc = (b: buffer,offset: number, value: vector) -> ()

const writevectorf32x2 : writevectorfunc = (buffer :: any).writevectorf32x2 or function(b: buffer,offset: number,value: vector)
	buffer.writef32(b,offset,value.x)
	buffer.writef32(b,offset + 4,value.y)
end

const writevectorf32x3 : writevectorfunc = (buffer :: any).writevectorf32x3 or function(b: buffer,offset: number,value: vector)
	buffer.writef32(b,offset,value.x)
	buffer.writef32(b,offset + 4,value.y)
	buffer.writef32(b,offset + 8,value.z)
end

export function writevector2float24(self: Writer,value: Vector2) : ()
	if self.enabledSafeMode then
		self.buffer = ensureCapacity(self.buffer,self.offset,PAYLOAD_LIST.Vector2float24,self.autoAllocation)
	end
	customBuffer.writemanyf24(self,{value.X,value.Y})
	self.offset += PAYLOAD_LIST.Vector2float24
end

export function writevector2float32(self: Writer,value: Vector2) : ()
	if self.enabledSafeMode then
		self.buffer = ensureCapacity(self.buffer,self.offset,PAYLOAD_LIST.Vector2float32,self.autoAllocation)
	end
	writevectorf32x2(self.buffer,self.offset,vector.create(value.X,value.Y,0))
	self.offset += PAYLOAD_LIST.Vector2float32
end

export function writevector2int16(self: Writer,value: Vector2int16) : ()
	if self.enabledSafeMode then
		self.buffer = ensureCapacity(self.buffer,self.offset,PAYLOAD_LIST.Vector2int16,self.autoAllocation)
	end
	buffer.writei16(self.buffer,self.offset,value.X)
	buffer.writei16(self.buffer,self.offset + 2,value.Y)
	self.offset += PAYLOAD_LIST.Vector2int16
end

export function writevector2uint16(self: Writer,value: Vector2) : ()
	if self.enabledSafeMode then
		self.buffer = ensureCapacity(self.buffer,self.offset,PAYLOAD_LIST.Vector2uint16,self.autoAllocation)
	end
	buffer.writeu16(self.buffer,self.offset,value.X)
	buffer.writeu16(self.buffer,self.offset + 2,value.Y)
	self.offset += PAYLOAD_LIST.Vector2uint16
end

export function writevector2(self: Writer,value: Vector2) : ()
	if self.enabledSafeMode then
		self.buffer = ensureCapacity(self.buffer,self.offset,PAYLOAD_LIST.Vector2,self.autoAllocation)
	end
	buffer.writef64(self.buffer,self.offset,value.X)
	buffer.writef64(self.buffer,self.offset + 8,value.Y)
	self.offset += PAYLOAD_LIST.Vector2
end

export function writevector3float24(self: Writer,value: Vector3) : ()
	if self.enabledSafeMode then
		self.buffer = ensureCapacity(self.buffer,self.offset,PAYLOAD_LIST.Vector3float24,self.autoAllocation)
	end
	customBuffer.writemanyf24(self,{value.X,value.Y,value.Z})
	self.offset += PAYLOAD_LIST.Vector3float24
end

export function writevector3float32(self: Writer,value: Vector3) : ()
	if self.enabledSafeMode then
		self.buffer = ensureCapacity(self.buffer,self.offset,PAYLOAD_LIST.Vector3float32,self.autoAllocation)
	end
	writevectorf32x3(self.buffer,self.offset,vector.create(value.X,value.Y,value.Z))
	self.offset += PAYLOAD_LIST.Vector3float32
end

export function writevector3int16(self: Writer,value: Vector3int16) : ()
	if self.enabledSafeMode then
		self.buffer = ensureCapacity(self.buffer,self.offset,PAYLOAD_LIST.Vector3int16,self.autoAllocation)
	end
	buffer.writei16(self.buffer,self.offset,value.X)
	buffer.writei16(self.buffer,self.offset + 2,value.Y)
	buffer.writei16(self.buffer,self.offset + 4,value.Z)
	self.offset += PAYLOAD_LIST.Vector3int16
end

export function writevector3uint16(self: Writer,value: Vector3) : ()
	if self.enabledSafeMode then
		self.buffer = ensureCapacity(self.buffer,self.offset,PAYLOAD_LIST.Vector3uint16,self.autoAllocation)
	end
	buffer.writeu16(self.buffer,self.offset,value.X)
	buffer.writeu16(self.buffer,self.offset + 2,value.Y)
	buffer.writeu16(self.buffer,self.offset + 4,value.Z)
	self.offset += PAYLOAD_LIST.Vector3uint16
end

export function writevector3(self: Writer,value: Vector3) : ()
	if self.enabledSafeMode then
		self.buffer = ensureCapacity(self.buffer,self.offset,PAYLOAD_LIST.Vector3,self.autoAllocation)
	end
	buffer.writef64(self.buffer,self.offset,value.X)
	buffer.writef64(self.buffer,self.offset + 8,value.Y)
	buffer.writef64(self.buffer,self.offset + 16,value.Z)
	self.offset += PAYLOAD_LIST.Vector3
end

export function writecframequaternion(self: Writer,value: CFrame) : ()
	if self.enabledSafeMode then
		self.buffer = ensureCapacity(self.buffer,self.offset,PAYLOAD_LIST.CFrameQuaternion,self.autoAllocation)
	end
	const pos = value.Position
	const quaternion = axisAngleToQuaternion(value:ToAxisAngle())
	writevectorf32x3(self.buffer,self.offset,vector.create(pos.X,pos.Y,pos.Z))
	writevectorf32x3(self.buffer,self.offset + 12,vector.create(quaternion.x,quaternion.y,quaternion.z))
	buffer.writef32(self.buffer,self.offset + 24,quaternion.w)
	self.offset += PAYLOAD_LIST.CFrameQuaternion
end

export function writecframef24(self: Writer,value: CFrame) : ()
	if self.enabledSafeMode then
		self.buffer = ensureCapacity(self.buffer,self.offset,PAYLOAD_LIST.CFrameF24,self.autoAllocation)
	end
	const pos = value.Position
	customBuffer.writemanyf24(self,{
		pos.X,pos.Y,pos.Z,
		value:ToEulerAnglesXYZ()
	})
	self.offset += PAYLOAD_LIST.CFrameF24
end

export function writecframef32(self: Writer,value: CFrame) : ()
	if self.enabledSafeMode then
		self.buffer = ensureCapacity(self.buffer,self.offset,PAYLOAD_LIST.CFrameF32,self.autoAllocation)
	end
	const pos = value.Position
	writevectorf32x3(self.buffer,self.offset,vector.create(pos.X,pos.Y,pos.Z))
	writevectorf32x3(self.buffer,self.offset + 12,vector.create(value:ToEulerAnglesXYZ()))
	self.offset += PAYLOAD_LIST.CFrameF32
end

export function writecframequantized(self: Writer,value: CFrame) : ()
	if self.enabledSafeMode then
		self.buffer = ensureCapacity(self.buffer,self.offset,PAYLOAD_LIST.CFrameQuantized,self.autoAllocation)
	end
	const min,max = Constants.MIN_INT16,Constants.MAX_INT16
	const pos = {
		X = math.clamp(math.round(value.Position.X * 1_000),min,max),
		Y = math.clamp(math.round(value.Position.Y * 1_000),min,max),
		Z = math.clamp(math.round(value.Position.Z * 1_000),min,max)
	}
	const rx,ry,rz = value:ToEulerAnglesXYZ()
	buffer.writei16(self.buffer,self.offset,pos.X)
	buffer.writei16(self.buffer,self.offset + 2,pos.Y)
	buffer.writei16(self.buffer,self.offset + 4,pos.Z)
	buffer.writei16(self.buffer,self.offset + 6,math.clamp(math.round(rx * 10_430.38),min,max))
	buffer.writei16(self.buffer,self.offset + 8,math.clamp(math.round(ry * 10_430.38),min,max))
	buffer.writei16(self.buffer,self.offset + 10,math.clamp(math.round(rz * 10_430.38),min,max))
	self.offset += PAYLOAD_LIST.CFrameQuantized
end

export function writecframef64(self: Writer,value: CFrame) : ()
	if self.enabledSafeMode then
		self.buffer = ensureCapacity(self.buffer,self.offset,PAYLOAD_LIST.CFrameF64,self.autoAllocation)
	end
	const rx,ry,rz = value:ToEulerAnglesXYZ()
	buffer.writef64(self.buffer,self.offset,value.Position.X)
	buffer.writef64(self.buffer,self.offset + 8,value.Position.Y)
	buffer.writef64(self.buffer,self.offset + 16,value.Position.Z)
	buffer.writef64(self.buffer,self.offset + 24,rx)
	buffer.writef64(self.buffer,self.offset + 32,ry)
	buffer.writef64(self.buffer,self.offset + 40,rz)
	self.offset += PAYLOAD_LIST.CFrameF64
end

export function writeudim(self: Writer,value: UDim) : ()
	if self.enabledSafeMode then
		self.buffer = ensureCapacity(self.buffer,self.offset,PAYLOAD_LIST.UDim,self.autoAllocation)
	end
	buffer.writef32(self.buffer,self.offset,value.Scale)
	buffer.writei32(self.buffer,self.offset + 4,value.Offset)
	self.offset += PAYLOAD_LIST.UDim
end

export function writeudim2(self: Writer,value: UDim2) : ()
	if self.enabledSafeMode then
		self.buffer = ensureCapacity(self.buffer,self.offset,PAYLOAD_LIST.UDim2,self.autoAllocation)
	end
	buffer.writef32(self.buffer,self.offset,value.X.Scale)
	buffer.writei32(self.buffer,self.offset + 4,value.X.Offset)
	buffer.writef32(self.buffer,self.offset + 8,value.Y.Scale)
	buffer.writei32(self.buffer,self.offset + 12,value.Y.Offset)
	self.offset += PAYLOAD_LIST.UDim2
end

export function writecolor3(self: Writer,value: Color3) : ()
	if self.enabledSafeMode then
		self.buffer = ensureCapacity(self.buffer,self.offset,PAYLOAD_LIST.Color3,self.autoAllocation)
	end
	buffer.writeu8(self.buffer,self.offset,value.R * 255)
	buffer.writeu8(self.buffer,self.offset + 1,value.G * 255)
	buffer.writeu8(self.buffer,self.offset + 2,value.B * 255)
	self.offset += PAYLOAD_LIST.Color3
end

export function writerectfloat24(self: Writer,value: Rect) : ()
	if self.enabledSafeMode then
		self.buffer = ensureCapacity(self.buffer,self.offset,PAYLOAD_LIST.RectFloat24,self.autoAllocation)
	end
	customBuffer.writemanyf24(self,{
		value.Min.X,value.Min.Y,
		value.Max.X,value.Max.Y
	})
	self.offset += PAYLOAD_LIST.RectFloat24
end

export function writerectfloat32(self: Writer,value: Rect) : ()
	if self.enabledSafeMode then
		self.buffer = ensureCapacity(self.buffer,self.offset,PAYLOAD_LIST.RectFloat32,self.autoAllocation)
	end
	writevectorf32x2(self.buffer,self.offset,vector.create(value.Min.X,value.Min.Y,0))
	writevectorf32x2(self.buffer,self.offset + 8,vector.create(value.Max.X,value.Max.Y,0))
	self.offset += PAYLOAD_LIST.RectFloat32
end

export function writerect(self: Writer,value: Rect) : ()
	if self.enabledSafeMode then
		self.buffer = ensureCapacity(self.buffer,self.offset,PAYLOAD_LIST.Rect,self.autoAllocation)
	end
	buffer.writef64(self.buffer,self.offset,value.Min.X)
	buffer.writef64(self.buffer,self.offset + 8,value.Min.Y)
	buffer.writef64(self.buffer,self.offset + 16,value.Max.X)
	buffer.writef64(self.buffer,self.offset + 24,value.Max.Y)
	self.offset += PAYLOAD_LIST.Rect
end

export function writeregion3(self: Writer,value: Region3) : ()
	writecframef64(self,value.CFrame)
	writevector3(self,value.Size)
end

export function writeregion3quaternion(self: Writer,value: Region3) : ()
	writecframequaternion(self,value.CFrame)
	writevector3(self,value.Size)
end

export function writeregion3cframef24(self: Writer,value: Region3) : ()
	writecframef24(self,value.CFrame)
	writevector3(self,value.Size)
end

export function writeregion3cframef32(self: Writer,value: Region3) : ()
	writecframef32(self,value.CFrame)
	writevector3(self,value.Size)
end

export function writeregion3int16(self: Writer,value: Region3int16) : ()
	writevector3int16(self,value.Min)
	writevector3int16(self,value.Max)
end

export function writeregion3quantized(self: Writer,value: Region3) : ()
	writecframequantized(self,value.CFrame)
	writevector3(self,value.Size)
end

export function writeenum(self: Writer,value: EnumItem) : ()
	if self.enabledSafeMode then
		self.buffer = ensureCapacity(self.buffer,self.offset,PAYLOAD_LIST.Enum,self.autoAllocation)
	end
	buffer.writeu16(self.buffer,self.offset,Constants.EnumItemIndex[value])
	self.offset += PAYLOAD_LIST.Enum
end

export function writerotationcurvekey(self: Writer,value: RotationCurveKey) : ()
	const size = PAYLOAD_LIST.RotationCurveKey(value,"Normal")
	if self.enabledSafeMode then self.buffer = ensureCapacity(self.buffer,self.offset,size,self.autoAllocation) end
	const pos = value.Value.Position
	const rx,ry,rz = value.Value:ToEulerAnglesXYZ()
	buffer.writef32(self.buffer,self.offset,value.Time)
	buffer.writef64(self.buffer,self.offset + 4,pos.X)
	buffer.writef64(self.buffer,self.offset + 12,pos.Y)
	buffer.writef64(self.buffer,self.offset + 20,pos.Z)
	buffer.writef64(self.buffer,self.offset + 28,rx)
	buffer.writef64(self.buffer,self.offset + 36,ry)
	buffer.writef64(self.buffer,self.offset + 44,rz)
	buffer.writeu16(self.buffer,self.offset + 52,Constants.EnumItemIndex[value.Interpolation])
	if value.Interpolation == Enum.KeyInterpolationMode.Cubic then
		const left,right = (value.LeftTangent) and value.LeftTangent or 0, (value.RightTangent) and value.RightTangent or 0
		writevectorf32x2(self.buffer,self.offset + 54,vector.create(left,right,0))
	end
	self.offset += size
end

export function writerotationcurvekeyquaternion(self: Writer,value: RotationCurveKey) : ()
	const size = PAYLOAD_LIST.RotationCurveKey(value,"Quaternion")
	if self.enabledSafeMode then self.buffer = ensureCapacity(self.buffer,self.offset,size,self.autoAllocation) end
	const pos = value.Value.Position
	const quaternion = axisAngleToQuaternion(value.Value:ToAxisAngle())
	buffer.writef32(self.buffer,self.offset,value.Time)
	writevectorf32x3(self.buffer,self.offset + 4,vector.create(pos.X,pos.Y,pos.Z))
	writevectorf32x3(self.buffer,self.offset + 16,vector.create(quaternion.x,quaternion.y,quaternion.z))
	buffer.writef32(self.buffer,self.offset + 28,quaternion.w)
	buffer.writeu16(self.buffer,self.offset + 32,Constants.EnumItemIndex[value.Interpolation])
	if value.Interpolation == Enum.KeyInterpolationMode.Cubic then
		const left,right = (value.LeftTangent) and value.LeftTangent or 0, (value.RightTangent) and value.RightTangent or 0
		writevectorf32x2(self.buffer,self.offset + 34,vector.create(left,right,0))
	end
	self.offset += size
end

export function writerotationcurvekeycframef24(self: Writer,value: RotationCurveKey) : ()
	const size = PAYLOAD_LIST.RotationCurveKey(value,"CFrameF24")
	if self.enabledSafeMode then self.buffer = ensureCapacity(self.buffer,self.offset,size,self.autoAllocation) end
	const pos = value.Value.Position
	buffer.writef32(self.buffer,self.offset,value.Time)
	self.offset += 4
	customBuffer.writemanyf24(self,{
		pos.X,pos.Y,pos.Z,
		value.Value:ToEulerAnglesXYZ()
	})
	buffer.writeu16(self.buffer,self.offset + 18,Constants.EnumItemIndex[value.Interpolation])
	if value.Interpolation == Enum.KeyInterpolationMode.Cubic then
		const left,right = (value.LeftTangent) and value.LeftTangent or 0, (value.RightTangent) and value.RightTangent or 0
		writevectorf32x2(self.buffer,self.offset + 20,vector.create(left,right,0))
	end
	self.offset += size - 4
end

export function writerotationcurvekeycframef32(self: Writer,value: RotationCurveKey) : ()
	const size = PAYLOAD_LIST.RotationCurveKey(value,"CFrameF32")
	if self.enabledSafeMode then self.buffer = ensureCapacity(self.buffer,self.offset,size,self.autoAllocation) end
	const pos = value.Value.Position
	buffer.writef32(self.buffer,self.offset,value.Time)
	writevectorf32x3(self.buffer,self.offset + 4,vector.create(pos.X,pos.Y,pos.Z))
	writevectorf32x3(self.buffer,self.offset + 16,vector.create(value.Value:ToEulerAnglesXYZ()))
	buffer.writeu16(self.buffer,self.offset + 28,Constants.EnumItemIndex[value.Interpolation])
	if value.Interpolation == Enum.KeyInterpolationMode.Cubic then
		const left,right = (value.LeftTangent) and value.LeftTangent or 0, (value.RightTangent) and value.RightTangent or 0
		writevectorf32x2(self.buffer,self.offset + 30,vector.create(left,right,0))
	end
	self.offset += size
end

export function writerotationcurvekeyquantized(self: Writer,value: RotationCurveKey) : ()
	const size = PAYLOAD_LIST.RotationCurveKey(value,"Quantized")
	if self.enabledSafeMode then self.buffer = ensureCapacity(self.buffer,self.offset,size,self.autoAllocation) end
	const min,max = Constants.MIN_INT16,Constants.MAX_INT16
	const pos = {
		X = math.clamp(math.round(value.Value.Position.X * 1_000),min,max),
		Y = math.clamp(math.round(value.Value.Position.Y * 1_000),min,max),
		Z = math.clamp(math.round(value.Value.Position.Z * 1_000),min,max)
	}
	const rx,ry,rz = value.Value:ToEulerAnglesXYZ()
	buffer.writef32(self.buffer,self.offset,value.Time)
	buffer.writei16(self.buffer,self.offset + 4,pos.X)
	buffer.writei16(self.buffer,self.offset + 6,pos.Y)
	buffer.writei16(self.buffer,self.offset + 8,pos.Z)
	buffer.writei16(self.buffer,self.offset + 10,math.clamp(math.round(rx * 10_430.38),min,max))
	buffer.writei16(self.buffer,self.offset + 12,math.clamp(math.round(ry * 10_430.38),min,max))
	buffer.writei16(self.buffer,self.offset + 14,math.clamp(math.round(rz * 10_430.38),min,max))
	buffer.writeu16(self.buffer,self.offset + 16,Constants.EnumItemIndex[value.Interpolation])
	if value.Interpolation == Enum.KeyInterpolationMode.Cubic then
		local left,right = (value.LeftTangent) and value.LeftTangent or 0, (value.RightTangent) and value.RightTangent or 0
		writevectorf32x2(self.buffer,self.offset + 18,vector.create(left,right,0))
	end
	self.offset += size
end

export function writefloatcurvekey(self: Writer,value: FloatCurveKey) : ()
	const size = PAYLOAD_LIST.FloatCurveKey(value,"Normal")
	if self.enabledSafeMode then self.buffer = ensureCapacity(self.buffer,self.offset,size,self.autoAllocation) end
	buffer.writef32(self.buffer,self.offset,value.Time)
	buffer.writef64(self.buffer,self.offset + 4,value.Value)
	buffer.writeu16(self.buffer,self.offset + 12,Constants.EnumItemIndex[value.Interpolation])
	if value.Interpolation == Enum.KeyInterpolationMode.Cubic then
		local left,right = (value.LeftTangent) and value.LeftTangent or 0, (value.RightTangent) and value.RightTangent or 0
		writevectorf32x2(self.buffer,self.offset + 14,vector.create(left,right,0))
	end
	self.offset += size
end

export function writefloatcurvekeyf24(self: Writer,value: FloatCurveKey) : ()
	const size = PAYLOAD_LIST.FloatCurveKey(value,"F24")
	if self.enabledSafeMode then self.buffer = ensureCapacity(self.buffer,self.offset,size,self.autoAllocation) end
	buffer.writef32(self.buffer,self.offset,value.Time)
	self.offset += 4
	customBuffer.writef24(self,value.Value)
	buffer.writeu16(self.buffer,self.offset + 3,Constants.EnumItemIndex[value.Interpolation])
	if value.Interpolation == Enum.KeyInterpolationMode.Cubic then
		local left,right = (value.LeftTangent) and value.LeftTangent or 0, (value.RightTangent) and value.RightTangent or 0
		writevectorf32x2(self.buffer,self.offset + 5,vector.create(left,right,0))
	end
	self.offset += size - 4
end

export function writefloatcurvekeyf32(self: Writer,value: FloatCurveKey) : ()
	const size = PAYLOAD_LIST.FloatCurveKey(value,"F32")
	if self.enabledSafeMode then self.buffer = ensureCapacity(self.buffer,self.offset,size,self.autoAllocation) end
	writevectorf32x2(self.buffer,self.offset,vector.create(value.Time,value.Value,0))
	buffer.writeu16(self.buffer,self.offset + 8,Constants.EnumItemIndex[value.Interpolation])
	if value.Interpolation == Enum.KeyInterpolationMode.Cubic then
		local left,right = (value.LeftTangent) and value.LeftTangent or 0, (value.RightTangent) and value.RightTangent or 0
		writevectorf32x2(self.buffer,self.offset + 10,vector.create(left,right,0))
	end
	self.offset += size
end

export function writefloatcurvekeyf16(self: Writer,value: FloatCurveKey) : ()
	const size = PAYLOAD_LIST.FloatCurveKey(value,"F16")
	if self.enabledSafeMode then self.buffer = ensureCapacity(self.buffer,self.offset,size,self.autoAllocation) end
	buffer.writef32(self.buffer,self.offset,value.Time)
	self.offset += 4
	customBuffer.writef16(self,value.Value)
	buffer.writeu16(self.buffer,self.offset + 2,Constants.EnumItemIndex[value.Interpolation])
	if value.Interpolation == Enum.KeyInterpolationMode.Cubic then
		local left,right = (value.LeftTangent) and value.LeftTangent or 0, (value.RightTangent) and value.RightTangent or 0
		writevectorf32x2(self.buffer,self.offset + 4,vector.create(left,right,0))
	end
	self.offset += size - 4
end

export function writecolorsequence(self: Writer,value: ColorSequence) : ()
	const size = PAYLOAD_LIST.ColorSequence(value)
	if self.enabledSafeMode then self.buffer = ensureCapacity(self.buffer,self.offset,size,self.autoAllocation) end
	buffer.writeu8(self.buffer,self.offset,#value.Keypoints)
	self.offset += 1
	for i = 1,#value.Keypoints do
		const keypoint = value.Keypoints[i]
		buffer.writef32(self.buffer,self.offset,keypoint.Time)
		buffer.writeu8(self.buffer,self.offset + 4,keypoint.Value.R*255)
		buffer.writeu8(self.buffer,self.offset + 5,keypoint.Value.G*255)
		buffer.writeu8(self.buffer,self.offset + 6,keypoint.Value.B*255)
		self.offset += 7
	end
end

export function writenumberrange(self: Writer,value: NumberRange) : ()
	if self.enabledSafeMode then self.buffer = ensureCapacity(self.buffer,self.offset,PAYLOAD_LIST.NumberRange,self.autoAllocation) end
	writevectorf32x2(self.buffer,self.offset,vector.create(value.Min,value.Max,0))
	self.offset += PAYLOAD_LIST.NumberRange
end

export function writenumberrangef16(self: Writer,value: NumberRange) : ()
	if self.enabledSafeMode then self.buffer = ensureCapacity(self.buffer,self.offset,PAYLOAD_LIST.NumberRangeF16,self.autoAllocation) end
	customBuffer.writef16(self,value.Min)
	self.offset += 2
	customBuffer.writef16(self,value.Max)
	self.offset += 2
end

export function writenumberrangef24(self: Writer,value: NumberRange) : ()
	if self.enabledSafeMode then self.buffer = ensureCapacity(self.buffer,self.offset,PAYLOAD_LIST.NumberRangeF24,self.autoAllocation) end
	customBuffer.writemanyf24(self,{value.Min,value.Max})
	self.offset += PAYLOAD_LIST.NumberRangeF24
end

export function writenumberrangef64(self: Writer,value: NumberRange) : ()
	if self.enabledSafeMode then self.buffer = ensureCapacity(self.buffer,self.offset,PAYLOAD_LIST.NumberRangeF64,self.autoAllocation) end
	buffer.writef64(self.buffer,self.offset,value.Min)
	buffer.writef64(self.buffer,self.offset + 8,value.Max)
	self.offset += PAYLOAD_LIST.NumberRangeF64
end

export function writenumbersequence(self: Writer,value: NumberSequence) : ()
	const size = PAYLOAD_LIST.NumberSequence(value,"Normal")
	if self.enabledSafeMode then self.buffer = ensureCapacity(self.buffer,self.offset,size,self.autoAllocation) end
	buffer.writeu8(self.buffer,self.offset,#value.Keypoints)
	self.offset += 1
	for i = 1,#value.Keypoints do
		const keypoint = value.Keypoints[i]
		writevectorf32x3(self.buffer,self.offset,vector.create(keypoint.Time,keypoint.Value,keypoint.Envelope))
		self.offset += 12
	end
end

export function writenumbersequencef16(self: Writer,value: NumberSequence) : ()
	const size = PAYLOAD_LIST.NumberSequence(value,"F16")
	if self.enabledSafeMode then self.buffer = ensureCapacity(self.buffer,self.offset,size,self.autoAllocation) end
	buffer.writeu8(self.buffer,self.offset,#value.Keypoints)
	self.offset += 1
	for i = 1,#value.Keypoints do
		const keypoint = value.Keypoints[i]
		buffer.writef32(self.buffer,self.offset,keypoint.Time)
		self.offset += 4
		customBuffer.writef16(self,keypoint.Value)
		buffer.writef32(self.buffer,self.offset + 2,keypoint.Envelope)
		self.offset += 6
	end
end

export function writenumbersequencef24(self: Writer,value: NumberSequence) : ()
	const size = PAYLOAD_LIST.NumberSequence(value,"F24")
	if self.enabledSafeMode then self.buffer = ensureCapacity(self.buffer,self.offset,size,self.autoAllocation) end
	buffer.writeu8(self.buffer,self.offset,#value.Keypoints)
	self.offset += 1
	for i = 1,#value.Keypoints do
		const keypoint = value.Keypoints[i]
		buffer.writef32(self.buffer,self.offset,keypoint.Time)
		self.offset += 4
		customBuffer.writef24(self,keypoint.Value)
		buffer.writef32(self.buffer,self.offset + 3,keypoint.Envelope)
		self.offset += 7
	end
end

export function writenumbersequencef64(self: Writer,value: NumberSequence) : ()
	const size = PAYLOAD_LIST.NumberSequence(value,"F64")
	if self.enabledSafeMode then self.buffer = ensureCapacity(self.buffer,self.offset,size,self.autoAllocation) end
	buffer.writeu8(self.buffer,self.offset,#value.Keypoints)
	self.offset += 1
	for i = 1,#value.Keypoints do
		const keypoint = value.Keypoints[i]
		buffer.writef32(self.buffer,self.offset,keypoint.Time)
		buffer.writef64(self.buffer,self.offset + 4,keypoint.Value)
		buffer.writef32(self.buffer,self.offset + 12,keypoint.Envelope)
		self.offset += 16
	end
end