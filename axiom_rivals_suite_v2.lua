-- Axiom LocalScript: Rivals-Ready Cross-Platform Aimbot, Silent Aim & Compact ESP Suite (v2)
-- Drop into StarterPlayerScripts (or run in a client execution context).

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Camera = workspace.CurrentCamera

local LocalPlayer = Players.LocalPlayer

-- ============================================================================
-- CONFIGURATION STATE
-- ============================================================================
local Config = {
	AimbotEnabled = false,
	SilentAimEnabled = false,
	EspEnabled = false,
	TeamCheck = true,
	WallCheck = true,
	AimTarget = "Head", -- "Head" or "Body"
	FovRadius = 160, -- Adjustable via GUI (40 -> 450)
	ShowFovCircle = true,
	AimPullStrength = 0.35, -- Adjustable via GUI (0.05 -> 1.00)
	MaxEspDistance = 2000,
	Minimized = false,
}

-- ============================================================================
-- UI SCALE CONTROLLER (IDENTICAL PROPORTIONS ON MOBILE & PC)
-- ============================================================================
local BASE_VIEWPORT = Vector2.new(1280, 720)

local function computeUiScale(viewportSize: Vector2): number
	local sx = viewportSize.X / BASE_VIEWPORT.X
	local sy = viewportSize.Y / BASE_VIEWPORT.Y
	return math.clamp(math.min(sx, sy), 0.5, 2.5)
end

