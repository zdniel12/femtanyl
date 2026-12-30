local Sort
local FontOption
local ColorSlider
local ColorMode
local Scale
local Shadow
local Gradient
local Fade
local FadeDelay
local GradientV4
local Animations
local Watermark
local Background
local BackgroundTransparency
local BackgroundTint
local HideModules
local HideModulesList
local HideRender
local Lowercase
local ShowModuleConfigs
local ModuleConfigMode
local ModuleConfigColor
local CustomText
local CustomTextBox
local CustomTextFont
local CustomTextColor
local CustomTextColorSlider
local ArrayListRoot
local Labels = {}
local FadeTweens = {}
local info = TweenInfo.new(0.3, Enum.EasingStyle.Exponential)

local function clearFadeTweens()
	for _, fadeTween in FadeTweens do
		fadeTween:Cancel()
	end
	table.clear(FadeTweens)
end

local function findValidLabel(labels, index, dir)
	local label = labels[index + dir]
	if label then
		if label.Size ~= UDim2.fromOffset() then
			return label
		else
			return findValidLabel(labels, index + dir, dir)
		end
	end
end

TextGUI = vape:CreateOverlay({
	Name = 'Text GUI',
	Icon = getvapeasset('InhalerV4/assets/new/textgui.png'),
	Size = UDim2.fromOffset(16, 12),
	Position = UDim2.fromOffset(12, 14),
	Function = function(callback)
		if ArrayListRoot then
			ArrayListRoot.Visible = callback
		end
		vape:UpdateTextGUI(true)
	end
})
Sort = TextGUI:CreateDropdown({
	Name = 'Sort',
	List = {'Alphabetical', 'Length'},
	Function = function()
		vape:UpdateTextGUI()
	end
})
FontOption = TextGUI:CreateFont({
	Name = 'Font',
	Default = 'Arimo',
	Function = function()
		vape:UpdateTextGUI()
	end
})
ColorMode = TextGUI:CreateDropdown({
	Name = 'Color Mode',
	List = {'Match GUI color', 'Custom color'},
	Function = function(value)
		ColorSlider.Object.Visible = value == 'Custom color'
		vape:UpdateTextGUI()
	end
})
ColorSlider = TextGUI:CreateColorSlider({
	Name = 'Text GUI color',
	Function = function()
		vape:UpdateGUI()
	end,
	Darker = true,
	Visible = false
})
TextGUI:CreateSlider({
	Name = 'Scale',
	Min = 0,
	Max = 2,
	Decimal = 10,
	Default = 1,
	Function = function(val)
		Scale.Scale = val
		vape:UpdateTextGUI()
	end
})
Shadow = TextGUI:CreateToggle({
	Name = 'Shadow',
	Tooltip = 'Renders shadowed text.',
	Function = function()
		vape:UpdateTextGUI()
	end
})
Gradient = TextGUI:CreateToggle({
	Name = 'Gradient',
	Tooltip = 'Renders a gradient',
	Function = function(callback)
		GradientV4.Object.Visible = callback
		vape:UpdateTextGUI()
	end
})
Fade = TextGUI:CreateToggle({
	Name = 'Color fade',
	Tooltip = 'Moves a lighter shade of the current ArrayList color across each module name.',
	Function = function(enabled)
		FadeDelay.Object.Visible = enabled
		vape:UpdateTextGUI()
	end
})
FadeDelay = TextGUI:CreateSlider({
	Name = 'Fade delay',
	Tooltip = 'Time in seconds for one fade pass. Lower values move the highlight faster.',
	Min = 0.2,
	Max = 5,
	Default = 2,
	Decimal = 10,
	Function = function()
		vape:UpdateTextGUI()
	end,
	Darker = true,
	Visible = false
})
GradientV4 = TextGUI:CreateToggle({
	Name = 'V4 Gradient',
	Function = function()
		vape:UpdateTextGUI()
	end,
	Darker = true,
	Visible = false
})
Animations = TextGUI:CreateToggle({
	Name = 'Animations',
	Tooltip = 'Use animations on text gui',
	Function = function()
		vape:UpdateTextGUI()
	end
})
Watermark = vape.Categories.Render:CreateModule({
	Name = 'Watermark',
	Tooltip = 'Renders the Femtanyl watermark.',
	Function = function()
		vape:UpdateTextGUI()
	end
})
Background = TextGUI:CreateToggle({
	Name = 'Render background',
	Function = function(callback)
		BackgroundTransparency.Object.Visible = callback
		BackgroundTint.Object.Visible = callback
		vape:UpdateTextGUI()
	end
})
BackgroundTransparency = TextGUI:CreateSlider({
	Name = 'Transparency',
	Min = 0,
	Max = 1,
	Default = 0.5,
	Decimal = 10,
	Function = function()
		vape:UpdateTextGUI()
	end,
	Darker = true,
	Visible = false
})
BackgroundTint = TextGUI:CreateToggle({
	Name = 'Tint',
	Function = function()
		vape:UpdateTextGUI()
	end,
	Darker = true,
	Visible = false
})
HideModules = TextGUI:CreateToggle({
	Name = 'Hide modules',
	Tooltip = 'Allows you to blacklist certain modules from being shown.',
	Function = function(enabled)
		HideModulesList.Object.Visible = enabled
		vape:UpdateTextGUI()
	end
})
HideModulesList = TextGUI:CreateTextList({
	Name = 'Blacklist',
	Tooltip = 'Name of module to hide.',
	Color = Color3.fromRGB(250, 50, 56),
	Function = function()
		vape:UpdateTextGUI()
	end,
	Visible = false,
	Darker = true
})
HideRender = TextGUI:CreateToggle({
	Name = 'Hide render',
	Function = function()
		vape:UpdateTextGUI()
	end
})
Lowercase = TextGUI:CreateToggle({
	Name = 'Lowercase',
	Tooltip = 'Displays ArrayList text using lowercase letters.',
	Function = function()
		vape:UpdateTextGUI()
	end
})
ShowModuleConfigs = TextGUI:CreateToggle({
	Name = 'Show module configs',
	Tooltip = 'Shows module settings beside enabled module names.',
	Function = function(enabled)
		ModuleConfigMode.Object.Visible = enabled
		ModuleConfigColor.Object.Visible = enabled
		vape:UpdateTextGUI()
	end
})
ModuleConfigMode = TextGUI:CreateDropdown({
	Name = 'Config display mode',
	List = {'Complicated', 'Simple'},
	Tooltip = 'Simple shows the first setting; Complicated shows every dropdown setting.',
	Function = function()
		vape:UpdateTextGUI()
	end,
	Visible = false,
	Darker = true
})
ModuleConfigColor = TextGUI:CreateColorSlider({
	Name = 'Module config color',
	Tooltip = 'Sets the color used for module configuration text in the ArrayList.',
	DefaultHue = 0,
	DefaultSat = 0,
	DefaultValue = 0.82,
	Function = function()
		vape:UpdateTextGUI()
	end,
	Visible = false,
	Darker = true
})
CustomText = TextGUI:CreateToggle({
	Name = 'Add custom text',
	Function = function(enabled)
		CustomTextBox.Object.Visible = enabled
		CustomTextFont.Object.Visible = enabled
		CustomTextColor.Object.Visible = enabled
		CustomTextColorSlider.Object.Visible = CustomTextColor.Enabled and enabled
		vape:UpdateTextGUI()
	end
})
CustomTextBox = TextGUI:CreateTextBox({
	Name = 'Custom text',
	Function = function()
		vape:UpdateTextGUI()
	end,
	Darker = true,
	Visible = false
})
CustomTextFont = TextGUI:CreateFont({
	Name = 'Custom Font',
	Default = 'Arimo',
	Function = function()
		vape:UpdateTextGUI()
	end,
	Darker = true,
	Visible = false
})
CustomTextColor = TextGUI:CreateToggle({
	Name = 'Set custom text color',
	Function = function(enabled)
		CustomTextColorSlider.Object.Visible = enabled
		vape:UpdateGUI()
	end,
	Darker = true,
	Visible = false
})
CustomTextColorSlider = TextGUI:CreateColorSlider({
	Name = 'Color of custom text',
	Function = function(afterload)
		vape:UpdateGUI()
	end,
	Darker = true,
	Visible = false
})


