local Creator = require("../modules/Creator")
local New = Creator.New
local Tween = Creator.Tween

local Element = {}

function Element:New(Config)
	local Selector = {
		__type = "Selector",
		Title = Config.Title or "Selector",
		Desc = Config.Desc or nil,
		Values = Config.Values or {},
		Value = Config.Value,
		Width = Config.Width or 168,
		Locked = Config.Locked or false,
		LockedTitle = Config.LockedTitle,
		Callback = Config.Callback or function() end,
		UIElements = {},
	}

	if #Selector.Values == 0 then
		Selector.Values = { "-" }
	end

	local currentIndex = 1
	if Selector.Value ~= nil then
		for i, v in ipairs(Selector.Values) do
			if v == Selector.Value then
				currentIndex = i
				break
			end
		end
	end
	Selector.Value = Selector.Values[currentIndex]

	local CanCallback = true

	Selector.SelectorFrame = require("../components/window/Element")({
		Title = Selector.Title,
		Desc = Selector.Desc,
		Parent = Config.Parent,
		Window = Config.Window,
		Justify = "Between",
		TextOffset = Selector.Width + 12,
		Hover = false,
		Scalable = false,
		Tab = Config.Tab,
		Index = Config.Index,
		ElementTable = Selector,
		ParentConfig = Config,
		Size = Config.Size,
		Tags = Config.Tags,
	})

	local Holder = Creator.NewRoundFrame(8, "Squircle", {
		Size = UDim2.new(0, Selector.Width, 0, 28),
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		ClipsDescendants = true,
		ThemeTag = {
			ImageColor3 = "Text",
		},
		ImageTransparency = 0.93,
		Parent = Selector.SelectorFrame.UIElements.Main,
	})

	local function makeArrowBtn(iconName, pos, anchorX)
		local icon = Creator.Image(iconName, iconName, 0, Config.Window.Folder, "Selector", true)
		icon.Size = UDim2.new(0, 14, 0, 14)
		icon.AnchorPoint = Vector2.new(0.5, 0.5)
		icon.Position = UDim2.new(0.5, 0, 0.5, 0)

		local btn = Creator.NewRoundFrame(6, "Squircle", {
			Size = UDim2.new(0, 26, 1, -4),
			AnchorPoint = Vector2.new(anchorX, 0.5),
			Position = pos,
			ZIndex = 3,
			ThemeTag = {
				ImageColor3 = "Text",
			},
			ImageTransparency = 1,
			Parent = Holder,
		}, {
			icon,
		}, true)

		Creator.AddSignal(btn.MouseEnter, function()
			if CanCallback then
				Tween(btn, 0.12, { ImageTransparency = 0.88 }):Play()
			end
		end)
		Creator.AddSignal(btn.MouseLeave, function()
			Tween(btn, 0.12, { ImageTransparency = 1 }):Play()
		end)

		return btn
	end

	local PrevBtn = makeArrowBtn("chevron-left", UDim2.new(0, 2, 0.5, 0), 0)
	local NextBtn = makeArrowBtn("chevron-right", UDim2.new(1, -2, 0.5, 0), 1)

	local ValueClip = New("Frame", {
		Size = UDim2.new(1, -56, 1, 0),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 2,
		Parent = Holder,
	})

	local function createValueLabel(text, xScale, alpha)
		return New("TextLabel", {
			Size = UDim2.new(1, 0, 1, 0),
			Position = UDim2.new(xScale or 0.5, 0, 0.5, 0),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			FontFace = Font.new(Creator.Font, Enum.FontWeight.Medium),
			TextSize = 14,
			Text = tostring(text),
			TextTransparency = alpha or 0,
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextXAlignment = Enum.TextXAlignment.Center,
			ThemeTag = {
				TextColor3 = "Text",
			},
			Parent = ValueClip,
		})
	end

	local ValueLabel = createValueLabel(Selector.Value, 0.5, 0)

	Selector.UIElements.Holder = Holder
	Selector.UIElements.ValueClip = ValueClip
	Selector.UIElements.ValueLabel = ValueLabel
	Selector.UIElements.PrevBtn = PrevBtn
	Selector.UIElements.NextBtn = NextBtn

	local function animateValue(newText, dir)
		local oldLabel = ValueLabel
		local newLabel = createValueLabel(newText, dir > 0 and 1.5 or -0.5, 1)
		ValueLabel = newLabel
		Selector.UIElements.ValueLabel = newLabel

		if oldLabel and oldLabel.Parent then
			local outTween = Tween(oldLabel, 0.18, {
				Position = UDim2.new(dir > 0 and -0.5 or 1.5, 0, 0.5, 0),
				TextTransparency = 1,
			}, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			outTween:Play()
			task.delay(0.2, function()
				if oldLabel and oldLabel.Parent then
					oldLabel:Destroy()
				end
			end)
		end

		Tween(newLabel, 0.18, {
			Position = UDim2.new(0.5, 0, 0.5, 0),
			TextTransparency = 0,
		}, Enum.EasingStyle.Quad, Enum.EasingDirection.Out):Play()
	end

	function Selector:Set(val, silent)
		local nextIdx = currentIndex
		for i, v in ipairs(Selector.Values) do
			if v == val then
				nextIdx = i
				break
			end
		end
		local dir = (nextIdx >= currentIndex) and 1 or -1
		currentIndex = nextIdx
		Selector.Value = Selector.Values[currentIndex]
		if silent then
			ValueLabel.Text = tostring(Selector.Value)
		else
			animateValue(Selector.Value, dir)
			task.spawn(function()
				Creator.SafeCallback(Selector.Callback, Selector.Value)
			end)
		end
	end

	function Selector:Refresh(newValues, newValue)
		if type(newValues) == "table" and #newValues > 0 then
			Selector.Values = newValues
		end
		currentIndex = 1
		if newValue ~= nil then
			for i, v in ipairs(Selector.Values) do
				if v == newValue then
					currentIndex = i
					break
				end
			end
		end
		Selector.Value = Selector.Values[currentIndex]
		ValueLabel.Text = tostring(Selector.Value)
	end

	function Selector:Lock()
		Selector.Locked = true
		CanCallback = false
		return Selector.SelectorFrame:Lock(Selector.LockedTitle)
	end

	function Selector:Unlock()
		Selector.Locked = false
		CanCallback = true
		return Selector.SelectorFrame:Unlock()
	end

	if Selector.Locked then
		Selector:Lock()
	end

	local function step(delta)
		if not CanCallback or #Selector.Values == 0 then return end
		currentIndex = ((currentIndex - 1 + delta) % #Selector.Values) + 1
		Selector.Value = Selector.Values[currentIndex]
		animateValue(Selector.Value, delta)
		task.spawn(function()
			Creator.SafeCallback(Selector.Callback, Selector.Value)
		end)
	end

	Creator.AddSignal(PrevBtn.MouseButton1Click, function()
		step(-1)
	end)
	Creator.AddSignal(NextBtn.MouseButton1Click, function()
		step(1)
	end)

	return Selector.__type, Selector
end

return Element