-- ============================================================================
-- GUI CONSTRUCTION (LARGER PANEL + SLIDERS + MINIMIZED FACE CIRCLE)
-- ============================================================================
local function createInterface()
	local existing = LocalPlayer:FindFirstChildOfClass("PlayerGui")
	if not existing then
		existing = Instance.new("PlayerGui")
		existing.Name = "PlayerGui"
		existing.ResetOnSpawn = false
		existing.Parent = LocalPlayer
	end

	local oldGui = existing:FindFirstChild("AxiomRivalsOverlay")
	if oldGui then
		oldGui:Destroy()
	end

	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "AxiomRivalsOverlay"
	screenGui.ResetOnSpawn = false
	screenGui.IgnoreGuiInset = true
	screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screenGui.Parent = existing

	local uiScale = Instance.new("UIScale")
	uiScale.Name = "UnifiedScale"
	uiScale.Scale = computeUiScale(Camera and Camera.ViewportSize or BASE_VIEWPORT)
	uiScale.Parent = screenGui

	-- FOV Circle Frame
	local fovCircle = Instance.new("Frame")
	fovCircle.Name = "FovCircle"
	fovCircle.AnchorPoint = Vector2.new(0.5, 0.5)
	fovCircle.Position = UDim2.fromScale(0.5, 0.5)
	fovCircle.Size = UDim2.fromOffset(Config.FovRadius * 2, Config.FovRadius * 2)
	fovCircle.BackgroundTransparency = 1
	fovCircle.Visible = Config.ShowFovCircle and (Config.AimbotEnabled or Config.SilentAimEnabled)
	fovCircle.Parent = screenGui

	local fovCorner = Instance.new("UICorner")
	fovCorner.CornerRadius = UDim.new(1, 0)
	fovCorner.Parent = fovCircle

	local fovStroke = Instance.new("UIStroke")
	fovStroke.Color = Color3.fromRGB(255, 70, 85)
	fovStroke.Thickness = 1.8
	fovStroke.Transparency = 0.2
	fovStroke.Parent = fovCircle

	-- Minimized Circular Face Button
	local miniButton = Instance.new("TextButton")
	miniButton.Name = "MinimizedFaceButton"
	miniButton.AnchorPoint = Vector2.new(0, 0.5)
	miniButton.Position = UDim2.fromOffset(26, 360)
	miniButton.Size = UDim2.fromOffset(76, 76)
	miniButton.BackgroundColor3 = Color3.fromRGB(22, 24, 30)
	miniButton.Text = ""
	miniButton.AutoButtonColor = true
	miniButton.Visible = Config.Minimized
	miniButton.Parent = screenGui

	local miniCorner = Instance.new("UICorner")
	miniCorner.CornerRadius = UDim.new(1, 0)
	miniCorner.Parent = miniButton

	local miniStroke = Instance.new("UIStroke")
	miniStroke.Color = Color3.fromRGB(255, 70, 85)
	miniStroke.Thickness = 2.2
	miniStroke.Parent = miniButton

	local leftEye = Instance.new("Frame")
	leftEye.Name = "LeftEye"
	leftEye.Size = UDim2.fromOffset(9, 14)
	leftEye.Position = UDim2.fromOffset(21, 23)
	leftEye.BackgroundColor3 = Color3.fromRGB(245, 247, 250)
	leftEye.BorderSizePixel = 0
	leftEye.Parent = miniButton

	local leftEyeCorner = Instance.new("UICorner")
	leftEyeCorner.CornerRadius = UDim.new(1, 0)
	leftEyeCorner.Parent = leftEye

	local rightEye = Instance.new("Frame")
	rightEye.Name = "RightEye"
	rightEye.Size = UDim2.fromOffset(9, 14)
	rightEye.Position = UDim2.fromOffset(46, 23)
	rightEye.BackgroundColor3 = Color3.fromRGB(245, 247, 250)
	rightEye.BorderSizePixel = 0
	rightEye.Parent = miniButton

	local rightEyeCorner = Instance.new("UICorner")
	rightEyeCorner.CornerRadius = UDim.new(1, 0)
	rightEyeCorner.Parent = rightEye

	local mouth = Instance.new("Frame")
	mouth.Name = "Mouth"
	mouth.Size = UDim2.fromOffset(30, 5)
	mouth.Position = UDim2.fromOffset(23, 50)
	mouth.BackgroundColor3 = Color3.fromRGB(255, 70, 85)
	mouth.BorderSizePixel = 0
	mouth.Parent = miniButton

	local mouthCorner = Instance.new("UICorner")
	mouthCorner.CornerRadius = UDim.new(1, 0)
	mouthCorner.Parent = mouth

	-- Larger Main Panel (380x496)
	local mainFrame = Instance.new("Frame")
	mainFrame.Name = "MainPanel"
	mainFrame.Size = UDim2.fromOffset(380, 496)
	mainFrame.Position = UDim2.fromOffset(40, 100)
	mainFrame.BackgroundColor3 = Color3.fromRGB(16, 18, 23)
	mainFrame.BorderSizePixel = 0
	mainFrame.Active = true
	mainFrame.Visible = not Config.Minimized
	mainFrame.Parent = screenGui

	local mainCorner = Instance.new("UICorner")
	mainCorner.CornerRadius = UDim.new(0, 12)
	mainCorner.Parent = mainFrame

	local mainStroke = Instance.new("UIStroke")
	mainStroke.Color = Color3.fromRGB(48, 54, 68)
	mainStroke.Thickness = 1.5
	mainStroke.Parent = mainFrame

	-- Header Bar (draggable via Mouse & Touch)
	local header = Instance.new("Frame")
	header.Name = "Header"
	header.Size = UDim2.new(1, 0, 0, 48)
	header.BackgroundColor3 = Color3.fromRGB(24, 27, 35)
	header.BorderSizePixel = 0
	header.Parent = mainFrame

	local headerCorner = Instance.new("UICorner")
	headerCorner.CornerRadius = UDim.new(0, 12)
	headerCorner.Parent = header

	local headerFix = Instance.new("Frame")
	headerFix.Size = UDim2.new(1, 0, 0, 12)
	headerFix.Position = UDim2.new(0, 0, 1, -12)
	headerFix.BackgroundColor3 = Color3.fromRGB(24, 27, 35)
	headerFix.BorderSizePixel = 0
	headerFix.Parent = header

	local titleLabel = Instance.new("TextLabel")
	titleLabel.Name = "Title"
	titleLabel.Size = UDim2.new(1, -64, 1, 0)
	titleLabel.Position = UDim2.fromOffset(16, 0)
	titleLabel.BackgroundTransparency = 1
	titleLabel.Text = "AXIOM // RIVALS SUITE v2"
	titleLabel.TextColor3 = Color3.fromRGB(240, 244, 248)
	titleLabel.TextSize = 16
	titleLabel.Font = Enum.Font.GothamBold
	titleLabel.TextXAlignment = Enum.TextXAlignment.Left
	titleLabel.Parent = header

	local minimizeBtn = Instance.new("TextButton")
	minimizeBtn.Name = "MinimizeButton"
	minimizeBtn.Size = UDim2.fromOffset(32, 32)
	minimizeBtn.Position = UDim2.new(1, -42, 0.5, -16)
	minimizeBtn.BackgroundColor3 = Color3.fromRGB(255, 70, 85)
	minimizeBtn.Text = "-"
	minimizeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	minimizeBtn.TextSize = 20
	minimizeBtn.Font = Enum.Font.GothamBold
	minimizeBtn.Parent = header

	local minBtnCorner = Instance.new("UICorner")
	minBtnCorner.CornerRadius = UDim.new(0, 7)
	minBtnCorner.Parent = minimizeBtn

	-- Controls Container
	local listContainer = Instance.new("Frame")
	listContainer.Name = "Controls"
	listContainer.Size = UDim2.new(1, -28, 1, -64)
	listContainer.Position = UDim2.fromOffset(14, 56)
	listContainer.BackgroundTransparency = 1
	listContainer.Parent = mainFrame

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 9)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = listContainer

	local function createToggleRow(labelText: string, order: number, initial: boolean, onToggle: (boolean) -> ())
		local state = initial

		local row = Instance.new("TextButton")
		row.Name = labelText:gsub("%s+", "") .. "Row"
		row.LayoutOrder = order
		row.Size = UDim2.new(1, 0, 0, 42)
		row.BackgroundColor3 = Color3.fromRGB(25, 28, 36)
		row.Text = ""
		row.AutoButtonColor = false
		row.Parent = listContainer

		local rowCorner = Instance.new("UICorner")
		rowCorner.CornerRadius = UDim.new(0, 8)
		rowCorner.Parent = row

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -86, 1, 0)
		lbl.Position = UDim2.fromOffset(14, 0)
		lbl.BackgroundTransparency = 1
		lbl.Text = labelText
		lbl.TextColor3 = Color3.fromRGB(225, 230, 238)
		lbl.TextSize = 14
		lbl.Font = Enum.Font.GothamMedium
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.Parent = row

		local pill = Instance.new("Frame")
		pill.Size = UDim2.fromOffset(54, 26)
		pill.Position = UDim2.new(1, -68, 0.5, -13)
		pill.BackgroundColor3 = state and Color3.fromRGB(46, 204, 113) or Color3.fromRGB(62, 68, 82)
		pill.Parent = row

		local pillCorner = Instance.new("UICorner")
		pillCorner.CornerRadius = UDim.new(1, 0)
		pillCorner.Parent = pill

		local knob = Instance.new("Frame")
		knob.Size = UDim2.fromOffset(20, 20)
		knob.Position = state and UDim2.fromOffset(31, 3) or UDim2.fromOffset(3, 3)
		knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		knob.Parent = pill

		local knobCorner = Instance.new("UICorner")
		knobCorner.CornerRadius = UDim.new(1, 0)
		knobCorner.Parent = knob

		local function refreshVisual()
			pill.BackgroundColor3 = state and Color3.fromRGB(46, 204, 113) or Color3.fromRGB(62, 68, 82)
			knob.Position = state and UDim2.fromOffset(31, 3) or UDim2.fromOffset(3, 3)
		end

		row.MouseButton1Click:Connect(function()
			state = not state
			refreshVisual()
			onToggle(state)
		end)
	end

	local function createSliderRow(
		labelText: string,
		order: number,
		minVal: number,
		maxVal: number,
		initialVal: number,
		formatFn: (number) -> string,
		onChanged: (number) -> ()
	)
		local currentVal = math.clamp(initialVal, minVal, maxVal)

		local row = Instance.new("Frame")
		row.Name = labelText:gsub("%s+", "") .. "SliderRow"
		row.LayoutOrder = order
		row.Size = UDim2.new(1, 0, 0, 56)
		row.BackgroundColor3 = Color3.fromRGB(25, 28, 36)
		row.Parent = listContainer

		local rowCorner = Instance.new("UICorner")
		rowCorner.CornerRadius = UDim.new(0, 8)
		rowCorner.Parent = row

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(0.62, 0, 0, 24)
		lbl.Position = UDim2.fromOffset(14, 5)
		lbl.BackgroundTransparency = 1
		lbl.Text = labelText
		lbl.TextColor3 = Color3.fromRGB(225, 230, 238)
		lbl.TextSize = 14
		lbl.Font = Enum.Font.GothamMedium
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.Parent = row

		local valLbl = Instance.new("TextLabel")
		valLbl.Size = UDim2.new(0.35, -14, 0, 24)
		valLbl.Position = UDim2.new(0.65, 0, 0, 5)
		valLbl.BackgroundTransparency = 1
		valLbl.Text = formatFn(currentVal)
		valLbl.TextColor3 = Color3.fromRGB(255, 95, 109)
		valLbl.TextSize = 13
		valLbl.Font = Enum.Font.GothamBold
		valLbl.TextXAlignment = Enum.TextXAlignment.Right
		valLbl.Parent = row

		local track = Instance.new("TextButton")
		track.Name = "Track"
		track.Size = UDim2.new(1, -28, 0, 10)
		track.Position = UDim2.fromOffset(14, 35)
		track.BackgroundColor3 = Color3.fromRGB(45, 50, 62)
		track.Text = ""
		track.AutoButtonColor = false
		track.Parent = row

		local trackCorner = Instance.new("UICorner")
		trackCorner.CornerRadius = UDim.new(1, 0)
		trackCorner.Parent = track

		local fill = Instance.new("Frame")
		fill.Name = "Fill"
		fill.Size = UDim2.fromScale((currentVal - minVal) / (maxVal - minVal), 1)
		fill.BackgroundColor3 = Color3.fromRGB(255, 70, 85)
		fill.BorderSizePixel = 0
		fill.Parent = track

		local fillCorner = Instance.new("UICorner")
		fillCorner.CornerRadius = UDim.new(1, 0)
		fillCorner.Parent = fill

		local knob = Instance.new("Frame")
		knob.Name = "Knob"
		knob.AnchorPoint = Vector2.new(0.5, 0.5)
		knob.Size = UDim2.fromOffset(18, 18)
		knob.Position = UDim2.new((currentVal - minVal) / (maxVal - minVal), 0, 0.5, 0)
		knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		knob.BorderSizePixel = 0
		knob.Parent = track

		local knobCorner = Instance.new("UICorner")
		knobCorner.CornerRadius = UDim.new(1, 0)
		knobCorner.Parent = knob

		local sliding = false

		local function updateFromScreenX(screenX: number)
			local absPos = track.AbsolutePosition.X
			local absSize = math.max(1, track.AbsoluteSize.X)
			local pct = math.clamp((screenX - absPos) / absSize, 0, 1)
			currentVal = minVal + (maxVal - minVal) * pct
			fill.Size = UDim2.fromScale(pct, 1)
			knob.Position = UDim2.new(pct, 0, 0.5, 0)
			valLbl.Text = formatFn(currentVal)
			onChanged(currentVal)
		end

		track.InputBegan:Connect(function(input: InputObject)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				sliding = true
				updateFromScreenX(input.Position.X)
			end
		end)

		track.InputEnded:Connect(function(input: InputObject)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				sliding = false
			end
		end)

		UserInputService.InputChanged:Connect(function(input: InputObject)
			if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
				updateFromScreenX(input.Position.X)
			end
		end)
	end

	-- Toggles: Aimbot, Silent Aim (100% FOV Headshot), ESP Players, Team Check, Wall Check
	createToggleRow("Aimbot", 1, Config.AimbotEnabled, function(v)
		Config.AimbotEnabled = v
		fovCircle.Visible = Config.ShowFovCircle and (Config.AimbotEnabled or Config.SilentAimEnabled)
	end)

	createToggleRow("Silent Aim (FOV Headshot)", 2, Config.SilentAimEnabled, function(v)
		Config.SilentAimEnabled = v
		fovCircle.Visible = Config.ShowFovCircle and (Config.AimbotEnabled or Config.SilentAimEnabled)
	end)

	createToggleRow("ESP Players", 3, Config.EspEnabled, function(v)
		Config.EspEnabled = v
	end)

	createToggleRow("Team Check", 4, Config.TeamCheck, function(v)
		Config.TeamCheck = v
	end)

	createToggleRow("Wall Check", 5, Config.WallCheck, function(v)
		Config.WallCheck = v
	end)

	-- Sliders: FOV Size & Aim Pull Strength
	createSliderRow("FOV Circle Size", 6, 40, 450, Config.FovRadius, function(v)
		return string.format("%d px", math.floor(v + 0.5))
	end, function(v)
		Config.FovRadius = math.floor(v + 0.5)
	end)

	createSliderRow("Aim Pull Strength", 7, 0.05, 1.0, Config.AimPullStrength, function(v)
		return string.format("%d%%", math.floor(v * 100 + 0.5))
	end, function(v)
		Config.AimPullStrength = v
	end)

	-- Aim Target Selector: Head vs Body
	local targetRow = Instance.new("Frame")
	targetRow.Name = "AimTargetRow"
	targetRow.LayoutOrder = 8
	targetRow.Size = UDim2.new(1, 0, 0, 46)
	targetRow.BackgroundColor3 = Color3.fromRGB(25, 28, 36)
	targetRow.Parent = listContainer

	local targetRowCorner = Instance.new("UICorner")
	targetRowCorner.CornerRadius = UDim.new(0, 8)
	targetRowCorner.Parent = targetRow

	local targetLabel = Instance.new("TextLabel")
	targetLabel.Size = UDim2.new(0.45, -10, 1, 0)
	targetLabel.Position = UDim2.fromOffset(14, 0)
	targetLabel.BackgroundTransparency = 1
	targetLabel.Text = "Aimbot Target"
	targetLabel.TextColor3 = Color3.fromRGB(225, 230, 238)
	targetLabel.TextSize = 14
	targetLabel.Font = Enum.Font.GothamMedium
	targetLabel.TextXAlignment = Enum.TextXAlignment.Left
	targetLabel.Parent = targetRow

	local headBtn = Instance.new("TextButton")
	headBtn.Name = "HeadButton"
	headBtn.Size = UDim2.new(0.25, -4, 0, 32)
	headBtn.Position = UDim2.new(0.46, 0, 0.5, -16)
	headBtn.Text = "HEAD"
	headBtn.TextSize = 12
	headBtn.Font = Enum.Font.GothamBold
	headBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	headBtn.Parent = targetRow

	local headCorner = Instance.new("UICorner")
	headCorner.CornerRadius = UDim.new(0, 6)
	headCorner.Parent = headBtn

	local bodyBtn = Instance.new("TextButton")
	bodyBtn.Name = "BodyButton"
	bodyBtn.Size = UDim2.new(0.25, -4, 0, 32)
	bodyBtn.Position = UDim2.new(0.72, 0, 0.5, -16)
	bodyBtn.Text = "BODY"
	bodyBtn.TextSize = 12
	bodyBtn.Font = Enum.Font.GothamBold
	bodyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	bodyBtn.Parent = targetRow

	local bodyCorner = Instance.new("UICorner")
	bodyCorner.CornerRadius = UDim.new(0, 6)
	bodyCorner.Parent = bodyBtn

	local function refreshTargetButtons()
		local isHead = Config.AimTarget == "Head"
		headBtn.BackgroundColor3 = isHead and Color3.fromRGB(255, 70, 85) or Color3.fromRGB(45, 50, 62)
		bodyBtn.BackgroundColor3 = (not isHead) and Color3.fromRGB(255, 70, 85) or Color3.fromRGB(45, 50, 62)
	end
	refreshTargetButtons()

	headBtn.MouseButton1Click:Connect(function()
		Config.AimTarget = "Head"
		refreshTargetButtons()
	end)

	bodyBtn.MouseButton1Click:Connect(function()
		Config.AimTarget = "Body"
		refreshTargetButtons()
	end)

	-- Minimize <-> Face Circle transitions
	local function setMinimized(state: boolean)
		Config.Minimized = state
		mainFrame.Visible = not state
		miniButton.Visible = state
	end

	minimizeBtn.MouseButton1Click:Connect(function()
		setMinimized(true)
	end)

	miniButton.MouseButton1Click:Connect(function()
		setMinimized(false)
	end)

	-- Dragging helper supporting both Mouse & Touch inputs
	local function enableDrag(handle: GuiObject, target: GuiObject)
		local dragging = false
		local dragStart: Vector2? = nil
		local startPos: UDim2? = nil

		handle.InputBegan:Connect(function(input: InputObject)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				dragStart = input.Position
				startPos = target.Position
			end
		end)

		handle.InputEnded:Connect(function(input: InputObject)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = false
			end
		end)

		UserInputService.InputChanged:Connect(function(input: InputObject)
			if not dragging or not dragStart or not startPos then
				return
			end
			if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
				local scale = uiScale.Scale > 0 and uiScale.Scale or 1
				local delta = (input.Position - dragStart) / scale
				target.Position = UDim2.new(
					startPos.X.Scale,
					startPos.X.Offset + delta.X,
					startPos.Y.Scale,
					startPos.Y.Offset + delta.Y
				)
			end
		end)
	end

	enableDrag(header, mainFrame)
	enableDrag(miniButton, miniButton)

	return screenGui, uiScale, fovCircle
