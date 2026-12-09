local raws = {
	"https://gist.githubusercontent.com/achachachachapigeon-arch/89aebc2f25e73b31f97af5c692c039f7/raw/b40885ecc38c40e706a8059e328b",
	"https://gist.githubusercontent.com/achachachachapigeon-arch/9e43478f5d8c60d353a218277094db8b/raw/fc40aa342a1e15936e736e0bdeca65c3568a1327/Rochess%2520",
	"https://gist.githubusercontent.com/achachachachapigeon-arch/efeca1b578e3e9a82285bcee7cfbcbf5/raw/5c3027981a041f99068df3eae60ad06cd18771b0/Rochess%2520script%25203",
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

	local fn, compErr = loadstring(code)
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

