-- ANGEL GRAPHICS & PERFORMANCE PANEL (COMPLETE EDITION)
-- For your own Roblox Studio experience
-- Place as a LocalScript in StarterPlayerScripts

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- ==========================================
-- STATE & STORAGE
-- ==========================================
local graphicBoostActive = false
local boostFpsActive = false
local reduceGraphicsActive = false
local autoGuardActive = false
local letterboxActive = false
local reduceScale = 50 -- 0 to 100
local activePreset = "Default"
local panelHidden = false
local activeGuideTab = "Computer"

local boostEffects = {}
local savedLighting = {}
local savedFOV = nil
local createdAtmosphere = nil
local savedAtmosphere = nil
local activeTweens = {}

local savedFpsLighting = {}
local savedFpsInstances = {} -- { [Instance] = { Enabled = bool?, CastShadow = bool? } }
local savedTerrainDecoration = nil

local savedReduceLighting = {}
local savedReduceAtmo = nil

local savedPresetLighting = {
	ClockTime = Lighting.ClockTime,
	GeographicLatitude = Lighting.GeographicLatitude,
	Ambient = Lighting.Ambient,
	OutdoorAmbient = Lighting.OutdoorAmbient,
	ColorShift_Top = Lighting.ColorShift_Top,
	ExposureCompensation = Lighting.ExposureCompensation,
	AmbientOcclusionIntensity = Lighting.AmbientOcclusionIntensity,
}
local presetColorCorrection = nil
local presetColorGrading = nil

local TWEEN_INFO = TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local function cancelTweens()
	for _, t in ipairs(activeTweens) do
		if t then
			t:Cancel()
		end
	end
	table.clear(activeTweens)
end

local function createEffect(className, properties, parent)
	local effect = Instance.new(className)
	for property, value in pairs(properties) do
		effect[property] = value
	end
	effect.Parent = parent
	table.insert(boostEffects, effect)
	return effect
end

local function clamp0to100(n)
	local num = tonumber(n)
	if not num then return reduceScale end
	return math.clamp(math.floor(num + 0.5), 0, 100)
end

-- ==========================================
-- 1. GRAPHIC BOOST
-- ==========================================
local function enableGraphicBoost()
	local camera = workspace.CurrentCamera
	if not camera then return end

	cancelTweens()

	savedFOV = camera.FieldOfView
	local fovTween = TweenService:Create(camera, TWEEN_INFO, { FieldOfView = 60 })
	table.insert(activeTweens, fovTween)
	fovTween:Play()

	savedLighting.ShadowSoftness = Lighting.ShadowSoftness
	savedLighting.EnvironmentSpecularScale = Lighting.EnvironmentSpecularScale
	savedLighting.EnvironmentDiffuseScale = Lighting.EnvironmentDiffuseScale
	savedLighting.ExposureCompensation = Lighting.ExposureCompensation
	savedLighting.AmbientOcclusionIntensity = Lighting.AmbientOcclusionIntensity

	Lighting.ShadowSoftness = 0.25
	Lighting.EnvironmentSpecularScale = 0.8
	Lighting.EnvironmentDiffuseScale = 0.9
	Lighting.ExposureCompensation = 0.1
	Lighting.AmbientOcclusionIntensity = 1

	createEffect("BloomEffect", {
		Intensity = 0.25,
		Size = 24,
		Threshold = 1.2
	}, camera)

	createEffect("ColorCorrectionEffect", {
		Brightness = 0.02,
		Contrast = 0.15,
		Saturation = 0.08,
		TintColor = Color3.fromRGB(255, 248, 240)
	}, camera)

	createEffect("SunRaysEffect", {
		Intensity = 0.08,
		Spread = 0.65
	}, camera)

	createEffect("DepthOfFieldEffect", {
		FarIntensity = 0.18,
		FocusDistance = 28,
		InFocusRadius = 22,
		NearIntensity = 0.08
	}, camera)

	local existingAtmo = Lighting:FindFirstChildOfClass("Atmosphere")
	if existingAtmo then
		savedAtmosphere = {
			instance = existingAtmo,
			Density = existingAtmo.Density,
			Offset = existingAtmo.Offset,
			Haze = existingAtmo.Haze,
			Glare = existingAtmo.Glare,
			Color = existingAtmo.Color,
			Decay = existingAtmo.Decay,
		}
		existingAtmo.Density = 0.15
		existingAtmo.Offset = 0.1
		existingAtmo.Haze = 0.8
		existingAtmo.Glare = 0.15
		existingAtmo.Color = Color3.fromRGB(210, 220, 235)
		existingAtmo.Decay = Color3.fromRGB(110, 120, 140)
	else
		createdAtmosphere = Instance.new("Atmosphere")
		createdAtmosphere.Density = 0.15
		createdAtmosphere.Offset = 0.1
		createdAtmosphere.Haze = 0.8
		createdAtmosphere.Glare = 0.15
		createdAtmosphere.Color = Color3.fromRGB(210, 220, 235)
		createdAtmosphere.Decay = Color3.fromRGB(110, 120, 140)
		createdAtmosphere.Parent = Lighting
	end
end

