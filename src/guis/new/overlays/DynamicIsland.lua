local DynamicIsland
local islandGui
local island
local nameLabel
local leftCircle
local idleDot
local spinner
local statusCircle
local statusIcon
local spinnerTween
local notificationSequence = 0

DynamicIsland = vape:CreateOverlay({
	Name = 'Dynamic island',
	Icon = getvapeasset('InhalerV4/assets/new/notification.png'),
	Size = UDim2.fromOffset(16, 16),
	Position = UDim2.fromOffset(12, 14),
	Function = function(callback)
		if island then
			island.Visible = callback
			if not callback then
				notificationSequence += 1
				if spinnerTween then
					spinnerTween:Cancel()
					spinnerTween = nil
				end
				nameLabel.Text = 'femtanyl'
				idleDot.Visible = true
				spinner.Visible = false
				statusCircle.BackgroundColor3 = Color3.fromRGB(30, 30, 34)
				statusIcon.Text = ''
			end
		end
	end
})

islandGui = Instance.new('ScreenGui')
islandGui.Name = 'FemtanylDynamicIsland'
islandGui.DisplayOrder = gui.DisplayOrder + 2
islandGui.IgnoreGuiInset = true
islandGui.ResetOnSpawn = false
islandGui.ZIndexBehavior = Enum.ZIndexBehavior.Global
islandGui.Parent = gui.Parent
vape:Clean(function()
	if spinnerTween then
		spinnerTween:Cancel()
		spinnerTween = nil
	end
	islandGui:Destroy()
end)

island = Instance.new('Frame')
island.AnchorPoint = Vector2.new(0.5, 0)
island.BackgroundColor3 = Color3.fromRGB(8, 8, 10)
island.BorderSizePixel = 0
island.Position = UDim2.new(0.5, 0, 0, 10)
island.Size = UDim2.fromOffset(202, 44)
island.Visible = false
island.Parent = islandGui
addCorner(island, UDim.new(1, 0))
local islandStroke = Instance.new('UIStroke')
islandStroke.Color = Color3.fromRGB(52, 52, 57)
islandStroke.Transparency = 0.25
islandStroke.Thickness = 1
islandStroke.Parent = island

leftCircle = Instance.new('Frame')
leftCircle.BackgroundColor3 = Color3.fromRGB(20, 20, 23)
leftCircle.BorderSizePixel = 0
leftCircle.Position = UDim2.fromOffset(7, 7)
leftCircle.Size = UDim2.fromOffset(30, 30)
leftCircle.Parent = island
addCorner(leftCircle, UDim.new(1, 0))

idleDot = Instance.new('Frame')
idleDot.AnchorPoint = Vector2.new(0.5, 0.5)
idleDot.BackgroundColor3 = Color3.fromRGB(105, 105, 110)
idleDot.BorderSizePixel = 0
idleDot.Position = UDim2.fromScale(0.5, 0.5)
idleDot.Size = UDim2.fromOffset(5, 5)
idleDot.Parent = leftCircle
addCorner(idleDot, UDim.new(1, 0))

spinner = Instance.new('Frame')
spinner.BackgroundTransparency = 1
spinner.Position = UDim2.fromOffset(7, 7)
spinner.Size = UDim2.fromOffset(16, 16)
spinner.Visible = false
spinner.Parent = leftCircle
local spinnerTrack = Instance.new('Frame')
spinnerTrack.BackgroundTransparency = 1
spinnerTrack.Size = UDim2.fromScale(1, 1)
spinnerTrack.Parent = spinner
addCorner(spinnerTrack, UDim.new(1, 0))
local spinnerStroke = Instance.new('UIStroke')
spinnerStroke.Color = Color3.fromRGB(95, 95, 100)
spinnerStroke.Transparency = 0.45
spinnerStroke.Thickness = 1
spinnerStroke.Parent = spinnerTrack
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
nameLabel.Position = UDim2.fromOffset(42, 0)
nameLabel.Size = UDim2.fromOffset(118, 44)
nameLabel.Text = 'femtanyl'
nameLabel.TextColor3 = Color3.fromHSV(vape.GUIColor.Hue, vape.GUIColor.Sat, vape.GUIColor.Value)
nameLabel.TextSize = 14
nameLabel.TextTruncate = Enum.TextTruncate.AtEnd
nameLabel.Parent = island

statusCircle = Instance.new('Frame')
statusCircle.BackgroundColor3 = Color3.fromRGB(30, 30, 34)
statusCircle.BorderSizePixel = 0
statusCircle.Position = UDim2.fromOffset(165, 7)
statusCircle.Size = UDim2.fromOffset(30, 30)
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

function vape:DynamicIslandNotify(moduleName, enabled)
	if not DynamicIsland.Button.Enabled then return end

	notificationSequence += 1
	local currentSequence = notificationSequence
	if spinnerTween then
		spinnerTween:Cancel()
	end

	nameLabel.Text = moduleName
	statusCircle.BackgroundColor3 = enabled and Color3.fromRGB(15, 145, 105) or Color3.fromRGB(185, 48, 57)
	statusIcon.Text = enabled and '✓' or '×'
	idleDot.Visible = false
	spinner.Visible = true
	spinner.Rotation = 0
	spinnerTween = tweenService:Create(spinner, TweenInfo.new(0.65, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1), {
		Rotation = 360
	})
	spinnerTween:Play()

	task.delay(2.2, function()
		if currentSequence ~= notificationSequence then return end
		if spinnerTween then
			spinnerTween:Cancel()
			spinnerTween = nil
		end

		spinner.Visible = false
		spinner.Rotation = 0
		idleDot.Visible = true
		statusCircle.BackgroundColor3 = Color3.fromRGB(30, 30, 34)
		statusIcon.Text = ''
		nameLabel.Text = 'femtanyl'
	end)
end

function vape:UpdateDynamicIslandColor(hue, sat, val)
	nameLabel.TextColor3 = Color3.fromHSV(hue, sat, val)
end

vape:UpdateDynamicIslandColor(vape.GUIColor.Hue, vape.GUIColor.Sat, vape.GUIColor.Value)
