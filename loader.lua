local RAW_URLS = {
	config = "https://gist.githubusercontent.com/achachachachapigeon-arch/6a8456eb15802a13b69536f3471d5b36/raw/37cfa1aa99d0c6f92f9564087e5c04e9c7de88ab/gistfile1.txt",
	engine = "https://gist.githubusercontent.com/achachachachapigeon-arch/195fe8e2620aa9210f6be53c688488fa/raw/c102794eaa7965110832f40db9821d4ac86e11ec/gistfile1.txt",
	ui     = "https://gist.githubusercontent.com/achachachachapigeon-arch/4bcfbf702b5aacd3d538668cc96dfd7e/raw/1deb7d9d73d3b507a8c26059f7028381436026c5/gistfile1.txt",
}

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

if not Players.LocalPlayer then
	Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
end

local ctx = {
	Players = Players,
	LocalPlayer = Players.LocalPlayer,
	TweenService = TweenService,
	UserInputService = UserInputService,
	RunService = RunService,
	state = {
		enabled = true,
		minimized = false,
		isResizing = false,
		resizeCooldownActive = false,
		selectedGambitId = "none",
		ratingIndex = 1,
		evalGeneration = 0,
		lastEvaluatedKey = nil,
		engineSettings = {
			gameStyle = "vortex",
		},
	},
}

local function fetchAndRun(name: string, url: string, chunkLabel: string)
	if type(url) ~= "string" or url == "" or url:find("PASTE_RAW_GIST_URL", 1, true) then
		warn("[LOADER] URL belum diisi untuk " .. name)
		return nil
	end

	local cleanUrl = url:gsub("%s+", "")
	local sep = cleanUrl:find("?", 1, true) and "&" or "?"
	local bustUrl = cleanUrl .. sep .. "t=" .. tostring(os.clock())

	local okHttp, src = pcall(function()
		return game:HttpGet(bustUrl, true)
	end)
	if not okHttp or type(src) ~= "string" or #src == 0 then
		okHttp, src = pcall(function()
			return game:HttpGet(bustUrl)
		end)
	end

	if not okHttp or type(src) ~= "string" or #src == 0 then
		warn("[LOADER] Gagal ambil " .. name .. ": " .. tostring(src))
		return nil
	end

	local fn, compErr = loadstring(src, chunkLabel)
	if type(fn) ~= "function" then
		warn("[LOADER] Gagal compile " .. name .. ": " .. tostring(compErr))
		return nil
	end

	local okRun, modOrErr = pcall(fn)
	if not okRun then
		warn("[LOADER] Gagal jalankan chunk " .. name .. ": " .. tostring(modOrErr))
		return nil
	end

	if type(modOrErr) == "function" then
		local okInit, initErr = pcall(modOrErr, ctx)
		if not okInit then
			warn("[LOADER] Error init " .. name .. ": " .. tostring(initErr))
			return nil
		end
		return initErr
	end

	return modOrErr
end

ctx.Config = fetchAndRun("raw #1 (Config)", RAW_URLS.config, "@raw_1")
ctx.Engine = fetchAndRun("raw #2 (Engine)", RAW_URLS.engine, "@raw_2")
ctx.UI = fetchAndRun("raw #3 (UI)", RAW_URLS.ui, "@raw_3")

