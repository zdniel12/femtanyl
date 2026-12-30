local DynamicIsland = {}
local islandGui
local island
local islandStroke
local nameLabel
local leftCircle
local leftIcon
local leftIconImage
local spinner
local statusCircle
local statusIcon
local spinnerTween
local activeTweens = {}
local connections = {}
local notificationQueue = {}
local notificationGeneration = 0
local isProcessing = false
local isInitialized = false
local overlayEnabled = false
local isExpanded = false

local function cancelTweens()
	for _, activeTween in activeTweens do
		activeTween:Cancel()
	end
	table.clear(activeTweens)
end

local function playTween(object, duration, style, goal)
	local activeTween = tweenService:Create(object, TweenInfo.new(duration, style or Enum.EasingStyle.Quint, Enum.EasingDirection.Out), goal)
	table.insert(activeTweens, activeTween)
	activeTween:Play()
	return activeTween
end

local function stopSpinner()
	if spinnerTween then
		spinnerTween:Cancel()
		spinnerTween = nil
	end
	if spinner then
		spinner.Rotation = 0
		spinner.Visible = false
	end
end

local function getIslandSizes()
	local screenWidth = islandGui and islandGui.AbsoluteSize.X or 0
	if screenWidth < 1 then
		screenWidth = 400
	end

	local availableWidth = math.max(screenWidth - 24, 112)
	return math.min(146, availableWidth), math.min(288, availableWidth)
end

local function setIslandState(expanded, hideAfter, instant)
	if not isInitialized or not island then return end

	cancelTweens()
	isExpanded = expanded
	local compactWidth, expandedWidth = getIslandSizes()
	local width = expanded and expandedWidth or compactWidth
	local height = expanded and 50 or 36
	local top = expanded and 7 or 9
	local backgroundTransparency = hideAfter and 1 or (expanded and 0.02 or 0.08)
	local labelTransparency = hideAfter and 1 or 0
	local strokeTransparency = hideAfter and 1 or (expanded and 0.48 or 0.7)

	if expanded then
		nameLabel.Position = UDim2.fromOffset(46, 0)
		nameLabel.Size = UDim2.new(1, statusCircle.Visible and -88 or -58, 1, 0)
		nameLabel.TextXAlignment = Enum.TextXAlignment.Left
		leftCircle.Position = UDim2.fromOffset(8, 9)
		statusCircle.Position = UDim2.new(1, -40, 0, 9)
	else
		nameLabel.Position = UDim2.fromOffset(0, 0)
		nameLabel.Size = UDim2.fromScale(1, 1)
		nameLabel.TextXAlignment = Enum.TextXAlignment.Center
		leftCircle.Visible = false
		statusCircle.Visible = false
	end

	local goal = {
		BackgroundTransparency = backgroundTransparency,
		Position = UDim2.new(0.5, 0, 0, top),
		Size = UDim2.fromOffset(width, height)
	}

	if instant then
		for property, value in goal do
			island[property] = value
		end
		nameLabel.TextTransparency = labelTransparency
		islandStroke.Transparency = strokeTransparency
		return
	end

	local duration = expanded and 0.28 or 0.22
	playTween(island, duration, Enum.EasingStyle.Quint, goal)
	playTween(nameLabel, duration * 0.8, Enum.EasingStyle.Quad, {TextTransparency = labelTransparency})
	playTween(islandStroke, duration, Enum.EasingStyle.Quad, {Transparency = strokeTransparency})
end

local function resetToBrand()
	stopSpinner()
	nameLabel.Text = 'femtanyl'
	nameLabel.TextColor3 = Color3.fromHSV(vape.GUIColor.Hue, vape.GUIColor.Sat, vape.GUIColor.Value)
	leftIcon.Text = ''
	leftIcon.Visible = false
	leftIconImage.Image = ''
	leftIconImage.Visible = false
	statusIcon.Text = ''
	leftCircle.Visible = false
	statusCircle.Visible = false
	statusCircle.BackgroundColor3 = Color3.fromRGB(30, 30, 34)
end

