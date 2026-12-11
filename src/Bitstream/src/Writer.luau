--!strict
--!native
--!optimize 2

const Utilities = require("./packages/Utilities")
const Constants = require("./packages/Constants")

const ensureCapacity = Utilities.ensureCapacity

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

const _writei24_ = function(self: Writer,value: number) : ()
	buffer.writeu8(self.buffer,self.offset,bit32.extract(value,16,8))
	buffer.writeu8(self.buffer,self.offset + 1,bit32.extract(value,8,8))
	buffer.writeu8(self.buffer,self.offset + 2,bit32.extract(value,0,8))
end

const _write_i40 = function(self: Writer,value: number) : ()
	if value < 0 then value += 1_099_511_627_776 end
	const remainder = value % 4_294_967_296
	buffer.writeu8(self.buffer,self.offset,math.floor(value / 4_294_967_296) % 256)
	buffer.writeu8(self.buffer,self.offset + 1,bit32.extract(remainder,24,8))
	buffer.writeu8(self.buffer,self.offset + 2,bit32.extract(remainder,16,8))
	buffer.writeu8(self.buffer,self.offset + 3,bit32.extract(remainder,8,8))
	buffer.writeu8(self.buffer,self.offset + 4,bit32.extract(remainder,0,8))
end

const _writei48_ = function(self: Writer,value: number) : ()
	if value < 0 then value += 281_474_976_710_656 end
	const remainder = value % 4_294_967_296
	buffer.writeu8(self.buffer,self.offset,math.floor(value / 1_099_511_627_776) % 256)
	buffer.writeu8(self.buffer,self.offset + 1,math.floor(value / 4_294_967_296) % 256)
	buffer.writeu8(self.buffer,self.offset + 2,bit32.extract(remainder,24,8))
	buffer.writeu8(self.buffer,self.offset + 3,bit32.extract(remainder,16,8))
	buffer.writeu8(self.buffer,self.offset + 4,bit32.extract(remainder,8,8))
	buffer.writeu8(self.buffer,self.offset + 5,bit32.extract(remainder,0,8))

end

const _writei54_ = function(self: Writer,value: number) : ()
	if value < 0 then value += 18_014_398_509_481_984 end
	const remainder = value % 4_294_967_296
	buffer.writeu8(self.buffer,self.offset,math.floor(value / 281_474_976_710_656) % 256)
	buffer.writeu8(self.buffer,self.offset + 1,math.floor(value / 1_099_511_627_776) % 256)
	buffer.writeu8(self.buffer,self.offset + 2,math.floor(value / 4_294_967_296) % 256)
	buffer.writeu8(self.buffer,self.offset + 3,bit32.extract(remainder,24,8))
	buffer.writeu8(self.buffer,self.offset + 4,bit32.extract(remainder,16,8))
	buffer.writeu8(self.buffer,self.offset + 5,bit32.extract(remainder,8,8))
	buffer.writeu8(self.buffer,self.offset + 6,bit32.extract(remainder,0,8))
end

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
	_writei24_(self,value)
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
	_write_i40(self,value)
end

export function writei48(self: Writer,value: number) : ()
	if self.enabledSafeMode then
		self.buffer = ensureCapacity(self.buffer,self.offset,PAYLOAD_LIST.I48,self.autoAllocation)
	end
	_writei48_(self,value)
end

export function writei54(self: Writer,value: number) : ()
	if self.enabledSafeMode then
		self.buffer = ensureCapacity(self.buffer,self.offset,PAYLOAD_LIST.I54,self.autoAllocation)
	end
	_writei54_(self,value)
	self.offset += PAYLOAD_LIST.I54
end