end

-- ============================================================================
-- RIVALS-AWARE TEAM RESOLUTION, PART LOOKUP, WALL CHECK & COMPACT ESP
-- ============================================================================
local espObjects: { [Instance]: { highlight: Highlight, billboard: BillboardGui, label: TextLabel } } = {}
local currentSilentHeadTarget: BasePart? = nil

local function resolveEntityTeam(player: Player?, model: Model?): string?
	if model then
		local charTeam = model:GetAttribute("Team") or model:GetAttribute("TeamName") or model:GetAttribute("TeamId")
		if charTeam ~= nil then
			return tostring(charTeam)
		end
		local teamVal = model:FindFirstChild("Team")
		if teamVal and (teamVal:IsA("StringValue") or teamVal:IsA("IntValue") or teamVal:IsA("ObjectValue")) then
			return tostring(teamVal.Value)
		end
	end

	if player then
		local plrTeam = player:GetAttribute("Team") or player:GetAttribute("TeamName") or player:GetAttribute("TeamId")
		if plrTeam ~= nil then
			return tostring(plrTeam)
		end
		if player.Team then
			return player.Team.Name
		end
		if player.TeamColor and not player.Neutral then
			return tostring(player.TeamColor)
		end
	end

	return nil
end

local function isTeammate(player: Player?, model: Model?): boolean
	if not Config.TeamCheck then
		return false
	end
	local myTeam = resolveEntityTeam(LocalPlayer, LocalPlayer.Character)
	local otherTeam = resolveEntityTeam(player, model)
	if myTeam and otherTeam and myTeam ~= "" and myTeam == otherTeam then
		return true
	end
	return false