local function setCompactVisible()
	if not isInitialized or not islandGui or not overlayEnabled then return end

	notificationGeneration += 1
	isProcessing = false
	table.clear(notificationQueue)
	cancelTweens()
	resetToBrand()
	islandGui.Enabled = true
	island.Visible = true
	island.BackgroundTransparency = 0.08
	nameLabel.TextTransparency = 0
	islandStroke.Transparency = 0.7
	setIslandState(false, false, true)
end

local function showNotification(text, duration, icon, status)
	if not isInitialized or not overlayEnabled then return false end

	stopSpinner()
	cancelTweens()
	islandGui.Enabled = true
	island.Visible = true
	island.BackgroundTransparency = 0.08
	nameLabel.TextTransparency = 0
	islandStroke.Transparency = 0.7
	nameLabel.Text = text
	nameLabel.TextColor3 = Color3.fromHSV(vape.GUIColor.Hue, vape.GUIColor.Sat, vape.GUIColor.Value)

	leftCircle.Visible = true
	leftCircle.BackgroundTransparency = 0
	leftIcon.Text = ''
	leftIcon.Visible = false
	leftIconImage.Image = ''
	leftIconImage.Visible = false
	if type(icon) == 'string' and icon ~= '' then
		if string.match(icon, '^rbxassetid://') or string.match(icon, '^rbxthumb://') then
			leftIconImage.Image = icon
			leftIconImage.Visible = true
		else
			leftIcon.Text = icon
			leftIcon.Visible = true
		end
	end

	statusCircle.Visible = status ~= nil
	if status then
		statusCircle.BackgroundColor3 = status.Enabled and Color3.fromRGB(15, 145, 105) or Color3.fromRGB(185, 48, 57)
		statusIcon.Text = status.Enabled and '✓' or '×'
	else
		statusCircle.BackgroundColor3 = Color3.fromRGB(30, 30, 34)
		statusIcon.Text = ''
	end

	spinner.Visible = true
	spinner.Rotation = 0
	spinnerTween = tweenService:Create(spinner, TweenInfo.new(0.65, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1), {
		Rotation = 360
	})
	spinnerTween:Play()
	setIslandState(true, false, false)
	return true
end

local function processQueue()
	if isProcessing or not isInitialized then return end

	isProcessing = true
	local currentGeneration = notificationGeneration
	-- Keep notifications in order and ignore delayed work after Hide or Destroy.
	task.spawn(function()
		while currentGeneration == notificationGeneration and isInitialized and overlayEnabled and #notificationQueue > 0 do
			local notification = table.remove(notificationQueue, 1)
			if showNotification(notification.Text, notification.Duration, notification.Icon, notification.Status) then
				task.wait(notification.Duration)
			end

			if currentGeneration ~= notificationGeneration or not isInitialized or not overlayEnabled then break end
			resetToBrand()
			setIslandState(false, false, false)
			task.wait(0.24)
		end

		if currentGeneration == notificationGeneration then
			isProcessing = false
		end
	end)
end

