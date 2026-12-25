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
local colorButton = Instance.new('TextButton')
colorButton.AutoButtonColor = false
colorButton.BackgroundColor3 = color.Light(uipallet.Main, 0.02)
colorButton.FontFace = uipallet.Font
colorButton.Position = UDim2.fromOffset(14, 43)
colorButton.Size = UDim2.fromOffset(122, 25)
colorButton.Text = 'Friend color'
colorButton.TextColor3 = uipallet.Text
colorButton.TextSize = 12
colorButton.Parent = window
addCorner(colorButton, UDim.new(0, 4))
local colorPreview = Instance.new('Frame')
colorPreview.BackgroundColor3 = Color3.fromHSV(friends.Options['Friends color'].Hue, friends.Options['Friends color'].Sat, friends.Options['Friends color'].Value)
colorPreview.Position = UDim2.new(1, -22, 0, 7)
colorPreview.Size = UDim2.fromOffset(12, 12)
colorPreview.Parent = colorButton
addCorner(colorPreview, UDim.new(1, 0))
local entries = {}
local searchedUser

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

local function addPlayerCard(name, userId)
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
	local label = Instance.new('TextLabel')
	label.BackgroundTransparency = 1
	label.FontFace = uipallet.Font
	label.Position = UDim2.fromOffset(59, 7)
	label.Size = UDim2.new(1, -66, 0, 25)
	label.Text = name
	label.TextColor3 = uipallet.Text
	label.TextSize = 12
	label.TextTruncate = Enum.TextTruncate.AtEnd
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = card
	local friend = table.find(friends.ListEnabled, name) ~= nil
	local status = Instance.new('TextLabel')
	status.BackgroundTransparency = 1
	status.FontFace = uipallet.Font
	status.Position = UDim2.fromOffset(59, 32)
	status.Size = UDim2.new(1, -66, 0, 20)
	status.Text = friend and 'Friend' or 'Add friend'
	status.TextColor3 = friend and Color3.fromHSV(friends.Options['Friends color'].Hue, friends.Options['Friends color'].Sat, friends.Options['Friends color'].Value) or color.Dark(uipallet.Text, 0.16)
	status.TextSize = 11
	status.TextXAlignment = Enum.TextXAlignment.Left
	status.Parent = card
	task.spawn(function()
		local success, image = pcall(playersService.GetUserThumbnailAsync, playersService, userId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
		if success and avatar.Parent then
			avatar.Image = image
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
		if player ~= playersService.LocalPlayer and player.Name:lower():find(query, 1, true) then
			listed[player.Name] = true
			addPlayerCard(player.Name, player.UserId)
		end
	end
	for _, name in friends.List do
		if not listed[name] and name:lower():find(query, 1, true) then
			local success, userId = pcall(playersService.GetUserIdFromNameAsync, playersService, name)
			if success then
				addPlayerCard(name, userId)
			end
		end
	end
	if searchedUser and not listed[searchedUser.Name] and searchedUser.Name:lower():find(query, 1, true) then
		addPlayerCard(searchedUser.Name, searchedUser.UserId)
	end
	colorPreview.BackgroundColor3 = Color3.fromHSV(friends.Options['Friends color'].Hue, friends.Options['Friends color'].Sat, friends.Options['Friends color'].Value)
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
			searchedUser = {Name = name, UserId = userId}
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

colorButton.MouseButton1Click:Connect(function()
	if friends.Button.Enabled then
		friends.Button:Toggle()
	else
		window.Visible = false
		clickgui.Visible = true
	end
	friends.Object.Visible = true
	if not friends.Expanded then
		friends:Expand()
	end
	friends.Settings.Visible = true
	friends.Options['Friends color'].Object.Visible = true
end)

vape:Clean(friends.Update.Event:Connect(function()
	component:Refresh()
end))

vape:Clean(friends.ColorUpdate.Event:Connect(function(hue, sat, value)
	colorPreview.BackgroundColor3 = Color3.fromHSV(hue, sat, value)
	component:Refresh()
end))

vape:Clean(playersService.PlayerAdded:Connect(function()
	component:Refresh()
end))

vape:Clean(playersService.PlayerRemoving:Connect(function()
	component:Refresh()
end))

vape:Clean(clickgui:GetPropertyChangedSignal('Visible'):Connect(function()
	if clickgui.Visible and window.Visible then
		window.Visible = false
	end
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
