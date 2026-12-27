local component = {}
local friends = vape.Categories.Friends
local playersService = cloneref(game:GetService('Players'))

local window = Instance.new('Frame')
window.BackgroundColor3 = uipallet.Main
window.Position = UDim2.new(0.5, -350, 0.5, -190)
window.Size = UDim2.fromOffset(700, 380)
window.Name = 'FriendsGUI'
window.Visible = false
window.Parent = scaledgui
table.insert(vape.Windows, window)
component.Window = window
addBlur(window)
addCorner(window)
addDragHandler(window)
local modal = Instance.new('TextButton')
modal.BackgroundTransparency = 1
modal.Modal = true
modal.Text = ''
modal.Parent = window
local icon = Instance.new('ImageLabel')
icon.BackgroundTransparency = 1
icon.Image = getvapeasset('InhalerV4/assets/new/friends.png')
icon.ImageColor3 = uipallet.Text
icon.Position = UDim2.fromOffset(18, 11)
icon.Size = UDim2.fromOffset(16, 16)
icon.Parent = window
local close = Instance.new('ImageButton')
close.BackgroundTransparency = 1
close.Image = getvapeasset('InhalerV4/assets/new/min.png')
close.ImageColor3 = color.Light(uipallet.Main, 0.24)
close.Position = UDim2.new(1, -31, 0, 11)
close.Size = UDim2.fromOffset(16, 16)
close.Parent = window
local holder = Instance.new('Frame')
holder.BackgroundColor3 = color.Dark(uipallet.Main, 0.02)
holder.Position = UDim2.new(1, -253, 0, 42)
holder.Size = UDim2.fromOffset(242, 29)
holder.Parent = window
addCorner(holder, UDim.new(0, 4))
local stroke = Instance.new('UIStroke')
stroke.Color = color.Light(uipallet.Main, 0.02)
stroke.Parent = holder
local searchicon = Instance.new('ImageLabel')
searchicon.BackgroundTransparency = 1
searchicon.Image = getvapeasset('InhalerV4/assets/new/search.png')
searchicon.ImageColor3 = color.Light(uipallet.Main, 0.42)
searchicon.Position = UDim2.new(1, -25, 0, 9)
searchicon.Size = UDim2.fromOffset(12, 12)
searchicon.Parent = holder
local box = Instance.new('TextBox')
box.BackgroundTransparency = 1
box.ClearTextOnFocus = false
box.FontFace = uipallet.Font
box.PlaceholderColor3 = color.Dark(uipallet.Text, 0.16)
box.PlaceholderText = 'Search users'
box.Position = UDim2.fromOffset(8, 0)
box.Size = UDim2.new(1, -8, 1, 0)
box.Text = ''
box.TextColor3 = color.Dark(uipallet.Text, 0.16)
box.TextSize = 14
box.TextXAlignment = Enum.TextXAlignment.Left
box.Parent = holder
local children = Instance.new('ScrollingFrame')
children.BackgroundTransparency = 1
children.BorderSizePixel = 0
children.CanvasSize = UDim2.new()
children.Position = UDim2.fromOffset(14, 76)
children.ScrollBarThickness = 2
children.ScrollBarImageTransparency = 0.75
children.Size = UDim2.fromOffset(684, 301)
children.Parent = window
local windowlist = Instance.new('UIGridLayout')
windowlist.CellSize = UDim2.fromOffset(163, 76)
windowlist.CellPadding = UDim2.fromOffset(6, 6)
windowlist.FillDirectionMaxCells = 4
windowlist.SortOrder = Enum.SortOrder.LayoutOrder
windowlist.Parent = children

local entries = {}
local searchedUser
local aliases = {}
local pendingAliases = {}
local lookedUpAliases = {}

local function fetchAlias(name, userId, query)
	if aliases[name] or pendingAliases[name] or lookedUpAliases[name] then return end
	pendingAliases[name] = true
	task.spawn(function()
		local resolvedId = userId
		if not resolvedId then
			local success, result = pcall(playersService.GetUserIdFromNameAsync, playersService, name)
			if success then
				resolvedId = result
			end
		end
		if resolvedId then
			local success, infos = pcall(function()
				return playersService:GetUserInfosByUserIdsAsync({resolvedId})
			end)
			if success and infos[1] then
				aliases[name] = infos[1].DisplayName or name
			end
		end
		aliases[name] = aliases[name] or name
		lookedUpAliases[name] = true
		pendingAliases[name] = nil
		if window.Visible and box.Text:lower() == query then
			component:Refresh()
		end
	end)
end

local function setFriend(name)
	local index = table.find(friends.ListEnabled, name)
	if index then
		table.remove(friends.ListEnabled, index)
	else
		if not table.find(friends.List, name) then
			table.insert(friends.List, name)
		end
		table.insert(friends.ListEnabled, name)
	end
	friends.Update:Fire()
end