function DynamicIsland.Init(playerGui, colonPlayerGui)
	if playerGui == DynamicIsland then
		playerGui = colonPlayerGui
	end
	DynamicIsland.Destroy()

	local parent = playerGui or gui.Parent
	if typeof(parent) ~= 'Instance' then
		warn('DynamicIsland:Init expected a PlayerGui or GUI parent')
		return false
	end

	islandGui = Instance.new('ScreenGui')
	islandGui.Name = 'FemtanylDynamicIsland'
	islandGui.DisplayOrder = gui.DisplayOrder + 2
	islandGui.ResetOnSpawn = false
	islandGui.ZIndexBehavior = Enum.ZIndexBehavior.Global
	-- DeviceSafeInsets keeps the top capsule clear of notches and Roblox's top bar.
	pcall(function()
		islandGui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	end)
	islandGui.Enabled = false
	islandGui.Parent = parent

	island = Instance.new('Frame')
	island.AnchorPoint = Vector2.new(0.5, 0)
	island.BackgroundColor3 = Color3.fromRGB(8, 8, 10)
	island.BackgroundTransparency = 0.08
	island.BorderSizePixel = 0
	island.ClipsDescendants = true
	island.Position = UDim2.new(0.5, 0, 0, 9)
	island.Size = UDim2.fromOffset(146, 36)
	island.Visible = false
	island.Parent = islandGui
	addCorner(island, UDim.new(1, 0))

	islandStroke = Instance.new('UIStroke')
	islandStroke.Color = Color3.fromRGB(52, 52, 57)
	islandStroke.Transparency = 0.7
	islandStroke.Thickness = 1
	islandStroke.Parent = island

	leftCircle = Instance.new('Frame')
	leftCircle.BackgroundColor3 = Color3.fromRGB(20, 20, 23)
	leftCircle.BorderSizePixel = 0
	leftCircle.Position = UDim2.fromOffset(8, 9)
	leftCircle.Size = UDim2.fromOffset(32, 32)
	leftCircle.Visible = false
	leftCircle.Parent = island
	addCorner(leftCircle, UDim.new(1, 0))

	leftIconImage = Instance.new('ImageLabel')
	leftIconImage.AnchorPoint = Vector2.new(0.5, 0.5)
	leftIconImage.BackgroundTransparency = 1
	leftIconImage.Position = UDim2.fromScale(0.5, 0.5)
	leftIconImage.Size = UDim2.fromOffset(18, 18)
	leftIconImage.Visible = false
	leftIconImage.Parent = leftCircle

	leftIcon = Instance.new('TextLabel')
	leftIcon.AnchorPoint = Vector2.new(0.5, 0.5)
	leftIcon.BackgroundTransparency = 1
	leftIcon.FontFace = uipallet.FontSemiBold
	leftIcon.Position = UDim2.fromScale(0.5, 0.5)
	leftIcon.Size = UDim2.fromOffset(24, 24)
	leftIcon.TextColor3 = Color3.new(1, 1, 1)
	leftIcon.TextSize = 16
	leftIcon.Visible = false
	leftIcon.Parent = leftCircle

	spinner = Instance.new('Frame')
	spinner.AnchorPoint = Vector2.new(0.5, 0.5)
	spinner.BackgroundTransparency = 1
	spinner.Position = UDim2.fromScale(0.5, 0.5)
	spinner.Size = UDim2.fromOffset(23, 23)
	spinner.Visible = false
	spinner.Parent = leftCircle
	addCorner(spinner, UDim.new(1, 0))
	local spinnerStroke = Instance.new('UIStroke')
	spinnerStroke.Color = Color3.fromRGB(235, 235, 240)
	spinnerStroke.Transparency = 0.45
	spinnerStroke.Thickness = 1.5
	spinnerStroke.Parent = spinner
	local spinnerDot = Instance.new('Frame')
	spinnerDot.BackgroundColor3 = Color3.fromRGB(235, 235, 240)
	spinnerDot.BorderSizePixel = 0
	spinnerDot.Position = UDim2.new(0.5, -2, 0, -1)
	spinnerDot.Size = UDim2.fromOffset(4, 4)
	spinnerDot.Parent = spinner
	addCorner(spinnerDot, UDim.new(1, 0))

	nameLabel = Instance.new('TextLabel')
	nameLabel.BackgroundTransparency = 1
	nameLabel.FontFace = uipallet.FontSemiBold
	nameLabel.Position = UDim2.fromScale(0, 0)
	nameLabel.Size = UDim2.fromScale(1, 1)
	nameLabel.Text = 'femtanyl'
	nameLabel.TextColor3 = Color3.fromHSV(vape.GUIColor.Hue, vape.GUIColor.Sat, vape.GUIColor.Value)
	nameLabel.TextSize = 14
	nameLabel.TextTruncate = Enum.TextTruncate.AtEnd
	nameLabel.TextXAlignment = Enum.TextXAlignment.Center
	nameLabel.Parent = island

	statusCircle = Instance.new('Frame')
	statusCircle.BackgroundColor3 = Color3.fromRGB(30, 30, 34)
	statusCircle.BorderSizePixel = 0
	statusCircle.Position = UDim2.new(1, -40, 0, 9)
	statusCircle.Size = UDim2.fromOffset(32, 32)
	statusCircle.Visible = false
	statusCircle.Parent = island
	addCorner(statusCircle, UDim.new(1, 0))
	statusIcon = Instance.new('TextLabel')
	statusIcon.BackgroundTransparency = 1
	statusIcon.FontFace = uipallet.FontSemiBold
	statusIcon.Size = UDim2.fromScale(1, 1)
	statusIcon.Text = ''
	statusIcon.TextColor3 = Color3.new(1, 1, 1)
	statusIcon.TextSize = 18
	statusIcon.Parent = statusCircle

	isInitialized = true
	setIslandState(false, false, true)
	table.insert(connections, islandGui:GetPropertyChangedSignal('AbsoluteSize'):Connect(function()
		if island and island.Visible then
			setIslandState(isExpanded, false, false)
		end
	end))

	if overlayEnabled then
		setCompactVisible()
	end
	return true