local function disableGraphicBoost()
	cancelTweens()

	for _, effect in ipairs(boostEffects) do
		if effect and effect.Parent then
			effect:Destroy()
		end
	end
	table.clear(boostEffects)

	if savedAtmosphere and savedAtmosphere.instance and savedAtmosphere.instance.Parent then
		local atmo = savedAtmosphere.instance
		atmo.Density = savedAtmosphere.Density
		atmo.Offset = savedAtmosphere.Offset
		atmo.Haze = savedAtmosphere.Haze
		atmo.Glare = savedAtmosphere.Glare
		atmo.Color = savedAtmosphere.Color
		atmo.Decay = savedAtmosphere.Decay
		savedAtmosphere = nil
	end

	if createdAtmosphere then
		createdAtmosphere:Destroy()
		createdAtmosphere = nil
	end

	for prop, value in pairs(savedLighting) do
		Lighting[prop] = value
	end
	table.clear(savedLighting)

	local camera = workspace.CurrentCamera
	if camera and savedFOV then
		local fovTween = TweenService:Create(camera, TWEEN_INFO, { FieldOfView = savedFOV })
		table.insert(activeTweens, fovTween)
		fovTween:Play()
		savedFOV = nil
	end
end

-- ==========================================
-- 2. BOOST FPS (PARTICLES, SHADOWS, LIGHTS, TERRAIN)
-- ==========================================
local function enableBoostFps()
	savedFpsLighting = {
		GlobalShadows = Lighting.GlobalShadows,
		EnvironmentSpecularScale = Lighting.EnvironmentSpecularScale,
		EnvironmentDiffuseScale = Lighting.EnvironmentDiffuseScale,
		AmbientOcclusionIntensity = Lighting.AmbientOcclusionIntensity,
	}

	table.clear(savedFpsInstances)

	local terrain = workspace:FindFirstChildOfClass("Terrain")
	if terrain then
		savedTerrainDecoration = terrain.Decoration
		terrain.Decoration = false
	end

	for _, desc in ipairs(workspace:GetDescendants()) do
		if desc:IsA("ParticleEmitter") or desc:IsA("Beam") or desc:IsA("Trail") then
			savedFpsInstances[desc] = { Enabled = desc.Enabled }
			desc.Enabled = false
		elseif desc:IsA("PointLight") or desc:IsA("SpotLight") or desc:IsA("SurfaceLight") then
			if desc.Shadows then
				savedFpsInstances[desc] = { Shadows = true }
				desc.Shadows = false
			end
		elseif desc:IsA("BasePart") and not desc:IsA("Terrain") then
			if desc.CastShadow then
				savedFpsInstances[desc] = { CastShadow = true }
				desc.CastShadow = false
			end
		end
	end

	Lighting.GlobalShadows = false
	Lighting.EnvironmentSpecularScale = 0
	Lighting.EnvironmentDiffuseScale = 0.5
	Lighting.AmbientOcclusionIntensity = 0
end

local function disableBoostFps()
	for inst, state in pairs(savedFpsInstances) do
		if inst and inst.Parent then
			if state.Enabled ~= nil then
				inst.Enabled = state.Enabled
			end
			if state.Shadows ~= nil then
				inst.Shadows = state.Shadows
			end
			if state.CastShadow ~= nil then
				inst.CastShadow = state.CastShadow
			end
		end
	end
	table.clear(savedFpsInstances)

	local terrain = workspace:FindFirstChildOfClass("Terrain")
	if terrain and savedTerrainDecoration ~= nil then
		terrain.Decoration = savedTerrainDecoration
		savedTerrainDecoration = nil
	end

	for prop, value in pairs(savedFpsLighting) do
		Lighting[prop] = value
	end
	table.clear(savedFpsLighting)
end

-- ==========================================
-- 3. REDUCE GRAPHICS (0 - 100)
-- ==========================================
local function applyReduceGraphics(scale)
	local t = math.clamp(scale / 100, 0, 1)

	if not next(savedReduceLighting) then
		savedReduceLighting = {
			GlobalShadows = Lighting.GlobalShadows,
			ShadowSoftness = Lighting.ShadowSoftness,
			EnvironmentSpecularScale = Lighting.EnvironmentSpecularScale,
			EnvironmentDiffuseScale = Lighting.EnvironmentDiffuseScale,
			Brightness = Lighting.Brightness,
			AmbientOcclusionIntensity = Lighting.AmbientOcclusionIntensity,
		}
	end

	Lighting.ShadowSoftness = math.lerp(savedReduceLighting.ShadowSoftness, 1, t)
	Lighting.EnvironmentSpecularScale = math.lerp(savedReduceLighting.EnvironmentSpecularScale, 0, t)
	Lighting.EnvironmentDiffuseScale = math.lerp(savedReduceLighting.EnvironmentDiffuseScale, 0.35, t)
	Lighting.Brightness = math.lerp(savedReduceLighting.Brightness, math.max(0.8, savedReduceLighting.Brightness * 0.8), t)
	Lighting.AmbientOcclusionIntensity = math.lerp(savedReduceLighting.AmbientOcclusionIntensity, 0, t)

	if t >= 0.7 then
		Lighting.GlobalShadows = false
	else
		Lighting.GlobalShadows = savedReduceLighting.GlobalShadows
	end

	local atmo = Lighting:FindFirstChildOfClass("Atmosphere")
	if atmo then
		if not savedReduceAtmo then
			savedReduceAtmo = {
				instance = atmo,
				Density = atmo.Density,
				Haze = atmo.Haze,
			}
		end
		atmo.Density = math.lerp(savedReduceAtmo.Density, 0, t)
		atmo.Haze = math.lerp(savedReduceAtmo.Haze, 0, t)
	end
end

local function disableReduceGraphics()
	for prop, value in pairs(savedReduceLighting) do
		Lighting[prop] = value
	end
	table.clear(savedReduceLighting)

	if savedReduceAtmo and savedReduceAtmo.instance and savedReduceAtmo.instance.Parent then
		savedReduceAtmo.instance.Density = savedReduceAtmo.Density
		savedReduceAtmo.instance.Haze = savedReduceAtmo.Haze
	end
	savedReduceAtmo = nil
