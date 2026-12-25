local Hitbox
local Targets
local Expand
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
		end
	end
	table.clear(modified)
end

Hitbox = vape.Categories.Blatant:CreateModule({
	Name = 'Hitbox',
	Function = function(callback)
		if callback then
			repeat
				for _, entity in entitylib.List do
					if not isFriendEntity(entity) then
						if (Targets.Players.Enabled and entity.Player) or (Targets.NPCs.Enabled and entity.NPC) then
							local part = entity.RootPart
							if part then
								if not modified[part] then
									modified[part] = {Size = part.Size, Transparency = part.Transparency, CanCollide = part.CanCollide}
									part.Transparency = 1
									part.CanCollide = false
								end
								part.Size = Vector3.new(Expand.Value, Expand.Value, Expand.Value)
							end
						end
					end
				end
				task.wait()
			until not Hitbox.Enabled
		else
			restore()
		end
	end,
	Tooltip = 'Expands the target root part.'
})
Targets = Hitbox:CreateTargets({
	Players = true
})
Expand = Hitbox:CreateSlider({
	Name = 'Size',
	Min = 1,
	Max = 12,
	Default = 6,
	Decimal = 1,
	Suffix = function(val)
		return val == 1 and 'stud' or 'studs'
	end
})