end

function DynamicIsland.Show(text, duration, icon, colonIcon)
	if text == DynamicIsland then
		text, duration, icon = duration, icon, colonIcon
	end
	if not isInitialized then
		warn('DynamicIsland:Show called before Init')
		return false
	end
	if not overlayEnabled then return false end
	if not isProcessing then
		notificationGeneration += 1
	end

	table.insert(notificationQueue, {
		Duration = math.clamp(tonumber(duration) or 2.5, 0.5, 30),
		Icon = icon,
		Text = tostring(text or ''),
		Status = nil
	})
	processQueue()
	return true
end

function DynamicIsland.Hide()
	if not isInitialized then return false end

	notificationGeneration += 1
	isProcessing = false
	table.clear(notificationQueue)
	stopSpinner()
	resetToBrand()
	island.Visible = true
	setIslandState(false, true, false)
	local hideGeneration = notificationGeneration
	task.delay(0.23, function()
		if hideGeneration == notificationGeneration and island then
			island.Visible = false
		end
	end)
	return true
end

function DynamicIsland.Destroy()
	notificationGeneration += 1
	isProcessing = false
	table.clear(notificationQueue)
	stopSpinner()
	cancelTweens()
	for _, connection in connections do
		connection:Disconnect()
	end
	table.clear(connections)
	if islandGui then
		islandGui:Destroy()
	end
	islandGui = nil
	island = nil
	islandStroke = nil
	nameLabel = nil
	leftCircle = nil
	leftIcon = nil
	leftIconImage = nil
	spinner = nil
	statusCircle = nil
	statusIcon = nil
	isInitialized = false
	isExpanded = false
	return true
end

local function notifyModule(name, enabled)
	if not isInitialized or not overlayEnabled then return false end
	if not isProcessing then
		notificationGeneration += 1
	end
	table.insert(notificationQueue, {
		Duration = 2.2,
		Icon = nil,
		Text = tostring(name),
		Status = {Enabled = enabled}
	})
	processQueue()
	return true
end

vape:CreateOverlay({
	Name = 'Dynamic island',
	Icon = getvapeasset('InhalerV4/assets/new/notification.png'),
	Size = UDim2.fromOffset(16, 16),
	Position = UDim2.fromOffset(12, 14),
	Function = function(callback)
		overlayEnabled = callback
		if callback then
			setCompactVisible()
		elseif isInitialized then
			DynamicIsland:Hide()
		end
	end
})

vape.DynamicIsland = DynamicIsland
DynamicIsland:Init(gui.Parent)

function vape:DynamicIslandNotify(moduleName, enabled)
	return notifyModule(moduleName, enabled)
end

function vape:UpdateDynamicIslandColor(hue, sat, val)
	if nameLabel then
		nameLabel.TextColor3 = Color3.fromHSV(hue, sat, val)
	end
end

vape:UpdateDynamicIslandColor(vape.GUIColor.Hue, vape.GUIColor.Sat, vape.GUIColor.Value)
vape:Clean(function()
	DynamicIsland:Destroy()
end)