end

-- ==========================================
-- 4. LIGHTING PRESETS
-- ==========================================
local function clearPresetEffects()
	if presetColorCorrection then
		presetColorCorrection:Destroy()
		presetColorCorrection = nil
	end
	if presetColorGrading then
		presetColorGrading:Destroy()
		presetColorGrading = nil
	end
end

local function applyPreset(name)
	activePreset = name
	clearPresetEffects()

	if name == "Default" then
		Lighting.ClockTime = savedPresetLighting.ClockTime
		Lighting.GeographicLatitude = savedPresetLighting.GeographicLatitude
		Lighting.Ambient = savedPresetLighting.Ambient
		Lighting.OutdoorAmbient = savedPresetLighting.OutdoorAmbient
		Lighting.ColorShift_Top = savedPresetLighting.ColorShift_Top
		Lighting.ExposureCompensation = savedPresetLighting.ExposureCompensation
		Lighting.AmbientOcclusionIntensity = savedPresetLighting.AmbientOcclusionIntensity
		return
	end

	local parentTarget = workspace.CurrentCamera or Lighting
	presetColorCorrection = Instance.new("ColorCorrectionEffect")
	presetColorCorrection.Name = "AngelPresetCC"

	presetColorGrading = Instance.new("ColorGradingEffect")
	presetColorGrading.Name = "AngelPresetCG"
	presetColorGrading.TonemapperPreset = Enum.TonemapperPreset.Default

	if name == "Golden" then
		Lighting.ClockTime = 17.5
		Lighting.GeographicLatitude = 25
		Lighting.Ambient = Color3.fromRGB(95, 70, 50)
		Lighting.OutdoorAmbient = Color3.fromRGB(165, 115, 75)
		Lighting.ColorShift_Top = Color3.fromRGB(255, 195, 130)
		presetColorCorrection.TintColor = Color3.fromRGB(255, 225, 190)
		presetColorCorrection.Contrast = 0.12
		presetColorCorrection.Saturation = 0.18
	elseif name == "Night" then
		Lighting.ClockTime = 22.2
		Lighting.GeographicLatitude = 41
		Lighting.Ambient = Color3.fromRGB(30, 45, 75)
		Lighting.OutdoorAmbient = Color3.fromRGB(45, 65, 105)
		Lighting.ColorShift_Top = Color3.fromRGB(120, 175, 255)
		presetColorCorrection.TintColor = Color3.fromRGB(185, 215, 255)
		presetColorCorrection.Contrast = 0.2
		presetColorCorrection.Saturation = 0.25
	elseif name == "Noir" then
		Lighting.ClockTime = 14.0
		Lighting.GeographicLatitude = 35
		Lighting.Ambient = Color3.fromRGB(60, 60, 65)
		Lighting.OutdoorAmbient = Color3.fromRGB(115, 115, 120)
		Lighting.ColorShift_Top = Color3.fromRGB(220, 220, 225)
		presetColorCorrection.TintColor = Color3.fromRGB(255, 255, 255)
		presetColorCorrection.Contrast = 0.35
		presetColorCorrection.Saturation = -1
	elseif name == "Retro" then
		Lighting.ClockTime = 12.0
		Lighting.Ambient = Color3.fromRGB(90, 90, 95)
		Lighting.OutdoorAmbient = Color3.fromRGB(145, 145, 150)
		presetColorCorrection.Contrast = -0.05
		presetColorCorrection.Saturation = -0.1
		presetColorGrading.TonemapperPreset = Enum.TonemapperPreset.Retro
	end

	presetColorCorrection.Parent = parentTarget
	presetColorGrading.Parent = parentTarget
end

-- ==========================================
-- ANGEL GUI
-- ==========================================
local gui = Instance.new("ScreenGui")
gui.Name = "AngelGraphicsPanelGUI"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = playerGui

-- Letterbox bars (optional cinema toggle)
local topBar = Instance.new("Frame")
topBar.Name = "TopLetterbox"
topBar.Size = UDim2.new(1, 0, 0.06, 0)
topBar.Position = UDim2.new(0, 0, 0, 0)
topBar.BackgroundColor3 = Color3.new(0, 0, 0)
topBar.BorderSizePixel = 0
topBar.BackgroundTransparency = 1
topBar.ZIndex = 1
topBar.Parent = gui

local bottomBar = Instance.new("Frame")
bottomBar.Name = "BottomLetterbox"
bottomBar.Size = UDim2.new(1, 0, 0.06, 0)
bottomBar.Position = UDim2.new(0, 0, 0.94, 0)
bottomBar.BackgroundColor3 = Color3.new(0, 0, 0)
bottomBar.BorderSizePixel = 0
bottomBar.BackgroundTransparency = 1
bottomBar.ZIndex = 1
bottomBar.Parent = gui

local panel = Instance.new("Frame")
panel.Name = "AngelPanel"
panel.Size = UDim2.fromOffset(276, 515)
panel.Position = UDim2.new(0, 18, 0.5, -257)
panel.BackgroundColor3 = Color3.fromRGB(16, 18, 24)
panel.BorderSizePixel = 0
panel.Active = true
panel.Draggable = true
panel.ZIndex = 3
panel.Parent = gui

local panelCorner = Instance.new("UICorner")
panelCorner.CornerRadius = UDim.new(0, 14)
panelCorner.Parent = panel

local panelStroke = Instance.new("UIStroke")
panelStroke.Color = Color3.fromRGB(65, 78, 110)
panelStroke.Thickness = 1.2
panelStroke.Parent = panel

