repeat task.wait() until game:IsLoaded()
if shared.vape then
	if shared.vape.Loaded == false and type(shared.vape.Load) == 'function' then return end
	if type(shared.vape.Uninject) == 'function' then
		shared.vape:Uninject()
	end
	shared.vape = nil
end

local vape
local lplr = cloneref(game:GetService('Players')).LocalPlayer

local loadstring = function(...)
	local res, err = loadstring(...)
	if err and vape then
		lplr:Kick(('Failed to load Inhaler : '..tostring(err)):sub(1, 300))
	end
	return res
end
local queue_on_teleport = queue_on_teleport or function() end
local isfile = isfile or function(file)
	local suc, res = pcall(function()
		return readfile(file)
	end)
	return suc and res ~= nil and res ~= ''
end
local delfile = delfile or function(file)
	writefile(file, '')
end
local cloneref = cloneref or function(obj)
	return obj
end
local playersService = cloneref(game:GetService('Players'))

local function downloadFile(path, func)
	if not isfile(path) or readfile(path) == '' then
		local suc, res = pcall(function()
			local commit = isfile('InhalerV4/profiles/commit.txt') and readfile('InhalerV4/profiles/commit.txt') or 'main'
			return game:HttpGet('https://raw.githubusercontent.com/zdniel12/femtanyl/'..commit..'/compiled/'..select(1, path:gsub('InhalerV4/', '')), true)
		end)
		if not suc or res == '404: Not Found' then
			error(res)
		end
		if path:find('.lua') then
			res = '--This watermark is used to delete the file if its cached, remove it to make the file persist after inhaler updates.\n'..res
		end
		writefile(path, res)
	end
	return (func or readfile)(path)
end

local function finishLoading()
	vape.Init = nil
	vape:Load()
	local function saveBeforeExit()
		if vape and type(vape.Save) == 'function' then
			pcall(function()
				vape:Save(nil, true)
			end)
		end
	end
	pcall(function()
		game:BindToClose(saveBeforeExit)
	end)
	vape:Clean(playersService.PlayerRemoving:Connect(function(player)
		if player == playersService.LocalPlayer then
			saveBeforeExit()
		end
	end))
	task.spawn(function()
		repeat
			saveBeforeExit()
			task.wait(2)
		until not vape.Loaded
	end)

	local teleportedServers
	vape:Clean(playersService.LocalPlayer.OnTeleport:Connect(function()
		saveBeforeExit()
		if (not teleportedServers) and (not shared.VapeIndependent) then
			teleportedServers = true
			local teleportScript = [[
				shared.vapereload = true
				if shared.VapeDeveloper then
					loadstring(readfile('InhalerV4/loader.lua'), 'loader')()
				else
					loadstring(game:HttpGet('https://raw.githubusercontent.com/zdniel12/femtanyl/'..readfile('InhalerV4/profiles/commit.txt')..'/compiled/loader.lua', true), 'loader')()
				end
			]]

			if shared.VapeDeveloper then
				teleportScript = 'shared.VapeDeveloper = true\n'..teleportScript
			end

			if shared.VapeCustomProfile then
				teleportScript = 'shared.VapeCustomProfile = "'..shared.VapeCustomProfile..'"\n'..teleportScript
			end

			queue_on_teleport(teleportScript)
		end
	end))

	if not shared.vapereload then
		if not vape.Categories then return end
		if vape.Settings.GUI.Options['GUI bind indicator'].Enabled then
			vape:CreateNotification('Finished Loading', vape.VapeButton and 'Press the button in the top right to open GUI' or 'Press '..table.concat(vape.GUIBind.Keys, ' + '):upper()..' to open GUI', 5)
		end
	end
end

if not isfile('InhalerV4/profiles/gui.txt') then
	writefile('InhalerV4/profiles/gui.txt', 'new')
end
local gui = 'new'--readfile('InhalerV4/profiles/gui.txt')

if not isfolder('InhalerV4/assets/'..gui) then
	makefolder('InhalerV4/assets/'..gui)
end
local guiPath = 'InhalerV4/guis/'..gui..'.lua'
if isfile(guiPath) then
	pcall(delfile, guiPath)
end
vape = loadstring(downloadFile(guiPath), 'gui')()
if type(vape) ~= 'table' or type(vape.Load) ~= 'function' then
	error('The downloaded GUI is incompatible with main.lua. Clear InhalerV4/guis/new.lua and retry.')
end
shared.vape = vape

if not shared.VapeIndependent then
	loadstring(downloadFile('InhalerV4/games/universal.lua'), 'universal')()
	if isfile('InhalerV4/games/'..game.PlaceId..'.lua') then
		loadstring(readfile('InhalerV4/games/'..game.PlaceId..'.lua'), tostring(game.PlaceId))(...)
	else
		if not shared.VapeDeveloper then
			local success, data = pcall(downloadFile, 'InhalerV4/games/'..game.PlaceId..'.lua')
			if success then
				loadstring(data, tostring(game.PlaceId))(...)
			end
		end
	end
	finishLoading()
else
	vape.Init = finishLoading
	return vape
end