end

local function getHeadPart(character: Model): BasePart?
	local head = character:FindFirstChild("Head") or character:FindFirstChild("HeadHitbox", true)
	if head and head:IsA("BasePart") then
		return head
	end
	return nil
end

local function getAimPart(character: Model, forceHead: boolean): BasePart?
	if forceHead or Config.AimTarget == "Head" then
		local head = getHeadPart(character)
		if head then
			return head
		end
	end

	local bodyCandidates = { "HumanoidRootPart", "UpperTorso", "Torso", "LowerTorso" }
	for _, name in ipairs(bodyCandidates) do
		local part = character:FindFirstChild(name)
		if part and part:IsA("BasePart") then
			return part
		end
	end

	return character.PrimaryPart
end

local function isVisible(cam: Camera, targetPart: BasePart, targetCharacter: Model): boolean
	if not Config.WallCheck then
		return true
	end

	local origin = cam.CFrame.Position
	local direction = targetPart.Position - origin

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local filterList: { Instance } = { targetCharacter }
	if LocalPlayer.Character then
		table.insert(filterList, LocalPlayer.Character)
	end
	params.FilterDescendantsInstances = filterList
	params.IgnoreWater = true

	local result = workspace:Raycast(origin, direction, params)
	return result == nil
end

local function clearEspEntry(key: Instance)
	local entry = espObjects[key]
	if entry then
		if entry.highlight then
			entry.highlight:Destroy()
		end
		if entry.billboard then
			entry.billboard:Destroy()
		end
		espObjects[key] = nil
	end