-- Header
local header = Instance.new("Frame")
header.Name = "Header"
header.Size = UDim2.new(1, 0, 0, 42)
header.BackgroundColor3 = Color3.fromRGB(26, 30, 42)
header.BorderSizePixel = 0
header.ZIndex = 4
header.Parent = panel

local headerCorner = Instance.new("UICorner")
headerCorner.CornerRadius = UDim.new(0, 14)
headerCorner.Parent = header

local title = Instance.new("TextLabel")
title.Size = UDim2.new(0, 70, 1, 0)
title.Position = UDim2.new(0, 12, 0, 0)
title.BackgroundTransparency = 1
title.Text = "ANGEL"
title.TextColor3 = Color3.fromRGB(225, 238, 255)
title.TextSize = 15
title.Font = Enum.Font.GothamBlack
title.TextXAlignment = Enum.TextXAlignment.Left
title.ZIndex = 5
title.Parent = header

local fpsLabel = Instance.new("TextLabel")
fpsLabel.Size = UDim2.new(0, 118, 1, 0)
fpsLabel.Position = UDim2.new(0, 76, 0, 0)
fpsLabel.BackgroundTransparency = 1
fpsLabel.Text = "FPS: -- (0.0ms)"
fpsLabel.TextColor3 = Color3.fromRGB(110, 235, 155)
fpsLabel.TextSize = 11
fpsLabel.Font = Enum.Font.GothamBold
fpsLabel.TextXAlignment = Enum.TextXAlignment.Left
fpsLabel.ZIndex = 5
fpsLabel.Parent = header

local guideBtn = Instance.new("TextButton")
guideBtn.Size = UDim2.fromOffset(46, 26)
guideBtn.Position = UDim2.new(1, -82, 0.5, -13)
guideBtn.BackgroundColor3 = Color3.fromRGB(48, 62, 95)
guideBtn.TextColor3 = Color3.new(1, 1, 1)
guideBtn.Text = "Guide"
guideBtn.TextSize = 11
guideBtn.Font = Enum.Font.GothamBold
guideBtn.ZIndex = 5
guideBtn.Parent = header

local guideCorner = Instance.new("UICorner")
guideCorner.CornerRadius = UDim.new(0, 7)
guideCorner.Parent = guideBtn

local collapseBtn = Instance.new("TextButton")
collapseBtn.Size = UDim2.fromOffset(26, 26)
collapseBtn.Position = UDim2.new(1, -32, 0.5, -13)
collapseBtn.BackgroundColor3 = Color3.fromRGB(40, 46, 62)
collapseBtn.TextColor3 = Color3.new(1, 1, 1)
collapseBtn.Text = "-"
collapseBtn.TextSize = 16
collapseBtn.Font = Enum.Font.GothamBold
collapseBtn.ZIndex = 5
collapseBtn.Parent = header

local collapseCorner = Instance.new("UICorner")
collapseCorner.CornerRadius = UDim.new(0, 7)
collapseCorner.Parent = collapseBtn

-- Body container
local body = Instance.new("Frame")
body.Name = "Body"
body.Size = UDim2.new(1, -24, 1, -52)
body.Position = UDim2.new(0, 12, 0, 48)
body.BackgroundTransparency = 1
body.ZIndex = 4
body.Parent = panel

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 8)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = body

local function makeToggleButton(order, labelText)
	local btn = Instance.new("TextButton")
	btn.LayoutOrder = order
	btn.Size = UDim2.new(1, 0, 0, 36)
	btn.BackgroundColor3 = Color3.fromRGB(32, 36, 48)
	btn.TextColor3 = Color3.new(1, 1, 1)
	btn.Text = labelText .. ": OFF"
	btn.TextSize = 12
	btn.Font = Enum.Font.GothamBold
	btn.ZIndex = 5
	btn.Parent = body

	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 9)
	c.Parent = btn
	return btn
end

-- 1. Graphic Boost
local graphicBoostBtn = makeToggleButton(1, "1. Graphic Boost [F7]")

-- 2. Boost FPS
local boostFpsBtn = makeToggleButton(2, "2. Boost FPS [F8]")

-- 3. Reduce Graphics (Slider + Input + Toggle)
local reduceBox = Instance.new("Frame")
reduceBox.LayoutOrder = 3
reduceBox.Size = UDim2.new(1, 0, 0, 114)
reduceBox.BackgroundColor3 = Color3.fromRGB(24, 28, 38)
reduceBox.BorderSizePixel = 0
reduceBox.ZIndex = 5
reduceBox.Parent = body

local reduceCorner = Instance.new("UICorner")
reduceCorner.CornerRadius = UDim.new(0, 10)
reduceCorner.Parent = reduceBox

local scaleHeader = Instance.new("TextLabel")
scaleHeader.Size = UDim2.new(1, -68, 0, 22)
scaleHeader.Position = UDim2.new(0, 8, 0, 6)
scaleHeader.BackgroundTransparency = 1
scaleHeader.Text = "3. Reduce Scale: " .. tostring(reduceScale) .. "/100"
scaleHeader.TextColor3 = Color3.fromRGB(195, 205, 225)
scaleHeader.TextSize = 12
scaleHeader.Font = Enum.Font.GothamSemibold
scaleHeader.TextXAlignment = Enum.TextXAlignment.Left
scaleHeader.ZIndex = 6
scaleHeader.Parent = reduceBox

local scaleInput = Instance.new("TextBox")
scaleInput.Size = UDim2.fromOffset(48, 22)
scaleInput.Position = UDim2.new(1, -56, 0, 6)
scaleInput.BackgroundColor3 = Color3.fromRGB(14, 16, 22)
scaleInput.TextColor3 = Color3.new(1, 1, 1)
scaleInput.Text = tostring(reduceScale)
scaleInput.TextSize = 12
scaleInput.Font = Enum.Font.GothamBold
scaleInput.ClearTextOnFocus = false
scaleInput.ZIndex = 6
scaleInput.Parent = reduceBox