local function addPlayerCard(name, userId, displayName)
	if displayName then
		aliases[name] = displayName
	end
	local card = Instance.new('TextButton')
	card.AutoButtonColor = false
	card.BackgroundColor3 = color.Light(uipallet.Main, 0.02)
	card.Text = ''
	card.Parent = children
	addCorner(card, UDim.new(0, 4))
	local avatar = Instance.new('ImageLabel')
	avatar.BackgroundColor3 = color.Dark(uipallet.Main, 0.02)
	avatar.Position = UDim2.fromOffset(8, 8)
	avatar.Size = UDim2.fromOffset(44, 44)
	avatar.Parent = card
	addCorner(avatar, UDim.new(1, 0))
	local alias = Instance.new('TextLabel')
	alias.BackgroundTransparency = 1
	alias.FontFace = uipallet.Font
	alias.Position = UDim2.fromOffset(59, 7)
	alias.Size = UDim2.new(1, -66, 0, 25)
	alias.Text = displayName or name
	alias.TextColor3 = uipallet.Text
	alias.TextSize = 12
	alias.TextTruncate = Enum.TextTruncate.AtEnd
	alias.TextXAlignment = Enum.TextXAlignment.Left
	alias.Parent = card
	local username = Instance.new('TextLabel')
	username.BackgroundTransparency = 1
	username.FontFace = uipallet.Font
	username.Position = UDim2.fromOffset(59, 32)
	username.Size = UDim2.new(1, -66, 0, 20)
	username.Text = name
	username.TextColor3 = table.find(friends.ListEnabled, name) and Color3.fromRGB(0, 255, 0) or color.Dark(uipallet.Text, 0.16)
	username.TextSize = 10
	username.TextTruncate = Enum.TextTruncate.AtEnd
	username.TextXAlignment = Enum.TextXAlignment.Left
	username.Parent = card
	task.spawn(function()
		local success, image = pcall(playersService.GetUserThumbnailAsync, playersService, userId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
		if success and avatar.Parent then
			avatar.Image = image
		end
		if not displayName then
			fetchAlias(name, userId, box.Text:lower())
			if aliases[name] and alias.Parent then
				alias.Text = aliases[name]
			end
		end
	end)
	table.insert(entries, {Name = name, Object = card})
	card.MouseButton1Click:Connect(function()
		setFriend(name)
		component:Refresh()
	end)
end

function component:Refresh()
	for _, entry in entries do
		entry.Object:Destroy()
	end
	table.clear(entries)
	local query = box.Text:lower()
	local listed = {}
	for _, player in playersService:GetPlayers() do
		local alias = player.DisplayName or player.Name
		if player ~= playersService.LocalPlayer and alias:lower():find(query, 1, true) then
			listed[player.Name] = true
			addPlayerCard(player.Name, player.UserId, alias)
		end
	end
	for _, name in friends.List do
		if not listed[name] then
			local alias = aliases[name]
			if alias and alias:lower():find(query, 1, true) then
				local success, userId = pcall(playersService.GetUserIdFromNameAsync, playersService, name)
				if success then
					listed[name] = true
					addPlayerCard(name, userId, alias)
				end
			elseif not alias then
				fetchAlias(name, nil, query)
			end
		end
	end
	if searchedUser and not listed[searchedUser.Name] then
		local alias = searchedUser.DisplayName or aliases[searchedUser.Name]
		if alias and alias:lower():find(query, 1, true) then
			addPlayerCard(searchedUser.Name, searchedUser.UserId, alias)
		end
	end
end

box:GetPropertyChangedSignal('Text'):Connect(function()
	searchedUser = nil
	component:Refresh()
end)

box.FocusLost:Connect(function(enter)
	if not enter or box.Text == '' then return end
	local name = box.Text
	task.spawn(function()
		local success, userId = pcall(playersService.GetUserIdFromNameAsync, playersService, name)
		if success then
			local alias
			local infoSuccess, infos = pcall(function()
				return playersService:GetUserInfosByUserIdsAsync({userId})
			end)
			if infoSuccess and infos[1] then
				alias = infos[1].DisplayName or name
				aliases[name] = alias
			end
			searchedUser = {Name = name, UserId = userId, DisplayName = alias or name}
			component:Refresh()
		end
	end)
end)

close.MouseButton1Click:Connect(function()
	if friends.Button.Enabled then
		friends.Button:Toggle()
	else
		window.Visible = false
		clickgui.Visible = true
	end
end)

close.MouseEnter:Connect(function()
	close.ImageColor3 = color.Light(uipallet.Main, 0.37)
end)

close.MouseLeave:Connect(function()
	close.ImageColor3 = color.Light(uipallet.Main, 0.24)
end)

holder.MouseEnter:Connect(function()
	tween:Tween(stroke, uipallet.Tween, {
		Color = color.Light(uipallet.Main, 0.0875)
	})
end)

holder.MouseLeave:Connect(function()
	tween:Tween(stroke, uipallet.Tween, {
		Color = color.Light(uipallet.Main, 0.02)
	})
end)


vape:Clean(friends.Update.Event:Connect(function()
	component:Refresh()
end))


vape:Clean(playersService.PlayerAdded:Connect(function()
	component:Refresh()
end))

vape:Clean(playersService.PlayerRemoving:Connect(function()
	component:Refresh()
end))

vape:Clean(window:GetPropertyChangedSignal('Visible'):Connect(function()
	vape:UpdateGUI()
	if window.Visible then
		component:Refresh()
	end
end))

windowlist:GetPropertyChangedSignal('AbsoluteContentSize'):Connect(function()
	if vape.ThreadFix then
		setthreadidentity(8)
	end

	children.CanvasSize = UDim2.fromOffset(0, windowlist.AbsoluteContentSize.Y / scale.Scale)
end)

vape.FriendsWindow = component

return component
