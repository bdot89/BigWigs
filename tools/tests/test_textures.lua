-- Every texture of the addon can be loaded by the 1.12 client without ClassicAPI: each side is a power
-- of two from 8 to 512 pixels. The client refuses another file without a word (SetTexture gives nil) and
-- nothing is drawn: the digits of the /pull medallion were missing that way until 2.0.95.
-- From the addon folder: wowtest . tools/tests/test_textures.lua

local SIDES = { [8] = true, [16] = true, [32] = true, [64] = true, [128] = true, [256] = true, [512] = true }

local function number(s, at, bytes)
	local n = 0
	for i = bytes - 1, 0, -1 do n = n * 256 + string.byte(s, at + 1 + i) end
	return n
end

-- width and height written at the start of a .tga or .blp file; nil when it is neither
local function size(head, name)
	if string.find(name, "%.blp$") then
		if string.len(head) < 20 or string.sub(head, 1, 4) ~= "BLP2" then return nil end
		return number(head, 12, 4), number(head, 16, 4)
	end
	if string.len(head) < 18 then return nil end
	return number(head, 12, 2), number(head, 14, 2)
end

local function refused(head, name)
	local w, h = size(head, name)
	if not w then return "not a texture" end
	if not SIDES[w] or not SIDES[h] then return w .. " x " .. h end
end

local textures = {}
local function walk(dir)
	for _, entry in ipairs(wow.sys.dir(dir)) do
		local path = dir .. "/" .. entry.name
		if not string.find(entry.name, "^%.") then
			if entry.dir then
				walk(path)
			else
				local name = string.lower(entry.name)
				if string.find(name, "%.tga$") or string.find(name, "%.blp$") then
					local f = wow.io.open(path, "rb")
					textures[path] = { f:read(20) or "", name }
					f:close()
				end
			end
		end
	end
end
walk(".")

wow.test("the sides of the textures: a power of two from 8 to 512", function()
	local count, bad = 0, {}
	for path, t in pairs(textures) do
		count = count + 1
		local why = refused(t[1], t[2])
		if why then table.insert(bad, path .. " (" .. why .. ")") end
	end
	wow.ok(count >= 20, "textures found: " .. count)
	wow.eq(table.concat(bad, ", "), "", "refused by the client without ClassicAPI")
end)

wow.test("the check sees a bad file", function()
	local function tga(w, h)
		local function two(n) return string.char(math.mod(n, 256), math.floor(n / 256)) end
		return string.rep("\0", 12) .. two(w) .. two(h) .. "\32\8"
	end
	local function blp(w, h)
		local function four(n) return string.char(math.mod(n, 256), math.floor(n / 256), 0, 0) end
		return "BLP2" .. string.rep("\1", 8) .. four(w) .. four(h)
	end
	for _, make in ipairs({ { tga, "a.tga" }, { blp, "a.blp" } }) do
		local f, name = make[1], make[2]
		wow.eq(refused(f(512, 8), name), nil)
		wow.eq(refused(f(1024, 512), name), "1024 x 512")
		wow.eq(refused(f(64, 4), name), "64 x 4")
		wow.eq(refused(f(100, 64), name), "100 x 64")
	end
	wow.eq(refused("", "a.tga"), "not a texture")
end)

wow.done()