local inputCorner = Instance.new("UICorner")
inputCorner.CornerRadius = UDim.new(0, 6)
inputCorner.Parent = scaleInput

local sliderTrack = Instance.new("Frame")
sliderTrack.Size = UDim2.new(1, -16, 0, 10)
sliderTrack.Position = UDim2.new(0, 8, 0, 40)
sliderTrack.BackgroundColor3 = Color3.fromRGB(45, 52, 70)
sliderTrack.BorderSizePixel = 0
sliderTrack.ZIndex = 6
sliderTrack.Parent = reduceBox

local trackCorner = Instance.new("UICorner")
trackCorner.CornerRadius = UDim.new(1, 0)
trackCorner.Parent = sliderTrack

local sliderFill = Instance.new("Frame")
sliderFill.Size = UDim2.new(reduceScale / 100, 0, 1, 0)
sliderFill.BackgroundColor3 = Color3.fromRGB(225, 145, 35)
sliderFill.BorderSizePixel = 0
sliderFill.ZIndex = 7
sliderFill.Parent = sliderTrack

local fillCorner = Instance.new("UICorner")
fillCorner.CornerRadius = UDim.new(1, 0)
fillCorner.Parent = sliderFill

local sliderKnob = Instance.new("TextButton")
sliderKnob.Size = UDim2.fromOffset(18, 18)
sliderKnob.AnchorPoint = Vector2.new(0.5, 0.5)
sliderKnob.Position = UDim2.new(reduceScale / 100, 0, 0.5, 0)
sliderKnob.BackgroundColor3 = Color3.fromRGB(255, 240, 210)
sliderKnob.Text = ""
sliderKnob.ZIndex = 8
sliderKnob.Parent = sliderTrack

local knobCorner = Instance.new("UICorner")
knobCorner.CornerRadius = UDim.new(1, 0)
knobCorner.Parent = sliderKnob

local reduceToggleBtn = Instance.new("TextButton")
reduceToggleBtn.Size = UDim2.new(1, -16, 0, 32)
reduceToggleBtn.Position = UDim2.new(0, 8, 0, 72)
reduceToggleBtn.BackgroundColor3 = Color3.fromRGB(38, 42, 56)
reduceToggleBtn.TextColor3 = Color3.new(1, 1, 1)
reduceToggleBtn.Text = "Reduce Graphics [F9]: OFF"
reduceToggleBtn.TextSize = 12
reduceToggleBtn.Font = Enum.Font.GothamBold
reduceToggleBtn.ZIndex = 6
reduceToggleBtn.Parent = reduceBox

local reduceBtnCorner = Instance.new("UICorner")
reduceBtnCorner.CornerRadius = UDim.new(0, 8)
reduceBtnCorner.Parent = reduceToggleBtn

-- 4. Auto-Guard Low FPS
local autoGuardBtn = makeToggleButton(4, "4. Auto-Guard <30 FPS [F10]")

-- 5. Letterbox Bars Toggle
local letterboxBtn = makeToggleButton(5, "5. Cinema Letterbox [F11]")

-- 6. Quick Lighting Presets (2x3 grid)
local presetBox = Instance.new("Frame")
presetBox.LayoutOrder = 6
presetBox.Size = UDim2.new(1, 0, 0, 92)
presetBox.BackgroundColor3 = Color3.fromRGB(24, 28, 38)
presetBox.BorderSizePixel = 0
presetBox.ZIndex = 5
presetBox.Parent = body

local presetCorner = Instance.new("UICorner")
presetCorner.CornerRadius = UDim.new(0, 10)
presetCorner.Parent = presetBox

local presetTitle = Instance.new("TextLabel")
presetTitle.Size = UDim2.new(1, -16, 0, 20)
presetTitle.Position = UDim2.new(0, 8, 0, 4)
presetTitle.BackgroundTransparency = 1
presetTitle.Text = "6. Lighting & Tone Presets"
presetTitle.TextColor3 = Color3.fromRGB(195, 205, 225)
presetTitle.TextSize = 12
presetTitle.Font = Enum.Font.GothamSemibold
presetTitle.TextXAlignment = Enum.TextXAlignment.Left
presetTitle.ZIndex = 6
presetTitle.Parent = presetBox

local presetGrid = Instance.new("Frame")
presetGrid.Size = UDim2.new(1, -16, 0, 58)
presetGrid.Position = UDim2.new(0, 8, 0, 26)
presetGrid.BackgroundTransparency = 1
presetGrid.ZIndex = 6
presetGrid.Parent = presetBox

local gridLayout = Instance.new("UIGridLayout")
gridLayout.CellSize = UDim2.new(1/3, -4, 0, 26)
gridLayout.CellPadding = UDim2.fromOffset(5, 5)
gridLayout.SortOrder = Enum.SortOrder.LayoutOrder
gridLayout.Parent = presetGrid

local presetButtons = {}
local presetNames = { "Default", "Golden", "Night", "Noir", "Retro" }

local function refreshPresetButtons()
	for name, btn in pairs(presetButtons) do
		if name == activePreset then
			btn.BackgroundColor3 = Color3.fromRGB(65, 110, 210)
		else
			btn.BackgroundColor3 = Color3.fromRGB(38, 44, 60)
		end
	end
end

