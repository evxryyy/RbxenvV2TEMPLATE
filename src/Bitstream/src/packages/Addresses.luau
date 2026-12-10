--!strict

const Extensions = require("./Extensions")

-- Fake memory addresses: the root is 0x0A00, then a global counter (0x1A01, 0x1A02, ...)
export const ROOT_ADDRESS = 0x0A00
export const BASE_ADDRESS = 0x1A00

--[[
	Converts an index to a memory address.
	0=(0x0A00) is the root, 1=(0x1A01) is the first global address, 2=(0x1A02) is the second, etc.
]]
export function toAddress(index: number) : string
	if(index == 0) then return Extensions.hex(ROOT_ADDRESS) end
	return Extensions.hex(BASE_ADDRESS + index)
end

--[[
	Converts a memory address back to an index.
	0x0A00 is the root, 0x1A01 is the first global address, 0x1A02 is the second, etc.
]]
export function toIndex(address: string) : number
	if const value = tonumber(address,16) then
		return (value == ROOT_ADDRESS) and 0 or value - BASE_ADDRESS
	end
	error(`Invalid hex address: {address}`)
end