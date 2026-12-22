local musicManager = {}

local openPlayerPath = "/home/gear/.local/bin/OpenPlayer"

function musicManager.open_openPlayer()
	os.execute(openPlayerPath)
	os.execute("notify-send 'OpenPlayer Launched'")
end

if arg and #arg > 0 then
	local action = arg[1]

	if musicManager[action] then
		musicManager[action]()
	end
end

return musicManager
