local HeadExpander
local Targets
local Size
local PartType
local Invisible
local modified = {}

local function isFriendEntity(entity)
	return entity.Player and table.find(vape.Categories.Friends.ListEnabled, entity.Player.Name) ~= nil
end

local function restore()
	for part, data in modified do
		if part.Parent then
			part.Size = data.Size
			part.Transparency = data.Transparency
			part.CanCollide = data.CanCollide
			part.Massless = data.Massless
		end
	end
	table.clear(modified)
end

local function restoreEntity(entity)
	if not entity.Character then return end
	for part, data in modified do
		if part.Parent and part:IsDescendantOf(entity.Character) then
			part.Size = data.Size
			part.Transparency = data.Transparency
			part.CanCollide = data.CanCollide
			part.Massless = data.Massless
			modified[part] = nil
		end
	end
end

HeadExpander = vape.Categories.Combat:CreateModule({
	Name = 'Head Expander',
	Function = function(callback)
		if callback then
			repeat
				for _, entity in entitylib.List do
					if isFriendEntity(entity) then
						restoreEntity(entity)
					else
						if (Targets.Players.Enabled and entity.Player) or (Targets.NPCs.Enabled and entity.NPC) then
							local parts = {}
							if PartType.Value == 'Root Part' then
								if entity.RootPart then table.insert(parts, entity.RootPart) end
							elseif PartType.Value == 'Head Only' then
								if entity.Head then table.insert(parts, entity.Head) end
							else
								for _, part in entity.Character:GetChildren() do
									if part:IsA('BasePart') and part ~= entity.RootPart then table.insert(parts, part) end
								end
							end
							for _, part in parts do
								if not modified[part] then
									modified[part] = {Size = part.Size, Transparency = part.Transparency, CanCollide = part.CanCollide, Massless = part.Massless}
								end
								part.Size = Vector3.new(Size.Value, Size.Value, Size.Value)
								part.Transparency = Invisible.Enabled and 1 or 0.5
								part.CanCollide = false
								part.Massless = true
							end
						end
					end
				end
				task.wait()
			until not HeadExpander.Enabled
		else
			restore()
		end
	end,
	Tooltip = 'Expands selected parts of target characters.'
})
Targets = HeadExpander:CreateTargets({
	Players = true
})
Size = HeadExpander:CreateSlider({
	Name = 'Size',
	Min = 1,
	Max = 12,
	Default = 5,
	Decimal = 1,
	Suffix = function(val)
		return val == 1 and 'stud' or 'studs'
	end
})
PartType = HeadExpander:CreateDropdown({
	Name = 'Type',
	List = {'Full Body', 'Root Part', 'Head Only'}
})
Invisible = HeadExpander:CreateToggle({
	Name = 'Invisible',
	Default = true
})
