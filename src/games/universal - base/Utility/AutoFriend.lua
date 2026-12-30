local AutoFriend
local Keywords
local playersService = cloneref(game:GetService('Players'))
local friends = vape.Categories.Friends
local connections = {}
local aliasConnections = {}

local function normalizeKeyword(keyword)
	return string.lower(tostring(keyword):match('^%s*(.-)%s*$') or '')
end

local function matchesAlias(player)
	local alias = string.lower(player.DisplayName or player.Name)
	for _, keyword in Keywords.ListEnabled do
		local normalized = normalizeKeyword(keyword)
		if normalized ~= '' and alias:find(normalized, 1, true) then
			return true
		end
	end
end

local function addFriend(player)
	if player == lplr or not matchesAlias(player) then return end

	if not table.find(friends.List, player.Name) then
		table.insert(friends.List, player.Name)
	end
	if not table.find(friends.ListEnabled, player.Name) then
		table.insert(friends.ListEnabled, player.Name)
		friends.Update:Fire()
	end
end

local function trackPlayer(player)
	addFriend(player)
	if not aliasConnections[player] then
		aliasConnections[player] = player:GetPropertyChangedSignal('DisplayName'):Connect(function()
			addFriend(player)
		end)
	end
end

local function untrackPlayer(player)
	local connection = aliasConnections[player]
	if connection then
		connection:Disconnect()
		aliasConnections[player] = nil
	end
end

local function clearConnections()
	for _, connection in connections do
		connection:Disconnect()
	end
	table.clear(connections)
	for player, connection in aliasConnections do
		connection:Disconnect()
		aliasConnections[player] = nil
	end
end

local function scanPlayers()
	if not AutoFriend.Enabled then return end
	for _, player in playersService:GetPlayers() do
		trackPlayer(player)
	end
end

AutoFriend = vape.Categories.Utility:CreateModule({
	Name = 'AutoFriend',
	ArrayListConfig = true,
	Tooltip = 'Automatically adds players whose display names contain one of your enabled keywords.',
	ExtraText = function()
		local keywords = {}
		if Keywords then
			for _, keyword in Keywords.ListEnabled do
				local normalized = string.upper(normalizeKeyword(keyword))
				if normalized ~= '' then
					table.insert(keywords, normalized)
				end
			end
		end
		return #keywords > 0 and '('..table.concat(keywords, ', ')..')' or ''
	end,
	Function = function(callback)
		clearConnections()
		if callback then
			table.insert(connections, playersService.PlayerAdded:Connect(trackPlayer))
			table.insert(connections, playersService.PlayerRemoving:Connect(untrackPlayer))
			scanPlayers()
		end
	end
})

Keywords = AutoFriend:CreateTextList({
	Name = 'Keywords',
	Tooltip = 'Add each keyword separately. Matching ignores case and requires the letters to be consecutive in the display name.',
	Color = Color3.fromRGB(0, 255, 0),
	Function = function()
		scanPlayers()
		if AutoFriend.Enabled then
			vape:UpdateTextGUI()
		end
	end
})

vape:Clean(clearConnections)