end

local function collectCandidateTargets(): { { key: Instance, name: string, player: Player?, model: Model, humanoid: Humanoid } }
	local targets = {}
	local seenModels: { [Model]: boolean } = {}

	for _, player in ipairs(Players:GetPlayers()) do
		if player ~= LocalPlayer and player.Character then
			local char = player.Character
			local hum = char:FindFirstChildOfClass("Humanoid")
			if hum and hum.Health > 0 then
				seenModels[char] = true
				table.insert(targets, {
					key = player,
					name = player.DisplayName ~= "" and player.DisplayName or player.Name,
					player = player,
					model = char,
					humanoid = hum,
				})
			end
		end
	end

	for _, obj in ipairs(workspace:GetDescendants()) do
		if obj:IsA("Model") and not seenModels[obj] and obj ~= LocalPlayer.Character then
			local hum = obj:FindFirstChildOfClass("Humanoid")
			local root = obj:FindFirstChild("HumanoidRootPart") or obj:FindFirstChild("Head")
			if hum and hum.Health > 0 and root and root:IsA("BasePart") then
				local ownerPlayer = Players:GetPlayerFromCharacter(obj)
				if ownerPlayer ~= LocalPlayer then
					seenModels[obj] = true
					table.insert(targets, {
						key = ownerPlayer or obj,
						name = ownerPlayer and ownerPlayer.Name or obj.Name,
						player = ownerPlayer,
						model = obj,
						humanoid = hum,
					})
				end
			end
		end
	end

	return targets