for idx, name in ipairs(presetNames) do
	local pBtn = Instance.new("TextButton")
	pBtn.LayoutOrder = idx
	pBtn.BackgroundColor3 = Color3.fromRGB(38, 44, 60)
	pBtn.TextColor3 = Color3.new(1, 1, 1)
	pBtn.Text = name
	pBtn.TextSize = 11
	pBtn.Font = Enum.Font.GothamBold
	pBtn.ZIndex = 7
	pBtn.Parent = presetGrid

	local pc = Instance.new("UICorner")
	pc.CornerRadius = UDim.new(0, 7)
	pc.Parent = pBtn

	presetButtons[name] = pBtn
	pBtn.Activated:Connect(function()
		applyPreset(name)
		refreshPresetButtons()
	end)
end
refreshPresetButtons()

-- 7. Reset All + Shortcut Hint
local actionRow = Instance.new("Frame")
actionRow.LayoutOrder = 7
actionRow.Size = UDim2.new(1, 0, 0, 30)
actionRow.BackgroundTransparency = 1
actionRow.ZIndex = 5
actionRow.Parent = body

local resetAllBtn = Instance.new("TextButton")
resetAllBtn.Size = UDim2.new(0.42, -3, 1, 0)
resetAllBtn.BackgroundColor3 = Color3.fromRGB(125, 45, 55)
resetAllBtn.TextColor3 = Color3.new(1, 1, 1)
resetAllBtn.Text = "Reset All"
resetAllBtn.TextSize = 11
resetAllBtn.Font = Enum.Font.GothamBold
resetAllBtn.ZIndex = 6
resetAllBtn.Parent = actionRow

local resetCorner = Instance.new("UICorner")
resetCorner.CornerRadius = UDim.new(0, 7)
resetCorner.Parent = resetAllBtn

local hintLabel = Instance.new("TextLabel")
hintLabel.Size = UDim2.new(0.58, -3, 1, 0)
hintLabel.Position = UDim2.new(0.42, 6, 0, 0)
hintLabel.BackgroundTransparency = 1
hintLabel.Text = "F6: Hide/Show Panel"
hintLabel.TextColor3 = Color3.fromRGB(145, 156, 182)
hintLabel.TextSize = 11
hintLabel.Font = Enum.Font.GothamSemibold
hintLabel.TextXAlignment = Enum.TextXAlignment.Right
hintLabel.ZIndex = 6
hintLabel.Parent = actionRow

-- ==========================================
-- GUIDE MODAL (COMPUTER / PHONE / CONSOLE)
-- ==========================================
local guideModal = Instance.new("Frame")
guideModal.Name = "AngelGuideModal"
guideModal.Size = UDim2.fromOffset(340, 330)
guideModal.Position = UDim2.new(0.5, -170, 0.5, -165)
guideModal.BackgroundColor3 = Color3.fromRGB(18, 21, 28)
guideModal.BorderSizePixel = 0
guideModal.Visible = false
guideModal.Active = true
guideModal.Draggable = true
guideModal.ZIndex = 20
guideModal.Parent = gui

local gmCorner = Instance.new("UICorner")
gmCorner.CornerRadius = UDim.new(0, 14)
gmCorner.Parent = guideModal

local gmStroke = Instance.new("UIStroke")
gmStroke.Color = Color3.fromRGB(95, 125, 200)
gmStroke.Thickness = 1.4
gmStroke.Parent = guideModal

local gmHeader = Instance.new("TextLabel")
gmHeader.Size = UDim2.new(1, -46, 0, 38)
gmHeader.Position = UDim2.new(0, 14, 0, 0)
gmHeader.BackgroundTransparency = 1
gmHeader.Text = "ANGEL — USER GUIDE"
gmHeader.TextColor3 = Color3.fromRGB(225, 238, 255)
gmHeader.TextSize = 14
gmHeader.Font = Enum.Font.GothamBlack
gmHeader.TextXAlignment = Enum.TextXAlignment.Left
gmHeader.ZIndex = 21
gmHeader.Parent = guideModal

local gmClose = Instance.new("TextButton")
gmClose.Size = UDim2.fromOffset(26, 26)
gmClose.Position = UDim2.new(1, -34, 0, 6)
gmClose.BackgroundColor3 = Color3.fromRGB(150, 48, 52)
gmClose.TextColor3 = Color3.new(1, 1, 1)
gmClose.Text = "X"
gmClose.TextSize = 13
gmClose.Font = Enum.Font.GothamBold
gmClose.ZIndex = 21
gmClose.Parent = guideModal

local gmcCorner = Instance.new("UICorner")
gmcCorner.CornerRadius = UDim.new(0, 7)
gmcCorner.Parent = gmClose

local tabRow = Instance.new("Frame")
tabRow.Size = UDim2.new(1, -24, 0, 30)
tabRow.Position = UDim2.new(0, 12, 0, 40)
tabRow.BackgroundTransparency = 1
tabRow.ZIndex = 21
tabRow.Parent = guideModal

local tabLayout = Instance.new("UIListLayout")
tabLayout.FillDirection = Enum.FillDirection.Horizontal
tabLayout.Padding = UDim.new(0, 6)
tabLayout.Parent = tabRow

local guideText = Instance.new("TextLabel")
guideText.Size = UDim2.new(1, -28, 1, -92)
guideText.Position = UDim2.new(0, 14, 0, 78)
guideText.BackgroundColor3 = Color3.fromRGB(24, 28, 38)
guideText.TextColor3 = Color3.fromRGB(220, 228, 245)
guideText.TextSize = 11
guideText.Font = Enum.Font.Gotham
guideText.TextWrapped = true
guideText.TextXAlignment = Enum.TextXAlignment.Left
guideText.TextYAlignment = Enum.TextYAlignment.Top
guideText.ZIndex = 21
guideText.Parent = guideModal

