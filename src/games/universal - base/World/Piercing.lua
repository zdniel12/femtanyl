local Piercing
local modified = {}
local tracked = {}
local characterConnections = {}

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
		item.LocalTransparencyModifier = 1
		item.CanCollide = false
		item.CanQuery = false
		item.CanTouch = false
	elseif item:IsA('Humanoid') then
		if not modified[item] then
			modified[item] = {DisplayDistanceType = item.DisplayDistanceType, Type = 'Humanoid'}
		end
		item.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	elseif item:IsA('Decal') or item:IsA('Texture') then
		if not modified[item] then modified[item] = {Transparency = item.Transparency, Type = 'Transparency'} end
		item.Transparency = 1
	elseif item:IsA('BillboardGui') or item:IsA('SurfaceGui') or item:IsA('ParticleEmitter') or item:IsA('Trail') or item:IsA('Beam') or item:IsA('Highlight') or item:IsA('Fire') or item:IsA('Smoke') or item:IsA('Sparkles') then
		if not modified[item] then modified[item] = {Enabled = item.Enabled, Type = 'Enabled'} end
		item.Enabled = false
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

local function refresh()
	local active = {}
	local activeCharacters = {}
	for _, entity in entitylib.List do
		if isFriendEntity(entity) and entity.Character then
			activeCharacters[entity.Character] = entity
			for _, item in entity.Character:GetDescendants() do
				active[item] = true
				apply(item)
			end
		end
	end
	for character, entity in activeCharacters do
		if not characterConnections[character] then
			characterConnections[character] = character.DescendantAdded:Connect(function(item)
				if Piercing and Piercing.Enabled and isFriendEntity(entity) then
					apply(item)
				end
			end)
		end
	end
	for character, connection in characterConnections do
		if not activeCharacters[character] then
			connection:Disconnect()
			characterConnections[character] = nil
		end
	end
	for item, data in modified do
		if not active[item] then
			restore(item, data)
			modified[item] = nil
		end
	end
end

local function disconnectTracking()
	for _, connection in tracked do
		connection:Disconnect()
	end
	table.clear(tracked)
	for character, connection in characterConnections do
		connection:Disconnect()
		characterConnections[character] = nil
	end
end

Piercing = vape.Categories.World:CreateModule({
	Name = 'Piercing',
	Function = function(callback)
		vape.Categories.Friends.Update:Fire()
		if callback then
			refresh()
			tracked[#tracked + 1] = entitylib.Events.EntityAdded:Connect(refresh)
			tracked[#tracked + 1] = entitylib.Events.EntityRemoved:Connect(refresh)
			tracked[#tracked + 1] = vape.Categories.Friends.Update.Event:Connect(refresh)
		else
			disconnectTracking()
			restoreAll()
		end
	end,
	Tooltip = 'Hides friends locally and disables their local collision and raycast queries.'
})
