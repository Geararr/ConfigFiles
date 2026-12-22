local wallPaperManager = {}

local wallPaperFolder = "/mnt/Crucial4TB/Pictures/WallPapers"
local wallPaperCache = os.getenv("HOME") .. "/.cache/wallpaper-index"

local currentWallPaper = 1

local isHypr = true

require("lfs")

function fetFileExtension(path)
	return path:match("^.+(%..+)$")
end

local function getWallPapers(dir)
	local wallPaperList = {}

	for entry in lfs.dir(dir) do
		if entry ~= "." and entry ~= ".." then
			local wallPaperPath = dir .. "/" .. entry
			local attr = lfs.attributes(wallPaperPath)

			if attr and attr.mode ~= "directory" then
				local ext = entry:match("(%.[^.]+)$")
				if ext then
					ext = ext:lower()
					if ext == ".jpg" or ext == ".jpeg" or ext == ".png" or ext == ".webp" then
						table.insert(wallPaperList, entry)
					end
				end
			end
		end
	end

	return wallPaperList
end

local function loadWallpaperIndex(fileAmount)
	local cache = io.open(wallPaperCache)

	if not cache then
		return 1
	end

	local contents = cache:read("*a")
	cache:close()
	contents = tonumber(contents)
	if contents == nil then
		return 1
	end

	local num = tonumber(contents)
	if num and num > 0 and num <= fileAmount then
		return num
	else
		return 1
	end
end

local function saveWallpaperIndex(wallPaperIndex)
	local cache = io.open(wallPaperCache, "w")

	if not cache then
		return false
	end

	cache:write(tostring(wallPaperIndex))
	cache:close()
end

local function exec_cmd(cmd)
	if isHypr then
		hl.exec_cmd(cmd)
	else
		os.execute(cmd)
	end
end

local function file_exists(path)
	local file = io.open(path, "r")
	if file then
		file:close()
		return true
	else
		return false
	end
end

local function setWallpaper(wallPapers)
	local wallpaperPath = string.format("%s/%s", wallPaperFolder, wallPapers[currentWallPaper])

	if file_exists(wallpaperPath) then
		exec_cmd(
			"awww img " .. wallpaperPath .. " --transition-type fade --transition-duration 2.5 --transition-fps 30"
		)
		exec_cmd("notify-send 'Set wallpaper -> " .. currentWallPaper .. "'")
	else
		exec_cmd("notify-send 'Failed to set wallpaper -> " .. currentWallPaper .. "'")
	end
end

function wallPaperManager.init()
	currentWallPaper = loadWallpaperIndex(#getWallPapers(wallPaperFolder))
	setWallpaper()
end

function wallPaperManager.changeWallpaper()
	currentWallPaper = loadWallpaperIndex(#getWallPapers(wallPaperFolder))

	if currentWallPaper + 1 <= #getWallPapers(wallPaperFolder) then
		currentWallPaper = currentWallPaper + 1
	else
		currentWallPaper = 1
	end

	saveWallpaperIndex(currentWallPaper)
	setWallpaper(getWallPapers(wallPaperFolder))
end

if arg and #arg > 0 then
	local action = arg[1]

	if wallPaperManager[action] then
		isHypr = false
		wallPaperManager[action]()
	end
end

return wallPaperManager