--[[
	Text GUI Objects
]]

ArrayListRoot = Instance.new('Frame')
ArrayListRoot.BackgroundTransparency = 1
ArrayListRoot.Name = 'ArrayListRoot'
ArrayListRoot.Size = UDim2.fromOffset(220, 400)
ArrayListRoot.Visible = TextGUI.Button.Enabled
local ArrayListScreenGui = Instance.new('ScreenGui')
ArrayListScreenGui.Name = 'FemtanylArrayList'
ArrayListScreenGui.DisplayOrder = gui.DisplayOrder + 1
ArrayListScreenGui.IgnoreGuiInset = true
ArrayListScreenGui.ResetOnSpawn = false
ArrayListScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Global
ArrayListScreenGui.Parent = gui.Parent
ArrayListRoot.Parent = ArrayListScreenGui
local WatermarkRoot = Instance.new('Frame')
WatermarkRoot.BackgroundTransparency = 1
WatermarkRoot.Name = 'ArrayListWatermark'
WatermarkRoot.Position = UDim2.fromScale(0, 0)
WatermarkRoot.Size = UDim2.fromScale(1, 1)
WatermarkRoot.Visible = Watermark.Enabled
WatermarkRoot.Parent = ArrayListScreenGui
vape:Clean(function()
	clearFadeTweens()
	ArrayListScreenGui:Destroy()
end)
local function updateArrayListPosition()
	local overlayPosition = TextGUI.Object.AbsolutePosition
	local overlaySize = TextGUI.Object.AbsoluteSize
	local width = math.max(overlaySize.X, 1)
	local screenWidth = gui.AbsoluteSize.X
	local screenHeight = gui.AbsoluteSize.Y
	local isRight = overlayPosition.X + (overlaySize.X / 2) > (gui.AbsoluteSize.X / 2)
	local x = overlayPosition.X
	local y = TextGUI.Children.AbsolutePosition.Y
	x = math.clamp(x, 0, math.max(screenWidth - width, 0))
	y = math.clamp(y, 0, math.max(screenHeight - 100, 0))
	ArrayListRoot.Size = UDim2.fromOffset(width, math.max(screenHeight - y, 100))
	ArrayListRoot.Position = UDim2.fromOffset(x, y)
	return isRight