end

local function updateTargetEsp(entryData, cam: Camera)
	local key = entryData.key
	local char = entryData.model
	local humanoid = entryData.humanoid

	if not Config.EspEnabled or isTeammate(entryData.player, char) then
		clearEspEntry(key)
		return
	end

	local root = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Head") or char.PrimaryPart
	if not root or not root:IsA("BasePart") then
		clearEspEntry(key)
		return
	end

	local dist = (root.Position - cam.CFrame.Position).Magnitude
	if dist > Config.MaxEspDistance then
		clearEspEntry(key)
		return
	end

	local esp = espObjects[key]
	if not esp then
		local highlight = Instance.new("Highlight")
		highlight.Name = "AxiomRivalsHighlight"
		highlight.FillColor = Color3.fromRGB(255, 70, 85)
		highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
		highlight.FillTransparency = 0.6
		highlight.OutlineTransparency = 0.15
		highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		highlight.Adornee = char
		highlight.Parent = char

		-- Compact player info tag
		local billboard = Instance.new("BillboardGui")
		billboard.Name = "AxiomRivalsTag"
		billboard.Adornee = root
		billboard.Size = UDim2.fromOffset(104, 18)
		billboard.StudsOffset = Vector3.new(0, 2.35, 0)
		billboard.AlwaysOnTop = true
		billboard.Parent = char

		local label = Instance.new("TextLabel")
		label.Size = UDim2.fromScale(1, 1)
		label.BackgroundTransparency = 1
		label.TextColor3 = Color3.fromRGB(245, 247, 250)
		label.TextStrokeTransparency = 0.35
		label.TextSize = 9
		label.Font = Enum.Font.GothamSemibold
		label.Parent = billboard

		esp = {
			highlight = highlight,
			billboard = billboard,
			label = label,
		}
		espObjects[key] = esp
	else
		esp.highlight.Adornee = char
		esp.billboard.Adornee = root
	end

	local hp = math.floor(humanoid.Health)
	esp.label.Text = string.format("%s | %dHP | %.0fm", entryData.name, hp, dist)
