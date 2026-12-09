
local raws = {
	"https://gist.githubusercontent.com/achachachachapigeon-arch/6a8456eb15802a13b69536f3471d5b36/raw/37cfa1aa99d0c6f92f9564087e5c04e9c7de88ab/gistfile1.txt",
	"https://gist.githubusercontent.com/achachachachapigeon-arch/195fe8e2620aa9210f6be53c688488fa/raw/c102794eaa7965110832f40db9821d4ac86e11ec/gistfile1.txt",
	"https://gist.githubusercontent.com/achachachachapigeon-arch/4bcfbf702b5aacd3d538668cc96dfd7e/raw/1deb7d9d73d3b507a8c26059f7028381436026c5/gistfile1.txt",
}

local shared = {}

for i, url in ipairs(raws) do
	local okHttp, code = pcall(function()
		return game:HttpGet(url)
	end)

	if not okHttp or type(code) ~= "string" or #code == 0 then
		warn("Gagal ambil raw #" .. i .. ": " .. tostring(code))
		break
	end

	local fn, compErr = loadstring(code, "@raw_" .. i)
	if not fn then
		warn("Error compile raw #" .. i .. ": " .. tostring(compErr))
		break
	end

	local okRun, out = pcall(fn, shared)
	if not okRun then
		warn("Error jalan raw #" .. i .. ": " .. tostring(out))
		break
	end

	if type(out) == "function" then
		local okInit, initErr = pcall(out, shared)
		if not okInit then
			warn("Error init raw #" .. i .. ": " .. tostring(initErr))
			break
		end
	elseif type(out) == "table" then
		shared["part" .. i] = out
	end
end