end
Scale = Instance.new('UIScale')
Scale.Parent = ArrayListRoot
local function getFemtanylLogo()
	local path = 'InhalerV4/assets/new/femtanyl.png'
	local fallback = getvapeasset('InhalerV4/assets/new/vapelogo.png')
	if type(getcustomasset) ~= 'function' then return fallback end

	if type(isfile) == 'function' and not isfile(path) and type(readfile) == 'function' and type(writefile) == 'function' then
		local commit = 'main'
		local commitPath = 'InhalerV4/profiles/commit.txt'
		if isfile(commitPath) then
			commit = readfile(commitPath)
		end

		local success, data = pcall(function()
			return game:HttpGet('https://raw.githubusercontent.com/zdniel12/femtanyl/'..commit..'/src/guis/new/assets/femtanyl.png', true)
		end)
		if success and type(data) == 'string' and data:sub(1, 8) == '\137PNG\r\n\26\n' then
			pcall(writefile, path, data)
		end
	end

	if type(isfile) == 'function' and isfile(path) then
		local success, asset = pcall(getcustomasset, path)
		if success and type(asset) == 'string' then return asset end
	end
	return fallback
end
local Logo = Instance.new('ImageLabel')
Logo.BackgroundColor3 = Color3.new()
Logo.BackgroundTransparency = 1
Logo.BorderSizePixel = 0
Logo.Image = getFemtanylLogo()
Logo.Name = 'Logo'
Logo.Position = UDim2.new(1, -142, 0, 3)
Logo.Size = UDim2.fromOffset(81, 24)
Logo.Visible = false
Logo.Parent = WatermarkRoot
local LogoV4 = Instance.new('ImageLabel')
LogoV4.BackgroundColor3 = Color3.new()
LogoV4.BackgroundTransparency = 1
LogoV4.BorderSizePixel = 0
LogoV4.Image = getvapeasset('InhalerV4/assets/new/v4.png')
LogoV4.Name = 'Logo2'
LogoV4.Position = UDim2.new(1, -1, 0, 0)
LogoV4.Size = UDim2.fromOffset(35, 24)
LogoV4.Parent = Logo
local function updateWatermarkPosition()
	local mainWindow = vape.Categories.Main.Object
	local mainPosition = mainWindow.AbsolutePosition
	local mainSize = mainWindow.AbsoluteSize
	local watermarkWidth = Logo.Size.X.Offset + LogoV4.Size.X.Offset - 1
	Logo.Position = UDim2.fromOffset(mainPosition.X + ((mainSize.X - watermarkWidth) / 2), mainPosition.Y - Logo.Size.Y.Offset + 4)