end

local function findBestTargetInFov(targets, cam: Camera, forceHead: boolean): BasePart?
	local center = Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5)
	local bestPart: BasePart? = nil
	local bestScreenDist = Config.FovRadius

	for _, item in ipairs(targets) do
		if not isTeammate(item.player, item.model) then
			local part = getAimPart(item.model, forceHead)
			if part then
				local screenPos, onScreen = cam:WorldToViewportPoint(part.Position)
				if onScreen and screenPos.Z > 0 then
					local pt = Vector2.new(screenPos.X, screenPos.Y)
					local distToCenter = (pt - center).Magnitude
					if distToCenter <= bestScreenDist and isVisible(cam, part, item.model) then
						bestScreenDist = distToCenter
						bestPart = part
					end
				end
			end
		end
	end

	return bestPart
end

-- ============================================================================
-- SILENT AIM HOOKS (100% HEADSHOT REDIRECT WHEN TARGET IS INSIDE FOV CIRCLE)
-- ============================================================================
local function installSilentAimHooks()
	local okMeta = pcall(function()
		if typeof(hookmetamethod) ~= "function" or typeof(getnamecallmethod) ~= "function" then
			return
		end

		local oldNamecall
		oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
			local method = getnamecallmethod()
			if Config.SilentAimEnabled and currentSilentHeadTarget and not checkcaller() then
				if self == workspace and (method == "Raycast" or method == "FindPartOnRayWithIgnoreList" or method == "FindPartOnRay") then
					local args = { ... }
					local origin = args[1]
					if typeof(origin) == "Vector3" then
						local dir = (currentSilentHeadTarget.Position - origin)
						if method == "Raycast" then
							args[2] = dir.Unit * math.max(dir.Magnitude + 5, 1000)
							return oldNamecall(self, unpack(args))
						else
							args[1] = Ray.new(origin, dir.Unit * math.max(dir.Magnitude + 5, 1000))
							return oldNamecall(self, unpack(args))
						end
					end
				end
			end
			return oldNamecall(self, ...)
		end)

		local oldIndex
		oldIndex = hookmetamethod(game, "__index", function(self, key)
			if Config.SilentAimEnabled and currentSilentHeadTarget and not checkcaller() then
				if self:IsA("Mouse") then
					if key == "Hit" then
						return currentSilentHeadTarget.CFrame
					elseif key == "Target" then
						return currentSilentHeadTarget
					end
				end
			end
			return oldIndex(self, key)
		end)
	end)

	return okMeta
