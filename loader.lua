local rawLinks = {
    "https://gist.githubusercontent.com/achachachachapigeon-arch/89aebc2f25e73b31f97af5c692c039f7/raw/b40885ecc38c40e706a8059e328b878ff2735450/Rochess%2520script%25201",
    "https://gist.githubusercontent.com/achachachachapigeon-arch/9e43478f5d8c60d353a218277094db8b/raw/fc40aa342a1e15936e736e0bdeca65c3568a1327/Rochess%2520script%25202",
    "https://gist.githubusercontent.com/achachachachapigeon-arch/efeca1b578e3e9a82285bcee7cfbcbf5/raw/5c3027981a041f99068df3eae60ad06cd18771b0/Rochess%2520script%25203"
}

local fullScript = ""

for _, url in ipairs(rawLinks) do
    local success, content = pcall(function()
        return game:HttpGet(url)
    end)
    
    if success then
        fullScript = fullScript .. "\n" .. content
    else
        warn("Failed to download: " .. url)
    end
end

local compiledFunc, errorMsg = loadstring(fullScript)
if compiledFunc then
    compiledFunc()
else
    warn("Error in combined script: " .. tostring(errorMsg))
end