end
updateWatermarkPosition()
vape:Clean(vape.Categories.Main.Object:GetPropertyChangedSignal('AbsolutePosition'):Connect(updateWatermarkPosition))
vape:Clean(vape.Categories.Main.Object:GetPropertyChangedSignal('AbsoluteSize'):Connect(updateWatermarkPosition))
vape:Clean(gui:GetPropertyChangedSignal('AbsoluteSize'):Connect(updateWatermarkPosition))
local LogoShadow = Logo:Clone()
LogoShadow.ImageColor3 = Color3.new()
LogoShadow.ImageTransparency = 0.65
LogoShadow.Position = UDim2.fromOffset(1, 1)
LogoShadow.Visible = true
LogoShadow.ZIndex = 0
LogoShadow.Parent = Logo
LogoShadow.Logo2.ImageColor3 = Color3.new()
LogoShadow.Logo2.ImageTransparency = 0.65
LogoShadow.Logo2.ZIndex = 0
local LogoGradient = Instance.new('UIGradient')
LogoGradient.Rotation = 90
LogoGradient.Parent = Logo
local LogoGradient2 = Instance.new('UIGradient')
LogoGradient2.Rotation = 90
LogoGradient2.Parent = LogoV4
local LabelCustom = Instance.new('TextLabel')
LabelCustom.BackgroundTransparency = 1
LabelCustom.BorderSizePixel = 0
LabelCustom.FontFace = CustomTextFont.Value
LabelCustom.Position = UDim2.fromOffset(5, 2)
LabelCustom.Text = ''
LabelCustom.TextSize = 25
LabelCustom.Visible = false
LabelCustom.RichText = true
local LabelCustomShadow = LabelCustom:Clone()
LabelCustomShadow.TextColor3 = Color3.new()
LabelCustomShadow.TextTransparency = 0.65
LabelCustomShadow.Parent = ArrayListRoot
LabelCustom.Parent = ArrayListRoot
local LabelHolder = Instance.new('Frame')
LabelHolder.Name = 'Holder'
LabelHolder.Size = UDim2.fromScale(1, 1)
LabelHolder.Position = UDim2.fromOffset(5, 37)
LabelHolder.BackgroundTransparency = 1
LabelHolder.ZIndex = 8
LabelHolder.Parent = ArrayListRoot
local ListLayout = Instance.new('UIListLayout')
ListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
ListLayout.VerticalAlignment = Enum.VerticalAlignment.Top
ListLayout.SortOrder = Enum.SortOrder.LayoutOrder
ListLayout.Parent = LabelHolder