local gtCorner = Instance.new("UICorner")
gtCorner.CornerRadius = UDim.new(0, 10)
gtCorner.Parent = guideText

local gtPadding = Instance.new("UIPadding")
gtPadding.PaddingTop = UDim.new(0, 10)
gtPadding.PaddingLeft = UDim.new(0, 10)
gtPadding.PaddingRight = UDim.new(0, 10)
gtPadding.PaddingBottom = UDim.new(0, 10)
gtPadding.Parent = guideText

local GUIDE_CONTENT = {
	Computer = [[
COMPUTER (PC / MAC) GUIDE:
• Click toggles to turn Graphic Boost, Boost FPS, Reduce Graphics, Auto-Guard, or Letterbox ON/OFF.
• Drag the Reduce Scale slider OR type 0–100 and press Enter.
• Click Presets (Default, Golden, Night, Noir, Retro) or Reset All.

SHORTCUTS:
• F6: Hide/Show Panel | F7: Graphic Boost | F8: Boost FPS
• F9: Reduce Graphics | F10: Auto-Guard | F11: Letterbox
]],
	Phone = [[
PHONE / TABLET (TOUCH) GUIDE:
• Tap any button once to toggle features ON/OFF.
• Drag the Angel header to move the panel away from your controls.
• Tap or drag the orange slider to set Reduce Graphics (0–100).
• Tap "-" to collapse the panel, and enable Auto-Guard (<30 FPS) for smoother mobile play.
• Tap Reset All anytime to restore default settings.
]],
	Console = [[
CONSOLE (GAMEPAD) GUIDE:
• Use the UI selection button (Select / View / Touchpad) to focus the Angel panel.
• Navigate buttons, presets, and Guide tabs with the D-Pad or Left Stick.
• Press A / Cross to toggle options ON/OFF or type in Reduce Scale.
• Collapse with "-" when playing so the panel stays minimal.
]]
}

local tabButtons = {}
local function selectGuideTab(platform)
	activeGuideTab = platform
	guideText.Text = GUIDE_CONTENT[platform]
	for name, btn in pairs(tabButtons) do
		btn.BackgroundColor3 = (name == platform)
			and Color3.fromRGB(65, 110, 210)
			or Color3.fromRGB(36, 42, 58)
	end
end

for _, platform in ipairs({ "Computer", "Phone", "Console" }) do
	local tBtn = Instance.new("TextButton")
	tBtn.Size = UDim2.new(1/3, -4, 1, 0)
	tBtn.BackgroundColor3 = Color3.fromRGB(36, 42, 58)
	tBtn.TextColor3 = Color3.new(1, 1, 1)
	tBtn.Text = platform
	tBtn.TextSize = 12
	tBtn.Font = Enum.Font.GothamBold
	tBtn.ZIndex = 22
	tBtn.Parent = tabRow

	local tc = Instance.new("UICorner")
	tc.CornerRadius = UDim.new(0, 7)
	tc.Parent = tBtn

	tabButtons[platform] = tBtn
	tBtn.Activated:Connect(function()
		selectGuideTab(platform)
	end)
end
selectGuideTab("Computer")

guideBtn.Activated:Connect(function()
	guideModal.Visible = not guideModal.Visible
end)

gmClose.Activated:Connect(function()
	guideModal.Visible = false
end)

-- ==========================================
-- TOGGLES, SLIDER, RESET & SHORTCUTS
-- ==========================================
local function setReduceScale(value)
	reduceScale = clamp0to100(value)
	scaleInput.Text = tostring(reduceScale)
	scaleHeader.Text = "3. Reduce Scale: " .. tostring(reduceScale) .. "/100"
	sliderFill.Size = UDim2.new(reduceScale / 100, 0, 1, 0)
	sliderKnob.Position = UDim2.new(reduceScale / 100, 0, 0.5, 0)
	if reduceGraphicsActive then
		applyReduceGraphics(reduceScale)
		reduceToggleBtn.Text = "Reduce Graphics [F9]: ON (" .. tostring(reduceScale) .. ")"
	end
end

local function toggleGraphicBoost()
	graphicBoostActive = not graphicBoostActive
	if graphicBoostActive then
		enableGraphicBoost()
		graphicBoostBtn.Text = "1. Graphic Boost [F7]: ON"
		graphicBoostBtn.BackgroundColor3 = Color3.fromRGB(0, 125, 75)
	else
		disableGraphicBoost()
		graphicBoostBtn.Text = "1. Graphic Boost [F7]: OFF"
		graphicBoostBtn.BackgroundColor3 = Color3.fromRGB(32, 36, 48)
	end
end

local function toggleBoostFps()
	boostFpsActive = not boostFpsActive
	if boostFpsActive then
		enableBoostFps()
		boostFpsBtn.Text = "2. Boost FPS [F8]: ON"
		boostFpsBtn.BackgroundColor3 = Color3.fromRGB(0, 105, 160)
	else
		disableBoostFps()
		boostFpsBtn.Text = "2. Boost FPS [F8]: OFF"
		boostFpsBtn.BackgroundColor3 = Color3.fromRGB(32, 36, 48)
	end
end

local function toggleReduceGraphics()
	setReduceScale(scaleInput.Text)
	reduceGraphicsActive = not reduceGraphicsActive
	if reduceGraphicsActive then
		applyReduceGraphics(reduceScale)
		reduceToggleBtn.Text = "Reduce Graphics [F9]: ON (" .. tostring(reduceScale) .. ")"
		reduceToggleBtn.BackgroundColor3 = Color3.fromRGB(165, 95, 15)
	else
		disableReduceGraphics()
		reduceToggleBtn.Text = "Reduce Graphics [F9]: OFF"
		reduceToggleBtn.BackgroundColor3 = Color3.fromRGB(38, 42, 56)
	end
