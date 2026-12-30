local Piercing
local modified = {}
local tracked = {}
local trackedCharacters = {}

local function isFriendEntity(entity)
	return entity.Player and table.find(vape.Categories.Friends.ListEnabled, entity.Player.Name) ~= nil
end

local function apply(item)
	if not item.Parent then return end

	if item:IsA('BasePart') then
		if not modified[item] then
			modified[item] = {
				CanCollide = item.CanCollide,
				CanQuery = item.CanQuery,
				CanTouch = item.CanTouch,
				LocalTransparencyModifier = item.LocalTransparencyModifier,
				Type = 'BasePart'
			}
		end
		if item.LocalTransparencyModifier ~= 1 then item.LocalTransparencyModifier = 1 end
		if item.CanCollide then item.CanCollide = false end
		if item.CanQuery then item.CanQuery = false end
		if item.CanTouch then item.CanTouch = false end
	elseif item:IsA('Humanoid') then
		if not modified[item] then
			modified[item] = {
				DisplayDistanceType = item.DisplayDistanceType,
				HealthDisplayDistance = item.HealthDisplayDistance,
				NameDisplayDistance = item.NameDisplayDistance,
				Type = 'Humanoid'
			}
		end
		if item.DisplayDistanceType ~= Enum.HumanoidDisplayDistanceType.None then
			item.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		end
		if item.HealthDisplayDistance ~= 0 then item.HealthDisplayDistance = 0 end
		if item.NameDisplayDistance ~= 0 then item.NameDisplayDistance = 0 end
	elseif item:IsA('Decal') or item:IsA('Texture') then
		if not modified[item] then modified[item] = {Transparency = item.Transparency, Type = 'Transparency'} end
		if item.Transparency ~= 1 then item.Transparency = 1 end
	elseif item:IsA('BillboardGui') or item:IsA('SurfaceGui') or item:IsA('ParticleEmitter') or item:IsA('Trail') or item:IsA('Beam') or item:IsA('Highlight') or item:IsA('Fire') or item:IsA('Smoke') or item:IsA('Sparkles') then
		if not modified[item] then modified[item] = {Enabled = item.Enabled, Type = 'Enabled'} end
		if item.Enabled then item.Enabled = false end
	end
end

local function restore(item, data)
	if not item.Parent then return end
	if data.Type == 'BasePart' then
		item.LocalTransparencyModifier = data.LocalTransparencyModifier
		item.CanCollide = data.CanCollide
		item.CanQuery = data.CanQuery
		item.CanTouch = data.CanTouch
	elseif data.Type == 'Humanoid' then
		item.DisplayDistanceType = data.DisplayDistanceType
		item.HealthDisplayDistance = data.HealthDisplayDistance
		item.NameDisplayDistance = data.NameDisplayDistance
	elseif data.Type == 'Transparency' then
		item.Transparency = data.Transparency
	else
		item.Enabled = data.Enabled
	end
end

local function restoreAll()
	for item, data in modified do
		restore(item, data)
	end
	table.clear(modified)
end

local function untrackCharacter(character)
	local state = trackedCharacters[character]
	if not state then return end
	state.Connection:Disconnect()
	for item in state.Items do
		local data = modified[item]
		if data then
			restore(item, data)
			modified[item] = nil
		end
	end
	trackedCharacters[character] = nil
end

local function trackEntity(entity)
	local character = entity.Character
	if not isFriendEntity(entity) or not character or trackedCharacters[character] then return end

	local state = {Items = {}}
	trackedCharacters[character] = state
	state.Connection = character.DescendantAdded:Connect(function(item)
		if Piercing and Piercing.Enabled and isFriendEntity(entity) then
			state.Items[item] = true
			apply(item)
		end
	end)
	task.spawn(function()
		for index, item in character:GetDescendants() do
			if trackedCharacters[character] ~= state then return end
			state.Items[item] = true
			apply(item)
			if index % 40 == 0 then
				task.wait()
			end
		end
	end)
end

local function refreshFriends()
	local activeCharacters = {}
	for _, entity in entitylib.List do
		if isFriendEntity(entity) and entity.Character then
			activeCharacters[entity.Character] = true
			trackEntity(entity)
		end
	end
	for character in trackedCharacters do
		if not activeCharacters[character] then
			untrackCharacter(character)
		end
	end
end

local function disconnectTracking()
	for _, connection in tracked do
		connection:Disconnect()
	end
	table.clear(tracked)
	for character in trackedCharacters do
		untrackCharacter(character)
	end
end

Piercing = vape.Categories.World:CreateModule({
	Name = 'Piercing',
	ArrayListConfig = true,
	ExtraText = function()
		return '(friends)'
	end,
	Function = function(callback)
		vape.Categories.Friends.Update:Fire()
		if callback then
			refreshFriends()
			tracked[#tracked + 1] = entitylib.Events.EntityAdded:Connect(trackEntity)
			tracked[#tracked + 1] = entitylib.Events.EntityRemoved:Connect(function(entity)
				if entity.Character then
					untrackCharacter(entity.Character)
				end
			end)
			tracked[#tracked + 1] = vape.Categories.Friends.Update.Event:Connect(refreshFriends)
		else
			disconnectTracking()
			restoreAll()
		end
	end,
	Tooltip = 'Hides friends locally and disables their local collision and raycast queries.'
})