LabelCustom:GetPropertyChangedSignal('Position'):Connect(function()
	LabelCustomShadow.Position = UDim2.new(
		LabelCustom.Position.X.Scale,
		LabelCustom.Position.X.Offset + 1,
		0,
		LabelCustom.Position.Y.Offset + 1
	)
end)

LabelCustom:GetPropertyChangedSignal('FontFace'):Connect(function()
	LabelCustomShadow.FontFace = LabelCustom.FontFace
end)

LabelCustom:GetPropertyChangedSignal('Text'):Connect(function()
	LabelCustomShadow.Text = LabelCustom.ContentText
end)

LabelCustom:GetPropertyChangedSignal('Size'):Connect(function()
	LabelCustomShadow.Size = LabelCustom.Size
end)

local oldRight = updateArrayListPosition()
local function updateOverlayPosition()
	if vape.ThreadFix then
		setthreadidentity(8)
	end

	local isRight = updateArrayListPosition()
	if oldRight ~= isRight then
		vape:UpdateTextGUI()
		oldRight = isRight
	end
end
vape:Clean(TextGUI.Children:GetPropertyChangedSignal('AbsolutePosition'):Connect(updateOverlayPosition))
vape:Clean(TextGUI.Object:GetPropertyChangedSignal('AbsoluteSize'):Connect(updateOverlayPosition))
vape:Clean(gui:GetPropertyChangedSignal('AbsoluteSize'):Connect(updateOverlayPosition))
vape:Clean(scale:GetPropertyChangedSignal('Scale'):Connect(updateOverlayPosition))