end

installSilentAimHooks()

-- Fire-input fallback snap for standard Studio/LocalScript environments without metamethod hooks
UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
	if gameProcessed or not Config.SilentAimEnabled or not currentSilentHeadTarget then
		return
	end
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		local cam = workspace.CurrentCamera
		if cam then
			cam.CFrame = CFrame.lookAt(cam.CFrame.Position, currentSilentHeadTarget.Position)
		end
	end
end)

-- ============================================================================
-- MAIN LOOP
-- ============================================================================
local _, uiScale, fovCircle = createInterface()

Players.PlayerRemoving:Connect(function(player: Player)
	clearEspEntry(player)
end)

RunService.RenderStepped:Connect(function(dt: number)
	local cam = workspace.CurrentCamera
	if not cam then
		return
	end

	uiScale.Scale = computeUiScale(cam.ViewportSize)
	fovCircle.Visible = Config.ShowFovCircle and (Config.AimbotEnabled or Config.SilentAimEnabled)
	fovCircle.Size = UDim2.fromOffset(Config.FovRadius * 2, Config.FovRadius * 2)

	local targets = collectCandidateTargets()
	local activeKeys: { [Instance]: boolean } = {}

	for _, item in ipairs(targets) do
		activeKeys[item.key] = true
		updateTargetEsp(item, cam)
	end

	for key in pairs(espObjects) do
		if not activeKeys[key] then
			clearEspEntry(key)
		end
	end

	-- Update Silent Aim guaranteed headshot target inside FOV circle
	if Config.SilentAimEnabled then
		currentSilentHeadTarget = findBestTargetInFov(targets, cam, true)
	else
		currentSilentHeadTarget = nil
	end

	-- Standard Camera Pull Aimbot
	if Config.AimbotEnabled then
		local targetPart = findBestTargetInFov(targets, cam, false)
		if targetPart then
			local currentCFrame = cam.CFrame
			local desiredCFrame = CFrame.lookAt(currentCFrame.Position, targetPart.Position)
			local alpha = math.clamp(1 - math.exp(-Config.AimPullStrength * 60 * dt), 0, 1)
			cam.CFrame = currentCFrame:Lerp(desiredCFrame, alpha)
		end
	end
end)