end

local function toggleAutoGuard()
	autoGuardActive = not autoGuardActive
	if autoGuardActive then
		autoGuardBtn.Text = "4. Auto-Guard <30 FPS [F10]: ON"
		autoGuardBtn.BackgroundColor3 = Color3.fromRGB(120, 65, 175)
	else
		autoGuardBtn.Text = "4. Auto-Guard <30 FPS [F10]: OFF"
		autoGuardBtn.BackgroundColor3 = Color3.fromRGB(32, 36, 48)
	end
end

local function toggleLetterbox()
	letterboxActive = not letterboxActive
	local targetTransp = letterboxActive and 0 or 1
	local t1 = TweenService:Create(topBar, TWEEN_INFO, { BackgroundTransparency = targetTransp })
	local t2 = TweenService:Create(bottomBar, TWEEN_INFO, { BackgroundTransparency = targetTransp })
	table.insert(activeTweens, t1)
	table.insert(activeTweens, t2)
	t1:Play()
	t2:Play()

	if letterboxActive then
		letterboxBtn.Text = "5. Cinema Letterbox [F11]: ON"
		letterboxBtn.BackgroundColor3 = Color3.fromRGB(55, 85, 145)
	else
		letterboxBtn.Text = "5. Cinema Letterbox [F11]: OFF"
		letterboxBtn.BackgroundColor3 = Color3.fromRGB(32, 36, 48)
	end
end

local function resetAll()
	if graphicBoostActive then toggleGraphicBoost() end
	if boostFpsActive then toggleBoostFps() end
	if reduceGraphicsActive then toggleReduceGraphics() end
	if autoGuardActive then toggleAutoGuard() end
	if letterboxActive then toggleLetterbox() end
	applyPreset("Default")
	refreshPresetButtons()
end

graphicBoostBtn.Activated:Connect(toggleGraphicBoost)
boostFpsBtn.Activated:Connect(toggleBoostFps)
reduceToggleBtn.Activated:Connect(toggleReduceGraphics)
autoGuardBtn.Activated:Connect(toggleAutoGuard)
letterboxBtn.Activated:Connect(toggleLetterbox)
resetAllBtn.Activated:Connect(resetAll)

scaleInput.FocusLost:Connect(function()
	setReduceScale(scaleInput.Text)
end)

-- Slider Dragging (Mouse & Touch)
local draggingSlider = false
local function updateSliderFromX(absX)
	local trackPos = sliderTrack.AbsolutePosition.X
	local trackWidth = sliderTrack.AbsoluteSize.X
	if trackWidth <= 0 then return end
	local pct = math.clamp((absX - trackPos) / trackWidth, 0, 1)
	setReduceScale(pct * 100)
end

sliderKnob.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		draggingSlider = true
		updateSliderFromX(input.Position.X)
	end
end)

sliderTrack.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		draggingSlider = true
		updateSliderFromX(input.Position.X)
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if draggingSlider and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		updateSliderFromX(input.Position.X)
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		draggingSlider = false
	end
end)

-- Collapse
local collapsed = false
collapseBtn.Activated:Connect(function()
	collapsed = not collapsed
	body.Visible = not collapsed
	collapseBtn.Text = collapsed and "+" or "-"
	panel.Size = collapsed and UDim2.fromOffset(276, 42) or UDim2.fromOffset(276, 515)
end)

-- Keyboard Shortcuts
UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end
	if input.KeyCode == Enum.KeyCode.F6 then
		panelHidden = not panelHidden
		panel.Visible = not panelHidden
	elseif input.KeyCode == Enum.KeyCode.F7 then
		toggleGraphicBoost()
	elseif input.KeyCode == Enum.KeyCode.F8 then
		toggleBoostFps()
	elseif input.KeyCode == Enum.KeyCode.F9 then
		toggleReduceGraphics()
	elseif input.KeyCode == Enum.KeyCode.F10 then
		toggleAutoGuard()
	elseif input.KeyCode == Enum.KeyCode.F11 then
		toggleLetterbox()
	end
end)

-- Live FPS + Frame Time + Auto-Guard (<30 FPS)
local frames = 0
local elapsed = 0
local lowFpsStreak = 0

RunService.RenderStepped:Connect(function(dt)
	frames += 1
	elapsed += dt
	if elapsed >= 0.5 then
		local fps = math.floor((frames / elapsed) + 0.5)
		local frameMs = (elapsed / frames) * 1000
		fpsLabel.Text = string.format("FPS: %d (%.1fms)", fps, frameMs)

		if fps >= 50 then
			fpsLabel.TextColor3 = Color3.fromRGB(110, 235, 155)
		elseif fps >= 30 then
			fpsLabel.TextColor3 = Color3.fromRGB(245, 205, 95)
		else
			fpsLabel.TextColor3 = Color3.fromRGB(245, 105, 105)
		end

		if autoGuardActive then
			if fps < 30 then
				lowFpsStreak += 1
				if lowFpsStreak >= 2 then
					lowFpsStreak = 0
					if not reduceGraphicsActive then
						reduceGraphicsActive = true
						applyReduceGraphics(reduceScale)
						reduceToggleBtn.Text = "Reduce Graphics [F9]: ON (" .. tostring(reduceScale) .. ")"
						reduceToggleBtn.BackgroundColor3 = Color3.fromRGB(165, 95, 15)
					elseif reduceScale < 100 then
						setReduceScale(math.min(100, reduceScale + 15))
					end
				end
			else
				lowFpsStreak = 0
			end
		end

		frames = 0
		elapsed = 0
	end
end)