function vape:UpdateTextGUI(afterload)
	if not afterload and not vape.Loaded then return end
	clearFadeTweens()
	ArrayListRoot.Visible = TextGUI.Button.Enabled
	WatermarkRoot.Visible = Watermark.Enabled
	Logo.Visible = Watermark.Enabled
	local isRight = updateArrayListPosition()
	LogoShadow.Visible = Shadow.Enabled
	TextGUI:UpdateColor(vape.GUIColor.Hue, vape.GUIColor.Sat, vape.GUIColor.Value)
	if TextGUI.Button.Enabled then
		LabelCustom.Text = CustomTextBox.Value
		LabelCustom.FontFace = CustomTextFont.Value
		LabelCustom.Visible = LabelCustom.Text ~= '' and CustomText.Enabled
		LabelCustomShadow.Visible = LabelCustom.Visible and Shadow.Enabled
		ListLayout.HorizontalAlignment = isRight and Enum.HorizontalAlignment.Right or Enum.HorizontalAlignment.Left
		LabelHolder.Size = UDim2.fromScale(1 / Scale.Scale, 1)
		LabelHolder.AnchorPoint = Vector2.new()
		LabelHolder.Position = UDim2.fromOffset(isRight and 3 or 0, 11 + (LabelCustom.Visible and 28 or 0) + (Background.Enabled and 3 or 0))

		if LabelCustom.Visible then
			local size = getfontbounds(LabelCustom.ContentText, LabelCustom.TextSize, LabelCustom.FontFace)
			LabelCustom.Size = UDim2.fromOffset(size.X, size.Y)
			LabelCustom.Position = UDim2.new(isRight and 1 / Scale.Scale or 0, isRight and -size.X or 0, 0, 8)
		end

		local Previous = {}
		clearFadeTweens()
		for _, label in Labels do
			if label.Enabled then
				table.insert(Previous, label.Object.Name)
			end

			label.Object:Destroy()
		end
		table.clear(Labels)

		for _, moduleSet in {vape.Modules, vape.Legit.Modules} do
			for name, module in moduleSet do
				if HideModules.Enabled and table.find(HideModulesList.ListEnabled, name) then
					continue
				end

				if HideRender.Enabled and module.Category == 'Render' then
					continue
				end

				if not module.Enabled and not table.find(Previous, name) then
					continue
				end

				local bkg, colorline
				local holder = Instance.new('Frame')
				holder.BackgroundTransparency = 1
				holder.ClipsDescendants = true
				holder.Name = name
				holder.Size = UDim2.fromOffset()
				holder.ZIndex = 8
				holder.Parent = LabelHolder

				if Background.Enabled then
					bkg = Instance.new('Frame')
					bkg.BackgroundColor3 = color.Dark(uipallet.Main, 0.15)
					bkg.BackgroundTransparency = BackgroundTransparency.Value
					bkg.BorderSizePixel = 0
					bkg.ZIndex = 8
					bkg.Size = UDim2.new(1, 0, 1, 0)
					bkg.Parent = holder
					local corner = Instance.new('UICorner')
					corner.Parent = bkg
					local line = Instance.new('Frame')
					line.BackgroundColor3 = Color3.new()
					line.BackgroundTransparency = 0.928 + (0.072 * math.clamp((BackgroundTransparency.Value - 0.5) / 0.5, 0, 1))
					line.BorderSizePixel = 0
					line.ZIndex = 8
					line.Position = UDim2.new(0, 0, 1, -1)
					line.Size = UDim2.new(1, 0, 0, 1)
					line.Parent = bkg
					local line2 = line:Clone()
					line2.Position = UDim2.new()
					line2.Name = 'Line'
					line2.ZIndex = 8
					line2.Parent = bkg
					colorline = Instance.new('Frame')
					colorline.BorderSizePixel = 0
					colorline.ZIndex = 9
					colorline.Position = isRight and UDim2.new(1, -4, 0, 0) or UDim2.new()
					colorline.Size = UDim2.new(0, 4, 1, 0)
					colorline.Parent = bkg
					local colorcorner = Instance.new('UICorner')
					colorcorner.CornerRadius = UDim.new()
					colorcorner.Parent = colorline
				end

				local label = Instance.new('TextLabel')
				label.AutoLocalize = false
				label.BackgroundTransparency = 1
				label.BorderSizePixel = 0
				label.ZIndex = 10
				label.FontFace = FontOption.Value
				label.Position = UDim2.fromOffset(isRight and 5 or 9, 2)
				label.TextXAlignment = Enum.TextXAlignment.Left
				local configText = ''
				if ShowModuleConfigs.Enabled then
					local selections = {}
					local maxSelections = ModuleConfigMode.Value == 'Simple' and 1 or math.huge
					for _, option in module.Options do
						if option.Type == 'Dropdown' and option.Value and option.Value ~= 'None' then
							table.insert(selections, tostring(option.Value))
							if #selections >= maxSelections then
								break
							end
						end
					end
					if #selections > 0 then
						local configColor = Color3.fromHSV(ModuleConfigColor.Hue, ModuleConfigColor.Sat, ModuleConfigColor.Value):ToHex()
						configText = ' <font color="#'..configColor..'">('..table.concat(selections, ', ')..')</font>'
					end
				end
				local extraText = module.ExtraText and module.ExtraText() or ''
				if extraText ~= '' then
					if module.ArrayListConfig then
						if ShowModuleConfigs.Enabled then
							local configColor = Color3.fromHSV(ModuleConfigColor.Hue, ModuleConfigColor.Sat, ModuleConfigColor.Value):ToHex()
							configText = configText..' <font color="#'..configColor..'">'..extraText..'</font>'
						end
					else
						configText = configText.." <font color='#A8A8A8'>"..extraText..'</font>'
					end
				end
				local displayName = Lowercase.Enabled and string.lower(name) or name
				label.Text = displayName
				if Lowercase.Enabled then
					configText = string.lower(configText)
				end
				label.TextSize = 18
				label.RichText = false

				local nameSize = getfontbounds(label.ContentText, label.TextSize, label.FontFace)
				label.Size = UDim2.fromOffset(nameSize.X, nameSize.Y)
				local configLabel
				local configSize = Vector2.new(0, nameSize.Y)
				if configText ~= '' then
					configLabel = Instance.new('TextLabel')
					configLabel.AutoLocalize = false
					configLabel.BackgroundTransparency = 1
					configLabel.BorderSizePixel = 0
					configLabel.FontFace = FontOption.Value
					configLabel.Position = UDim2.fromOffset(label.Position.X.Offset + nameSize.X, 2)
					configLabel.Text = configText
					configLabel.TextColor3 = LogoGradient.Color.Keypoints[2].Value
					configLabel.TextSize = 18
					configLabel.TextXAlignment = Enum.TextXAlignment.Left
					configLabel.RichText = true
					configLabel.ZIndex = 10
					configSize = getfontbounds(configLabel.ContentText, configLabel.TextSize, configLabel.FontFace)
					configLabel.Size = UDim2.fromOffset(configSize.X, configSize.Y)
				end

				local size = Vector2.new(nameSize.X + configSize.X, math.max(nameSize.Y, configSize.Y))

				if Shadow.Enabled then
					local shadowlabel = Instance.fromExisting(label)
					shadowlabel.Position = UDim2.fromOffset(label.Position.X.Offset + 1, label.Position.Y.Offset + 1)
					shadowlabel.TextColor3 = Color3.new()
					shadowlabel.ZIndex = 9
					shadowlabel.Parent = holder
					if configLabel then
						local shadowConfig = Instance.fromExisting(configLabel)
						shadowConfig.Position = UDim2.fromOffset(configLabel.Position.X.Offset + 1, configLabel.Position.Y.Offset + 1)
						shadowConfig.Text = configLabel.ContentText
						shadowConfig.TextColor3 = Color3.new()
						shadowConfig.RichText = false
						shadowConfig.ZIndex = 9
						shadowConfig.Parent = holder
					end
				end

				label.Parent = holder
				if configLabel then
					configLabel.Parent = holder
				end

				local tweenSize = UDim2.fromOffset(size.X + 16, size.Y + 6)
				if Animations.Enabled then
					if not table.find(Previous, name) then
						tween:Tween(holder, info, {
							Size = tweenSize
						})
					else
						holder.Size = tweenSize
						if not module.Enabled then
							tween:Tween(holder, info, {
								Size = UDim2.fromOffset()
							})
						end
					end
				else
					holder.Size = module.Enabled and tweenSize or UDim2.fromOffset()
				end

				table.insert(Labels, {
					Background = bkg,
					Color = colorline,
					Enabled = module.Enabled,
					Object = holder,
					SortText = displayName..(configLabel and configLabel.ContentText or ''),
					Text = label,
					Width = size.X,
					Size = module.Enabled and tweenSize or UDim2.fromOffset()
				})
			end
		end

		if Sort.Value == 'Alphabetical' then
			table.sort(Labels, function(a, b)
				return a.SortText < b.SortText
			end)
		else
			table.sort(Labels, function(a, b)
				return a.Width > b.Width
			end)
		end

		local firstIndex
		local lastIndex

		for index, label in Labels do
			if label.Enabled then
				firstIndex = firstIndex or index
				lastIndex = index
			end
		end

		for index, label in Labels do
			if label.Color then
				local topLabel = findValidLabel(Labels, index, -1)
				local bottomLabel = findValidLabel(Labels, index, 1)
				local top = (not topLabel or (topLabel.Size.X.Offset < label.Size.X.Offset)) and 4 or 0
				local bottom = (not bottomLabel or (bottomLabel.Size.X.Offset < label.Size.X.Offset)) and 4 or 0

				label.Color.Parent.Line.Visible = index ~= firstIndex
				label.Color.UICorner.TopLeftRadius = isRight and UDim.new() or UDim.new(0, index == firstIndex and 4 or 0)
				label.Color.UICorner.TopRightRadius = isRight and UDim.new(0, index == firstIndex and 4 or 0) or UDim.new()
				label.Color.UICorner.BottomLeftRadius = isRight and UDim.new() or UDim.new(0, index == lastIndex and 4 or 0)
				label.Color.UICorner.BottomRightRadius = isRight and UDim.new(0, index == lastIndex and 4 or 0) or UDim.new()

				label.Background.UICorner.TopLeftRadius = UDim.new(0, top)
				label.Background.UICorner.TopRightRadius = UDim.new(0, top)
				label.Background.UICorner.BottomLeftRadius = UDim.new(0, bottom)
				label.Background.UICorner.BottomRightRadius = UDim.new(0, bottom)
			end

			label.Object.LayoutOrder = index
		end
	end

	TextGUI:UpdateColor(vape.GUIColor.Hue, vape.GUIColor.Sat, vape.GUIColor.Value)
	self:UpdateGUI()
