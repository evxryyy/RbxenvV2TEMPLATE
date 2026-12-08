--!strict
--!native
--!optimize 2

const Constants = require("./packages/Constants")
const Extensions = require("./packages/Extensions")
const Addresses = require("./packages/Addresses")

const ROOT,BASE = Addresses.ROOT_ADDRESS,Addresses.BASE_ADDRESS

type Slot = { kind: string, value: any, width: number }
type Node = { tbl: { any }, address: number }
type Link = { tbl: { any }, index: number, address: number }

const function encode(root: {any}) : (string,buffer)
	const addresses: {[any]: number } = {[root] = ROOT}
	const queue: {Node} = { {tbl = root,address = ROOT}}
	const records: {string} = {}
	const slots: {Slot} = {}
	local nextAddress = BASE
	local size = 0

	local head = 1
	while head <= #queue do
		const node = queue[head]
		head += 1

		const tokens: {string} = {}
		for _,value in ipairs(node.tbl) do
			if(type(value) == "table") then
				local address: number? = addresses[value]
				if not address then
					nextAddress += 1
					address = nextAddress
					addresses[value] = address
					table.insert(queue,{tbl = value, address = address})
				end
				table.insert(tokens,"@"..Extensions.hex(address :: number))
			else
				local kind = Extensions.kindOf(value)
				local width = if kind == "String" then 2 + #value else (Constants.REQUIRED_BYTES :: {[string]: number})[kind :: any]
				table.insert(tokens,kind)
				table.insert(slots,{kind = kind,value = value,width = width})
				size += width
			end
		end

		table.insert(records,Extensions.hex(node.address) .. "=" .. table.concat(tokens,","))
	end

	const data = buffer.create(size)
	local offset = 0
	for _,slot in ipairs(slots) do
		const kind,value = slot.kind,slot.value
		--TODO: dynamic write the value depending on the type of kind (ex: kind = U8 -> component.writeU8(...))
		offset += slot.width
	end

	return table.concat(records,"|"),data
end

const function decode(structure: string,data: buffer) : {any}
	const tables: {[number]: {any}} = {}
	const links: {Link} = {}
	local offset = 0
	local length = #structure
	local i = 1

	while i <= length do
		local tbl: {any} = {}
		tables[Extensions.hex4(structure,i)] = tbl
		i += 5

		local index = 0
		while i <= length do
			const c = string.byte(structure,i)
			if c == 124 then break end;

			index += 1
			if c == 64 then
				table.insert(links,{ tbl = tbl, index = index, address = Extensions.hex4(structure,i + 1) })
				i += 5
			else
				local j = i + 1
				local d = string.byte(structure, j)
				while d and d >= 48 and d <= 57 do
					j += 1
					d = string.byte(structure,j)
				end

				--TODO: replace this line with dynamic read depending on the type of the token [read..string.sub(structure, i, j - 1)]
				local reader = function(... : any) end;
				if(not reader) then
					error("Could not find a valid type at this position: "..i)
				end
				tbl[index],offset = reader(data,offset)
				i = j
			end

			if string.byte(structure,i) == 44 then i += 1 end;
		end

		i += 1
	end

	for _,link in ipairs(links) do
		const target = tables[link.address]
		link.tbl[link.index] = target
	end

	const root = tables[ROOT]
	return root
end