end

function TextGUI:UpdateColor(hue, sat, val, default)
	LogoGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromHSV(hue, sat, val)),
		ColorSequenceKeypoint.new(1, Gradient.Enabled and Color3.fromHSV(vape:Color((hue - 0.05) % 1)) or Color3.fromHSV(hue, sat, val))
	})
	LogoGradient2.Color = Gradient.Enabled and GradientV4.Enabled and LogoGradient.Color or ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
		ColorSequenceKeypoint.new(1, Color3.new(1, 1, 1))
	})
	LabelCustom.TextColor3 = CustomTextColor.Enabled and Color3.fromHSV(CustomTextColorSlider.Hue, CustomTextColorSlider.Sat, CustomTextColorSlider.Value) or LogoGradient.Color.Keypoints[2].Value

	local isCustom = ColorMode.Value == 'Custom color' and Color3.fromHSV(ColorSlider.Hue, ColorSlider.Sat, ColorSlider.Value) or nil
	for index, label in Labels do
		local textColor = isCustom or (vape.GUIColor.Rainbow and Color3.fromHSV(vape:Color((hue - ((Gradient.Enabled and index + 2 or index) * 0.025)) % 1)) or LogoGradient.Color.Keypoints[2].Value)
		label.Text.TextColor3 = textColor

		local fadeGradient = label.Text:FindFirstChild('ArrayListFade')
		if Fade.Enabled and TextGUI.Button.Enabled then
			if not fadeGradient then
				fadeGradient = Instance.new('UIGradient')
				fadeGradient.Name = 'ArrayListFade'
				fadeGradient.Offset = Vector2.new(-1, 0)
				fadeGradient.Parent = label.Text
				local fadeTween = tweenService:Create(fadeGradient, TweenInfo.new(math.max(FadeDelay.Value, 0.2), Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
					Offset = Vector2.new(1, 0)
				})
				table.insert(FadeTweens, fadeTween)
				fadeTween:Play()
			end
			fadeGradient.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, textColor),
				ColorSequenceKeypoint.new(0.14, textColor:Lerp(Color3.new(1, 1, 1), 0.78)),
				ColorSequenceKeypoint.new(0.86, textColor:Lerp(Color3.new(1, 1, 1), 0.78)),
				ColorSequenceKeypoint.new(1, textColor)
			})
		elseif fadeGradient then
			fadeGradient.Color = ColorSequence.new(textColor, textColor)
		end

		if label.Color then
			label.Color.BackgroundColor3 = label.Text.TextColor3
		end

		if BackgroundTint.Enabled and label.Background then
			label.Background.BackgroundColor3 = color.Dark(label.Text.TextColor3, 0.75)
		end
	end
end
