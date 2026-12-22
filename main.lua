--[[
    CYBER//VEX — SAILOR PIECE (Gojo / Limitless High-Contrast Edition, No Black Fills)
    Single AutoFarm Panel | Level -> Quest Giver -> Assess Quest Target -> Kill
    Proximity Damage (No AutoFarm) | Above 15-20 Studs | Auto Dodge | Independent Tower
    Quests Sub-Tabs: MELEE (King of Heroes, Strongest of History, Extra),
                     SWORDS (Shadow, AntiMagic, Extra), ACCESSORIES (Extra)
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local VirtualInputManager = game:GetService("VirtualInputManager")

local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
	Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
	LocalPlayer = Players.LocalPlayer
end

local Camera = Workspace.CurrentCamera
if not Camera then
	Workspace:GetPropertyChangedSignal("CurrentCamera"):Wait()
	Camera = Workspace.CurrentCamera
end

local GOJO_SIDEBAR_ASSET_ID = ""
local GOJO_BG_ASSET_ID = ""
local SAILOR_PIECE_PLACE_IDS = {}
local MAX_LEVEL = 20000

local REDEEM_CODES = {
	"NARUTOXSASUKE", "SHINOBIUPDATE", "UZUMAKI", "UCHIHA",
	"SORRYFORWAIT", "RIMURUUPDATE", "BIGBUGFIXX",
}

local function isAllowedPlace()
	if next(SAILOR_PIECE_PLACE_IDS) == nil then return true end
	return SAILOR_PIECE_PLACE_IDS[game.PlaceId] == true
end
if not isAllowedPlace() then return end

-- ================= LEVEL -> QUEST GIVER MAPPING =================
local LEVEL_QUEST_GIVERS = {
	{ minLv = 0,     maxLv = 249,    sea = 1, island = "Starter Island",   giver = "Thief Hunter",    mobHint = "Thief" },
	{ minLv = 250,   maxLv = 749,    sea = 1, island = "Jungle Island",    giver = "Monkey Hunter",   mobHint = "Monkey" },
	{ minLv = 750,   maxLv = 1499,   sea = 1, island = "Desert Island",    giver = "Desert Bandit",   mobHint = "Desert" },
	{ minLv = 1500,  maxLv = 2999,   sea = 1, island = "Snow Island",      giver = "Frost Rogue",     mobHint = "Frost" },
	{ minLv = 3000,  maxLv = 4999,   sea = 1, island = "Shibuya Station",  giver = "Sorcerer Hunter", mobHint = "Sorcerer" },
	{ minLv = 5000,  maxLv = 6249,   sea = 1, island = "Hollow Island",    giver = "Hollow Hunter",   mobHint = "Hollow" },
	{ minLv = 6250,  maxLv = 7999,   sea = 1, island = "Shinjuku Island",  giver = "Strong Sorcerer", mobHint = "Curse" },
	{ minLv = 8000,  maxLv = 8999,   sea = 1, island = "Slime Island",     giver = "Slime Warrior",   mobHint = "Slime" },
	{ minLv = 9000,  maxLv = 9999,   sea = 1, island = "Academy Island",   giver = "Academy Quest",   mobHint = "Student" },
	{ minLv = 10000, maxLv = 10749,  sea = 1, island = "Judgement Island", giver = "Blade Masters",   mobHint = "Blade" },
	{ minLv = 10750, maxLv = 11499,  sea = 1, island = "Soul Society",     giver = "Quincy Quest",    mobHint = "Quincy" },
	{ minLv = 11500, maxLv = 11999,  sea = 1, island = "Ninja Island",     giver = "Ninja Slayer",    mobHint = "Ninja" },
	{ minLv = 12000, maxLv = 12749,  sea = 1, island = "Lawless Island",   giver = "Arena Fighter",   mobHint = "Arena" },
	{ minLv = 12750, maxLv = 13499,  sea = 2, island = "Sea 2 Starter",    giver = "Delinquent",      mobHint = "Delinquent" },
	{ minLv = 13500, maxLv = 14499,  sea = 2, island = "Bizarre Island",   giver = "Strong Bandit",   mobHint = "Bandit" },
	{ minLv = 14500, maxLv = 15999,  sea = 2, island = "Punch Island",     giver = "Fast Ninja",      mobHint = "Ninja" },
	{ minLv = 16000, maxLv = 17999,  sea = 2, island = "Blue Planet",      giver = "Spirit Fighter",  mobHint = "Spirit" },
	{ minLv = 18000, maxLv = 18499,  sea = 2, island = "Slayer Island",    giver = "Strong Slayer",   mobHint = "Slayer" },
	{ minLv = 18500, maxLv = 999999, sea = 2, island = "Isolation Island", giver = "Ghoul Member",    mobHint = "Ghoul" },
}

local LAST_QUEST_GIVERS = {
	{ sea = 1, island = "Lawless Island",   giver = "Arena Fighter", mobHint = "Arena" },
	{ sea = 2, island = "Isolation Island", giver = "Ghoul Member",  mobHint = "Ghoul" },
}

-- ================= PALETTES & STYLES (ZERO PURE BLACK FILLS) =================
local PALETTES = {
	{
		name = "GOJO_LIMITLESS",
		accent = Color3.fromRGB(162, 108, 255),
		glow = Color3.fromRGB(110, 232, 255),
		shell = Color3.fromRGB(36, 24, 72),
		card = Color3.fromRGB(52, 36, 98),
		cardAlt = Color3.fromRGB(68, 48, 122),
		pillOff = Color3.fromRGB(82, 60, 142),
	},
	{
		name = "SIX_EYES_SKY",
		accent = Color3.fromRGB(92, 212, 255),
		glow = Color3.fromRGB(198, 148, 255),
		shell = Color3.fromRGB(28, 46, 86),
		card = Color3.fromRGB(40, 64, 114),
		cardAlt = Color3.fromRGB(54, 82, 138),
		pillOff = Color3.fromRGB(68, 98, 156),
	},
	{
		name = "HOLLOW_LILAC",
		accent = Color3.fromRGB(214, 126, 255),
		glow = Color3.fromRGB(132, 224, 255),
		shell = Color3.fromRGB(46, 24, 78),
		card = Color3.fromRGB(64, 36, 104),
		cardAlt = Color3.fromRGB(84, 48, 132),
		pillOff = Color3.fromRGB(98, 62, 148),
	},
}

local HUD_STYLES = {
	{ name = "GOJO_CARD", corner = 16, cardCorner = 11, stroke = 2.0, shellTrans = 0.06, cardTrans = 0.14 },
	{ name = "LIMITLESS_SOFT", corner = 20, cardCorner = 14, stroke = 2.4, shellTrans = 0.04, cardTrans = 0.10 },
	{ name = "CRISP_FRAME", corner = 9, cardCorner = 7, stroke = 1.6, shellTrans = 0.10, cardTrans = 0.18 },
}

local PANEL_SIZES = {
	COMPACT = { w = 570, h = 374 },
	MED = { w = 630, h = 408 },
	LARGE = { w = 690, h = 440 },
}
local PANEL_SIZE_ORDER = { "COMPACT", "MED", "LARGE" }
local FARM_STANCES = { "ABOVE", "BEHIND", "ORBIT", "GROUND" }
local FARM_MODES = { "QUEST+MOB", "BOSS", "NARUTO_SASUKE", "RAID_TOWER", "MOBS_ONLY" }
local CROSSHAIR_STYLES = { "OFF", "DOT", "CROSS", "RING", "T-SHAPE" }
local TABS = { "FARM", "QUESTS", "COMBAT", "VISUALS", "SYSTEM" }

local Config = {
	AutoFarm = false,
	AutoQuest = true,
	ProximityDamage = true,
	AutoDodge = true,
	TowerMode = false,
	AutoAttack = true,
	AutoSkills = true,
	AutoCollect = true,
	EventPriority = true,
	FarmModeIndex = 1,
	StanceIndex = 1,
	AboveHeight = 18, -- 15-20 studs
	FarmSpeed = 125,
	MaxLastIndex = 1,
	ESP_NPC = false,
	ESP_Boss = true,
	ESP_Event = true,
	CrosshairIndex = 1,
	ColorCycleEnabled = false,
	PaletteIndex = 1,
	StyleIndex = 1,
	SizeIndex = 1,
	Optimised = false,
	YTMode = false,
	ActiveTab = "FARM",
	QuestSubTab = "MELEE",
	-- Melee quests
	GetKingOfHeroes = false,
	GetStrongestOfHistory = false,
	ExtraMeleeQuest = false,
	-- Sword quests
	GetShadowSword = false,
	GetAntiMagicSword = false,
	ExtraSwordQuest = false,
	-- Accessory quests
	GetAccessories = false,
	ExtraAccessoryQuest = false,
}

-- Text colors: pure black (0,0,0) ONLY on ink/strokes/letter contrast; fills are never black
local INK = Color3.fromRGB(0, 0, 0)
local WHITE = Color3.fromRGB(255, 255, 255)
local SOFT = Color3.fromRGB(238, 232, 255)
local MINT = Color3.fromRGB(130, 255, 205)
local GOLD = Color3.fromRGB(255, 224, 128)

local function resolveGuiParent()
	if typeof(gethui) == "function" then
		local ok, hui = pcall(gethui)
		if ok and typeof(hui) == "Instance" then return hui end
	end
	local okCore, coreGui = pcall(function() return game:GetService("CoreGui") end)
	if okCore and typeof(coreGui) == "Instance" then
		local okTest = pcall(function() local f = Instance.new("Folder"); f.Parent = coreGui; f:Destroy() end)
		if okTest then return coreGui end
	end
	return LocalPlayer:WaitForChild("PlayerGui")
end

pcall(function() RunService:UnbindFromRenderStep("CyberVEX_SailorStep") end)
local guiParent = resolveGuiParent()
local old = guiParent:FindFirstChild("CyberVEX_GojoHUD")
if old then pcall(function() old:Destroy() end) end

local connections = {}
local styledShells, styledCards, styledCardAlts, styledStrokes, styledCorners = {}, {}, {}, {}, {}
local espBillboards, toggleSwitches, tabButtons, questSubButtons = {}, {}, {}, {}
local questSubFrames = {}
local savedVisualState = {}
local lastToggleTime, lastAttackTime, lastSkillTime, lastDodgeTime, lastQuestCheck, lastRouteTime = 0, 0, 0, 0, 0, 0
local orbitAngle = 0
local activeTouches, swipeStarts = {}, {}
local swipeThreePlus = false

local function track(conn) table.insert(connections, conn); return conn end
local function make(className, props, parent)
	local obj = Instance.new(className)
	for k, v in pairs(props or {}) do obj[k] = v end
	if obj:IsA("TextLabel") or obj:IsA("TextButton") then
		obj.TextStrokeColor3 = INK
		obj.TextStrokeTransparency = 0.25
	end
	obj.Parent = parent
	return obj
end
local function addCorner(obj, radius, kind)
	local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, radius or 10); c.Parent = obj
	if kind then table.insert(styledCorners, { corner = c, kind = kind }) end
	return c
end
local function addStroke(obj, color, thickness, role)
	local s = Instance.new("UIStroke"); s.Color = color; s.Thickness = thickness or 1.4; s.Parent = obj
	if role then table.insert(styledStrokes, { stroke = s, role = role }) end
	return s
end

-- ================= LEVEL, QUEST ASSESSMENT & COMBAT HELPERS =================
local function getRoot(char)
	if not char then return nil end
	local r = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
	return (r and r:IsA("BasePart")) and r or nil
end

local function getPlayerLevel()
	local ls = LocalPlayer:FindFirstChild("leaderstats")
	if ls then
		for _, child in ipairs(ls:GetChildren()) do
			local nl = string.lower(child.Name)
			if string.find(nl, "level", 1, true) or nl == "lv" or nl == "lvl" then
				local n = tonumber(child.Value)
				if n then return math.floor(n) end
			end
		end
	end
	local attrLv = LocalPlayer:GetAttribute("Level") or LocalPlayer:GetAttribute("Lv")
	if tonumber(attrLv) then return math.floor(tonumber(attrLv)) end
	return 1
end

local function getQuestGiverForLevel(lv)
	if lv >= MAX_LEVEL then
		local entry = LAST_QUEST_GIVERS[Config.MaxLastIndex] or LAST_QUEST_GIVERS[1]
		return entry, true
	end
	for _, entry in ipairs(LEVEL_QUEST_GIVERS) do
		if lv >= entry.minLv and lv <= entry.maxLv then return entry, false end
	end
	return LEVEL_QUEST_GIVERS[1], false
end

local function assessQuestTargetName()
	local pg = LocalPlayer:FindFirstChild("PlayerGui")
	if pg then
		for _, g in ipairs(pg:GetDescendants()) do
			if g:IsA("TextLabel") and g.Visible and g.Text ~= "" then
				local t = string.lower(g.Text)
				if (string.find(t, "defeat", 1, true) or string.find(t, "kill", 1, true) or string.find(t, "quest", 1, true)) and #t < 90 then
					for _, word in ipairs({ "thief", "monkey", "desert", "frost", "sorcerer", "hollow", "curse", "slime", "student", "blade", "quincy", "ninja", "arena", "delinquent", "bandit", "spirit", "slayer", "ghoul", "boss", "sasuke", "naruto" }) do
						if string.find(t, word, 1, true) then return word end
					end
				end
			end
		end
	end
	local entry = getQuestGiverForLevel(getPlayerLevel())
	return string.lower(entry.mobHint)
end

local function findPartByName(nameHint)
	local hint = string.lower(tostring(nameHint or ""))
	for _, obj in ipairs(Workspace:GetDescendants()) do
		if (obj:IsA("Model") or obj:IsA("BasePart")) and string.find(string.lower(obj.Name), hint, 1, true) then
			if obj:IsA("Model") then
				local r = getRoot(obj) or obj:FindFirstChildWhichIsA("BasePart", true)
				if r then return r.Position end
			else
				return obj.Position
			end
		end
	end
	return nil
end

local function moveToward(pos, dt, offset)
	local root = getRoot(LocalPlayer.Character)
	if not root then return end
	local desired = pos + (offset or Vector3.zero)
	local delta = desired - root.Position
	if delta.Magnitude > 1.2 then
		local step = math.min(delta.Magnitude, Config.FarmSpeed * dt)
		root.AssemblyLinearVelocity = Vector3.zero
		root.CFrame = CFrame.lookAt(root.Position + delta.Unit * step, pos)
	end
end

local function triggerPrompts()
	local root = getRoot(LocalPlayer.Character)
	if not root then return end
	for _, desc in ipairs(Workspace:GetDescendants()) do
		if desc:IsA("ProximityPrompt") and desc.Enabled then
			local p = desc.Parent and (desc.Parent:IsA("BasePart") and desc.Parent or desc.Parent:FindFirstChildWhichIsA("BasePart", true))
			if p and (p.Position - root.Position).Magnitude <= 28 then
				pcall(function()
					if fireproximityprompt then fireproximityprompt(desc)
					else desc:InputHoldBegin(); task.delay(0.05, function() pcall(function() desc:InputHoldEnd() end) end) end
				end)
			end
		end
	end
end

local function autoEquipWeapon()
	local char, backpack = LocalPlayer.Character, LocalPlayer:FindFirstChildOfClass("Backpack")
	if not char or not backpack or char:FindFirstChildOfClass("Tool") then return end
	local tool = backpack:FindFirstChildOfClass("Tool")
	if tool then pcall(function() tool.Parent = char end) end
end

local function fireMeleeAndSwordSkills(now)
	if Config.AutoAttack and (now - lastAttackTime >= 0.14) then
		lastAttackTime = now
		pcall(function()
			VirtualInputManager:SendMouseButtonEvent(Camera.ViewportSize.X * 0.5, Camera.ViewportSize.Y * 0.5, 0, true, game, 0)
			task.delay(0.02, function() pcall(function() VirtualInputManager:SendMouseButtonEvent(Camera.ViewportSize.X * 0.5, Camera.ViewportSize.Y * 0.5, 0, false, game, 0) end) end)
		end)
	end
	if Config.AutoSkills and (now - lastSkillTime >= 0.95) then
		lastSkillTime = now
		for _, kc in ipairs({ Enum.KeyCode.Z, Enum.KeyCode.X, Enum.KeyCode.C, Enum.KeyCode.V, Enum.KeyCode.F, Enum.KeyCode.R, Enum.KeyCode.T, Enum.KeyCode.G }) do
			pcall(function() VirtualInputManager:SendKeyEvent(true, kc, false, game) end)
			task.delay(0.02, function() pcall(function() VirtualInputManager:SendKeyEvent(false, kc, false, game) end) end)
		end
	end
end

local function performAutoDodge(now)
	if not Config.AutoDodge or (now - lastDodgeTime < 0.75) then return end
	local myChar, myRoot = LocalPlayer.Character, getRoot(LocalPlayer.Character)
	if not myRoot then return end
	for _, obj in ipairs(Workspace:GetDescendants()) do
		if obj:IsA("Model") and obj ~= myChar and not Players:GetPlayerFromCharacter(obj) then
			local hum, r = obj:FindFirstChildOfClass("Humanoid"), getRoot(obj)
			if hum and r and hum.Health > 0 and (r.Position - myRoot.Position).Magnitude <= 14 then
				local anim = hum:FindFirstChildOfClass("Animator")
				local attacking = false
				if anim then
					for _, tr in ipairs(anim:GetPlayingAnimationTracks()) do
						if tr.IsPlaying and tr.Speed > 0.8 then attacking = true; break end
					end
				end
				if attacking then
					lastDodgeTime = now
					local side = (myRoot.CFrame.RightVector * 14) + Vector3.new(0, 3, 0)
					myRoot.CFrame = myRoot.CFrame + side
					pcall(function()
						VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.Q, false, game)
						task.delay(0.04, function() pcall(function() VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Q, false, game) end) end)
					end)
					break
				end
			end
		end
	end
end

local function findTargetByHint(hintLower, radiusOverride)
	local myChar, myRoot = LocalPlayer.Character, getRoot(LocalPlayer.Character)
	if not myRoot then return nil end
	local bestRoot, bestScore = nil, math.huge
	for _, obj in ipairs(Workspace:GetDescendants()) do
		if obj:IsA("Model") and obj ~= myChar and not Players:GetPlayerFromCharacter(obj) then
			local hum, r = obj:FindFirstChildOfClass("Humanoid"), getRoot(obj)
			if hum and r and hum.Health > 0 then
				local dist = (r.Position - myRoot.Position).Magnitude
				if not radiusOverride or dist <= radiusOverride then
					local score = dist
					if hintLower and hintLower ~= "" and not string.find(string.lower(obj.Name), hintLower, 1, true) then
						score += 2500
					end
					if score < bestScore then bestScore = score; bestRoot = r end
				end
			end
		end
	end
	return bestRoot
end

local function moveStance(targetPos, dt)
	local stance = FARM_STANCES[Config.StanceIndex] or "ABOVE"
	local off = Vector3.new(0, Config.AboveHeight, 0) -- 15-20 studs (default 18)
	if stance == "BEHIND" then off = Vector3.new(0, 0, -10)
	elseif stance == "ORBIT" then
		orbitAngle += dt * 3.2
		off = Vector3.new(math.cos(orbitAngle) * 14, 6, math.sin(orbitAngle) * 14)
	elseif stance == "GROUND" then off = Vector3.new(0, 0, 3) end
	moveToward(targetPos, dt, off)
end

local function collectDrops()
	local root = getRoot(LocalPlayer.Character)
	if not root then return end
	for _, obj in ipairs(Workspace:GetDescendants()) do
		if obj:IsA("BasePart") then
			local n = string.lower(obj.Name)
			if string.find(n, "chest", 1, true) or string.find(n, "drop", 1, true) or string.find(n, "scroll", 1, true) then
				if (obj.Position - root.Position).Magnitude <= 95 then
					pcall(function() if firetouchinterest then firetouchinterest(root, obj, 0); firetouchinterest(root, obj, 1) end end)
				end
			end
		end
	end
end

local function clearESP()
	for _, bb in pairs(espBillboards) do pcall(function() bb:Destroy() end) end
	table.clear(espBillboards)
end

local function updateESP()
	if Config.YTMode or not (Config.ESP_NPC or Config.ESP_Boss or Config.ESP_Event) then clearESP(); return end
	local myChar, myRoot = LocalPlayer.Character, getRoot(LocalPlayer.Character)
	if not myRoot then return end
	local active = {}
	for _, obj in ipairs(Workspace:GetDescendants()) do
		if obj:IsA("Model") and obj ~= myChar and not Players:GetPlayerFromCharacter(obj) then
			local hum, r = obj:FindFirstChildOfClass("Humanoid"), getRoot(obj)
			if hum and r and hum.Health > 0 then
				local nl = string.lower(obj.Name)
				local isEv = string.find(nl, "naruto", 1, true) or string.find(nl, "sasuke", 1, true)
				local isBs = string.find(nl, "boss", 1, true) or string.find(nl, "raid", 1, true)
				if (isEv and Config.ESP_Event) or (isBs and Config.ESP_Boss) or (not isEv and not isBs and Config.ESP_NPC) then
					active[obj] = true
					local bb = espBillboards[obj]
					if not bb then
						bb = Instance.new("BillboardGui"); bb.Size = UDim2.fromOffset(162, 22); bb.StudsOffset = Vector3.new(0, 3.2, 0); bb.AlwaysOnTop = true; bb.Parent = r
						local lbl = Instance.new("TextLabel"); lbl.Size = UDim2.fromScale(1, 1); lbl.BackgroundTransparency = 0.15; lbl.BackgroundColor3 = PALETTES[Config.PaletteIndex].shell; lbl.Font = Enum.Font.GothamBold; lbl.TextSize = 9; lbl.TextStrokeColor3 = INK; lbl.TextStrokeTransparency = 0.2; lbl.Parent = bb
						Instance.new("UICorner", lbl).CornerRadius = UDim.new(0, 6); espBillboards[obj] = bb
					end
					local lbl = bb:FindFirstChildOfClass("TextLabel")
					if lbl then
						lbl.Text = string.format("%s %dHP %dst", obj.Name, math.floor(hum.Health), math.floor((r.Position - myRoot.Position).Magnitude))
						lbl.TextColor3 = isEv and GOLD or (isBs and PALETTES[Config.PaletteIndex].glow or WHITE)
					end
				end
			end
		end
	end
	for m, bb in pairs(espBillboards) do if not active[m] then pcall(function() bb:Destroy() end); espBillboards[m] = nil end end
end

local function applyOptimisation(enabled)
	Config.Optimised = enabled
	pcall(function() if setfpscap then setfpscap(enabled and 120 or 60) end end)
	if enabled then
		if not savedVisualState.captured then savedVisualState.captured = true; savedVisualState.shadows = Lighting.GlobalShadows; savedVisualState.brightness = Lighting.Brightness end
		pcall(function() Lighting.GlobalShadows = false; Lighting.Brightness = 1.5 end)
	elseif savedVisualState.captured then
		pcall(function() Lighting.GlobalShadows = savedVisualState.shadows; Lighting.Brightness = savedVisualState.brightness end)
	end
end

local function clampToViewport(frame, ox, oy)
	local vp = Camera and Camera.ViewportSize or Vector2.new(1280, 720)
	local w = frame.AbsoluteSize.X > 0 and frame.AbsoluteSize.X or frame.Size.X.Offset
	local h = frame.AbsoluteSize.Y > 0 and frame.AbsoluteSize.Y or frame.Size.Y.Offset
	frame.Position = UDim2.fromOffset(math.clamp(ox, 8, math.max(8, vp.X - w - 8)), math.clamp(oy, 8, math.max(8, vp.Y - h - 8)))
end

-- ================= GOJO GUI (ZERO BLACK FILLS) =================
local gui = make("ScreenGui", { Name = "CyberVEX_GojoHUD", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 50 }, guiParent)

local floating = make("TextButton", {
	Size = UDim2.fromOffset(68, 40), Position = UDim2.fromOffset(14, 195),
	BackgroundColor3 = PALETTES[1].card, Text = "VEX", TextColor3 = WHITE,
	Font = Enum.Font.GothamBlack, TextSize = 13, AutoButtonColor = false, Visible = true, ZIndex = 20,
}, gui)
addCorner(floating, 10, "card"); addStroke(floating, PALETTES[1].accent, 2.0, "accent"); table.insert(styledCards, floating)

local shell = make("Frame", {
	Size = UDim2.fromOffset(PANEL_SIZES.COMPACT.w, PANEL_SIZES.COMPACT.h), Position = UDim2.fromOffset(102, 56),
	BackgroundColor3 = PALETTES[1].shell, BorderSizePixel = 0, ClipsDescendants = true, Visible = false, ZIndex = 10,
}, gui)
addCorner(shell, 16, "shell"); addStroke(shell, PALETTES[1].accent, 2.2, "accent"); table.insert(styledShells, shell)

local shellGrad = Instance.new("UIGradient")
shellGrad.Rotation = 135
shellGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(64, 34, 118)),
	ColorSequenceKeypoint.new(0.55, Color3.fromRGB(38, 26, 78)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(106, 48, 152)),
})
shellGrad.Parent = shell

if GOJO_BG_ASSET_ID ~= "" then
	make("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 0.78, Image = GOJO_BG_ASSET_ID, ScaleType = Enum.ScaleType.Crop, ZIndex = 10 }, shell)
end

local sidebar = make("Frame", { Size = UDim2.new(0, 132, 1, -16), Position = UDim2.fromOffset(8, 8), BackgroundColor3 = PALETTES[1].card, BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 11 }, shell)
addCorner(sidebar, 12, "card"); addStroke(sidebar, PALETTES[1].accent, 1.4, "accent"); table.insert(styledCards, sidebar)

if GOJO_SIDEBAR_ASSET_ID ~= "" then
	make("ImageLabel", { Size = UDim2.new(1, 0, 0, 142), BackgroundTransparency = 0.1, Image = GOJO_SIDEBAR_ASSET_ID, ScaleType = Enum.ScaleType.Crop, ZIndex = 12 }, sidebar)
else
	local artBox = make("Frame", { Size = UDim2.new(1, -12, 0, 126), Position = UDim2.fromOffset(6, 6), BackgroundColor3 = PALETTES[1].cardAlt, BorderSizePixel = 0, ZIndex = 12 }, sidebar)
	addCorner(artBox, 10, "card"); addStroke(artBox, PALETTES[1].glow, 1.2, nil); table.insert(styledCardAlts, artBox)
	local eyeL = make("Frame", { Size = UDim2.fromOffset(24, 10), Position = UDim2.new(0.5, -30, 0.42, 0), BackgroundColor3 = PALETTES[1].glow, BorderSizePixel = 0, ZIndex = 13 }, artBox); addCorner(eyeL, 99, nil)
	local eyeR = make("Frame", { Size = UDim2.fromOffset(24, 10), Position = UDim2.new(0.5, 6, 0.42, 0), BackgroundColor3 = PALETTES[1].glow, BorderSizePixel = 0, ZIndex = 13 }, artBox); addCorner(eyeR, 99, nil)
	make("TextLabel", { Size = UDim2.new(1, 0, 0, 22), Position = UDim2.new(0, 0, 1, -26), BackgroundTransparency = 1, Text = "GOJO", TextColor3 = WHITE, Font = Enum.Font.GothamBlack, TextSize = 15, ZIndex = 13 }, artBox)
end

make("TextLabel", { Size = UDim2.new(1, -10, 0, 42), Position = UDim2.new(0, 5, 0, 138), BackgroundTransparency = 1, Text = "SIX EYES\nLIMITLESS\n∞", TextColor3 = PALETTES[1].glow, Font = Enum.Font.GothamBlack, TextSize = 10.5, ZIndex = 12 }, sidebar)

local statusBadge = make("TextLabel", {
	Size = UDim2.new(1, -12, 0, 82), Position = UDim2.new(0, 6, 1, -90), BackgroundColor3 = PALETTES[1].cardAlt,
	Text = "LV: 1\nFPS: 120\nABOVE: 18st", TextColor3 = MINT, Font = Enum.Font.GothamBold, TextSize = 9, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 12,
}, sidebar)
addCorner(statusBadge, 8, "card"); addStroke(statusBadge, PALETTES[1].accent, 1.0, "accent"); make("UIPadding", { PaddingLeft = UDim.new(0, 7), PaddingTop = UDim.new(0, 5) }, statusBadge); table.insert(styledCardAlts, statusBadge)

local rightArea = make("Frame", { Size = UDim2.new(1, -154, 1, -16), Position = UDim2.fromOffset(146, 8), BackgroundTransparency = 1, ZIndex = 11 }, shell)
local tabStrip = make("Frame", { Size = UDim2.new(1, -62, 0, 38), Position = UDim2.fromOffset(0, 0), BackgroundTransparency = 1, ZIndex = 12 }, rightArea)
local minBtn = make("TextButton", { Size = UDim2.fromOffset(26, 24), Position = UDim2.new(1, -56, 0, 7), BackgroundColor3 = PALETTES[1].card, Text = "—", TextColor3 = WHITE, Font = Enum.Font.GothamBold, TextSize = 12, ZIndex = 12 }, rightArea)
addCorner(minBtn, 6, "card"); addStroke(minBtn, PALETTES[1].accent, 1.2, "accent")
local closeBtn = make("TextButton", { Size = UDim2.fromOffset(26, 24), Position = UDim2.new(1, -26, 0, 7), BackgroundColor3 = PALETTES[1].card, Text = "✕", TextColor3 = WHITE, Font = Enum.Font.GothamBold, TextSize = 12, ZIndex = 12 }, rightArea)
addCorner(closeBtn, 6, "card"); addStroke(closeBtn, PALETTES[1].accent, 1.2, "accent")

local contentArea = make("Frame", { Size = UDim2.new(1, 0, 1, -46), Position = UDim2.fromOffset(0, 46), BackgroundTransparency = 1, ZIndex = 12 }, rightArea)

local pages = {}
for _, name in ipairs(TABS) do
	local sf = make("ScrollingFrame", {
		Size = UDim2.fromScale(1, 1), BackgroundColor3 = PALETTES[1].card, BorderSizePixel = 0,
		ScrollBarThickness = 3, CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
		Visible = (name == Config.ActiveTab), ZIndex = 12,
	}, contentArea)
	addCorner(sf, 12, "card"); addStroke(sf, PALETTES[1].accent, 1.4, "accent")
	make("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, sf)
	make("UIPadding", { PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8), PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }, sf)
	table.insert(styledCards, sf); pages[name] = sf
end

local function selectTab(name)
	Config.ActiveTab = name
	local pal = PALETTES[Config.PaletteIndex]
	for k, pg in pairs(pages) do pg.Visible = (k == name) end
	for k, b in pairs(tabButtons) do b.BackgroundColor3 = (k == name) and pal.accent or pal.card; b.TextColor3 = WHITE end
end

for i, name in ipairs(TABS) do
	local ws = 1 / #TABS
	local tb = make("TextButton", {
		Size = UDim2.new(ws, -4, 1, 0), Position = UDim2.new((i - 1) * ws, 2, 0, 0),
		BackgroundColor3 = (name == Config.ActiveTab) and PALETTES[1].accent or PALETTES[1].card,
		Text = name, TextColor3 = WHITE, Font = Enum.Font.GothamBold, TextSize = 9.5, ZIndex = 13,
	}, tabStrip)
	addCorner(tb, 8, "card"); addStroke(tb, PALETTES[1].accent, 1.2, "accent"); tabButtons[name] = tb
	track(tb.Activated:Connect(function() selectTab(name) end))
end

local function addPill(parent, label, initial, order, onChange)
	local val = initial
	local row = make("Frame", { Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1, LayoutOrder = order, ZIndex = 13 }, parent)
	make("TextLabel", { Size = UDim2.new(1, -56, 1, 0), BackgroundTransparency = 1, Text = label, TextColor3 = SOFT, Font = Enum.Font.GothamBold, TextSize = 9.5, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 13 }, row)
	local pill = make("TextButton", { Size = UDim2.fromOffset(46, 22), Position = UDim2.new(1, -46, 0.5, -11), BackgroundColor3 = val and PALETTES[1].accent or PALETTES[1].pillOff, Text = "", ZIndex = 13 }, row)
	addCorner(pill, 99, nil); addStroke(pill, PALETTES[1].accent, 1.1, "accent")
	local knob = make("Frame", { Size = UDim2.fromOffset(16, 16), Position = val and UDim2.new(1, -19, 0.5, -8) or UDim2.fromOffset(3, 3), BackgroundColor3 = WHITE, BorderSizePixel = 0, ZIndex = 14 }, pill); addCorner(knob, 99, nil)
	local function sync(nv)
		val = nv; local pal = PALETTES[Config.PaletteIndex]
		pill.BackgroundColor3 = val and pal.accent or pal.pillOff
		knob.Position = val and UDim2.new(1, -19, 0.5, -8) or UDim2.fromOffset(3, 3)
	end
	track(pill.Activated:Connect(function() val = not val; sync(val); onChange(val) end))
	toggleSwitches[label] = sync
end

local function addBtn(parent, label, order, onClick)
	local btn = make("TextButton", {
		Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = PALETTES[1].cardAlt,
		Text = "  " .. label, TextColor3 = WHITE, Font = Enum.Font.GothamBold, TextSize = 9.2,
		TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, LayoutOrder = order, ZIndex = 13,
	}, parent)
	addCorner(btn, 8, "card"); addStroke(btn, PALETTES[1].accent, 1.0, "accent"); table.insert(styledCardAlts, btn)
	if onClick then track(btn.Activated:Connect(onClick)) end
	return btn
end

-- ================= FARM TAB (SINGLE AUTOFARM + PROXIMITY + AUTO DODGE + TOWER) =================
local farmPg = pages.FARM
addPill(farmPg, "AUTO FARM (LVL -> QUEST -> KILL)", Config.AutoFarm, 1, function(v) Config.AutoFarm = v; lastRouteTime = os.clock() end)
addPill(farmPg, "AUTO QUEST LOOP", Config.AutoQuest, 2, function(v) Config.AutoQuest = v end)
addPill(farmPg, "PROXIMITY DAMAGE (NO FARM)", Config.ProximityDamage, 3, function(v) Config.ProximityDamage = v end)
addPill(farmPg, "AUTO DODGE ATTACKS", Config.AutoDodge, 4, function(v) Config.AutoDodge = v end)
addPill(farmPg, "TOWER (INDEPENDENT AOE)", Config.TowerMode, 5, function(v) Config.TowerMode = v end)
addPill(farmPg, "NARUTO x SASUKE PRIORITY", Config.EventPriority, 6, function(v) Config.EventPriority = v end)
local stanceBtn = addBtn(farmPg, "STANCE : " .. FARM_STANCES[Config.StanceIndex] .. " (" .. Config.AboveHeight .. "st)", 7, nil)
track(stanceBtn.Activated:Connect(function()
	Config.StanceIndex = (Config.StanceIndex % #FARM_STANCES) + 1
	Config.AboveHeight = (Config.AboveHeight >= 20) and 15 or (Config.AboveHeight + 1)
	stanceBtn.Text = "  STANCE : " .. FARM_STANCES[Config.StanceIndex] .. " (" .. Config.AboveHeight .. "st)"
end))
local maxLastBtn = addBtn(farmPg, "MAX LV LAST GIVER : SEA " .. LAST_QUEST_GIVERS[Config.MaxLastIndex].sea, 8, nil)
track(maxLastBtn.Activated:Connect(function() Config.MaxLastIndex = (Config.MaxLastIndex % #LAST_QUEST_GIVERS) + 1; maxLastBtn.Text = "  MAX LV LAST GIVER : SEA " .. LAST_QUEST_GIVERS[Config.MaxLastIndex].sea end))
addPill(farmPg, "AUTO ATTACK", Config.AutoAttack, 9, function(v) Config.AutoAttack = v end)
addPill(farmPg, "AUTO SKILLS (MELEE+SWORD)", Config.AutoSkills, 10, function(v) Config.AutoSkills = v end)
addPill(farmPg, "AUTO COLLECT DROPS", Config.AutoCollect, 11, function(v) Config.AutoCollect = v end)

-- ================= QUESTS TAB (MELEE | SWORDS | ACCESSORIES) =================
local questPg = pages.QUESTS
local subBar = make("Frame", { Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1, LayoutOrder = 1, ZIndex = 13 }, questPg)
local subNames = { "MELEE", "SWORDS", "ACCESSORIES" }

local function makeSubFrame(order)
	local f = make("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Visible = false, LayoutOrder = order, ZIndex = 13 }, questPg)
	make("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, f)
	return f
end

local meleeFrame = makeSubFrame(2)
local swordFrame = makeSubFrame(3)
local accFrame = makeSubFrame(4)
questSubFrames = { MELEE = meleeFrame, SWORDS = swordFrame, ACCESSORIES = accFrame }

local function selectSubTab(name)
	Config.QuestSubTab = name
	local pal = PALETTES[Config.PaletteIndex]
	for k, f in pairs(questSubFrames) do f.Visible = (k == name) end
	for k, b in pairs(questSubButtons) do b.BackgroundColor3 = (k == name) and pal.accent or pal.cardAlt end
end

for i, sName in ipairs(subNames) do
	local ws = 1 / #subNames
	local sb = make("TextButton", {
		Size = UDim2.new(ws, -4, 1, 0), Position = UDim2.new((i - 1) * ws, 2, 0, 0),
		BackgroundColor3 = (sName == Config.QuestSubTab) and PALETTES[1].accent or PALETTES[1].cardAlt,
		Text = sName, TextColor3 = WHITE, Font = Enum.Font.GothamBold, TextSize = 9, ZIndex = 14,
	}, subBar)
	addCorner(sb, 7, "card"); addStroke(sb, PALETTES[1].accent, 1.0, "accent"); questSubButtons[sName] = sb
	track(sb.Activated:Connect(function() selectSubTab(sName) end))
end

-- Melee quests
addPill(meleeFrame, "AUTO GET KING OF HEROES", Config.GetKingOfHeroes, 1, function(v) Config.GetKingOfHeroes = v end)
addPill(meleeFrame, "AUTO GET STRONGEST OF HISTORY", Config.GetStrongestOfHistory, 2, function(v) Config.GetStrongestOfHistory = v end)
addPill(meleeFrame, "EXTRA (HAKI / SPIRIT WARRIOR)", Config.ExtraMeleeQuest, 3, function(v) Config.ExtraMeleeQuest = v end)

-- Sword quests
addPill(swordFrame, "AUTO GET SHADOW", Config.GetShadowSword, 1, function(v) Config.GetShadowSword = v end)
addPill(swordFrame, "AUTO GET ANTIMAGIC", Config.GetAntiMagicSword, 2, function(v) Config.GetAntiMagicSword = v end)
addPill(swordFrame, "EXTRA (SUN GOD / FRIE / CASTORICE)", Config.ExtraSwordQuest, 3, function(v) Config.ExtraSwordQuest = v end)

-- Accessories quests
addPill(accFrame, "AUTO GET ACCESSORIES", Config.GetAccessories, 1, function(v) Config.GetAccessories = v end)
addPill(accFrame, "EXTRA (HALOS / KRAKEN ARMOR)", Config.ExtraAccessoryQuest, 2, function(v) Config.ExtraAccessoryQuest = v end)

selectSubTab("MELEE")

-- ================= COMBAT TAB =================
local combatPg = pages.COMBAT
local modeBtn = addBtn(combatPg, "MODE : " .. FARM_MODES[Config.FarmModeIndex], 1, nil)
track(modeBtn.Activated:Connect(function() Config.FarmModeIndex = (Config.FarmModeIndex % #FARM_MODES) + 1; modeBtn.Text = "  MODE : " .. FARM_MODES[Config.FarmModeIndex] end))
addBtn(combatPg, "PRINT DEC 2026 CODES (F9)", 2, function() print("[CyberVEX] Codes -> " .. table.concat(REDEEM_CODES, ", ")) end)

-- ================= VISUALS TAB =================
local visPg = pages.VISUALS
addPill(visPg, "ESP BOSS", Config.ESP_Boss, 1, function(v) Config.ESP_Boss = v; updateESP() end)
addPill(visPg, "ESP N×S EVENT", Config.ESP_Event, 2, function(v) Config.ESP_Event = v; updateESP() end)
addPill(visPg, "ESP NPC", Config.ESP_NPC, 3, function(v) Config.ESP_NPC = v; updateESP() end)
local chBtn = addBtn(visPg, "CROSSHAIR : " .. CROSSHAIR_STYLES[Config.CrosshairIndex], 4, nil)
track(chBtn.Activated:Connect(function() Config.CrosshairIndex = (Config.CrosshairIndex % #CROSSHAIR_STYLES) + 1; chBtn.Text = "  CROSSHAIR : " .. CROSSHAIR_STYLES[Config.CrosshairIndex] end))
addPill(visPg, "COLOR CYCLE", Config.ColorCycleEnabled, 5, function(v) Config.ColorCycleEnabled = v end)
local themeBtn = addBtn(visPg, "THEME : " .. PALETTES[Config.PaletteIndex].name, 6, nil)
local styleBtn = addBtn(visPg, "STYLE : " .. HUD_STYLES[Config.StyleIndex].name, 7, nil)

local function applyLook(animate)
	local pal, st = PALETTES[Config.PaletteIndex], HUD_STYLES[Config.StyleIndex]
	themeBtn.Text = "  THEME : " .. pal.name; styleBtn.Text = "  STYLE : " .. st.name
	local ti = TweenInfo.new(animate and 0.4 or 0.01, Enum.EasingStyle.Sine)
	shell.BackgroundTransparency = st.shellTrans
	for _, s in ipairs(styledShells) do TweenService:Create(s, ti, { BackgroundColor3 = pal.shell }):Play() end
	for _, c in ipairs(styledCards) do c.BackgroundTransparency = st.cardTrans; TweenService:Create(c, ti, { BackgroundColor3 = pal.card }):Play() end
	for _, a in ipairs(styledCardAlts) do TweenService:Create(a, ti, { BackgroundColor3 = pal.cardAlt }):Play() end
	for _, item in ipairs(styledStrokes) do
		if item.role == "accent" then item.stroke.Thickness = st.stroke; TweenService:Create(item.stroke, ti, { Color = pal.accent }):Play() end
	end
	for _, item in ipairs(styledCorners) do item.corner.CornerRadius = UDim.new(0, item.kind == "shell" and st.corner or st.cardCorner) end
	selectTab(Config.ActiveTab); selectSubTab(Config.QuestSubTab)
end
track(themeBtn.Activated:Connect(function() Config.PaletteIndex = (Config.PaletteIndex % #PALETTES) + 1; applyLook(false) end))
track(styleBtn.Activated:Connect(function() Config.StyleIndex = (Config.StyleIndex % #HUD_STYLES) + 1; applyLook(false) end))

-- ================= SYSTEM TAB =================
local sysPg = pages.SYSTEM
addPill(sysPg, "OPTIMISE LAG", Config.Optimised, 1, function(v) applyOptimisation(v) end)
local sizeBtn = addBtn(sysPg, "PANEL SIZE : " .. PANEL_SIZE_ORDER[Config.SizeIndex], 2, nil)
track(sizeBtn.Activated:Connect(function()
	Config.SizeIndex = (Config.SizeIndex % #PANEL_SIZE_ORDER) + 1; sizeBtn.Text = "  PANEL SIZE : " .. PANEL_SIZE_ORDER[Config.SizeIndex]
	local pr = PANEL_SIZES[PANEL_SIZE_ORDER[Config.SizeIndex]]; TweenService:Create(shell, TweenInfo.new(0.18), { Size = UDim2.fromOffset(pr.w, pr.h) }):Play()
end))
local function setYTMode(enabled)
	Config.YTMode = enabled
	if toggleSwitches["YT MODE"] then toggleSwitches["YT MODE"](enabled) end
	if enabled then clearESP(); shell.Visible = false; floating.Visible = false else floating.Visible = not shell.Visible; updateESP() end
end
addPill(sysPg, "YT MODE", Config.YTMode, 3, setYTMode)
local function cleanup()
	pcall(function() RunService:UnbindFromRenderStep("CyberVEX_SailorStep") end); clearESP()
	for _, c in ipairs(connections) do pcall(function() c:Disconnect() end) end; table.clear(connections); pcall(function() gui:Destroy() end)
end
addBtn(sysPg, "UNLOAD HUD", 4, cleanup)

-- ================= DRAG + DEBOUNCED TOGGLE =================
local function openPanel()
	local now = os.clock(); if now - lastToggleTime < 0.25 then return end; lastToggleTime = now
	if not Config.YTMode then shell.Visible = true; floating.Visible = false; clampToViewport(shell, shell.Position.X.Offset, shell.Position.Y.Offset) end
end
local function minimizePanel()
	local now = os.clock(); if now - lastToggleTime < 0.25 then return end; lastToggleTime = now
	shell.Visible = false; if not Config.YTMode then floating.Visible = true; clampToViewport(floating, floating.Position.X.Offset, floating.Position.Y.Offset) end
end
track(minBtn.Activated:Connect(minimizePanel)); track(closeBtn.Activated:Connect(cleanup))

local logoDrag, logoMoved, logoInput, logoStart, logoOffset = false, false, nil, Vector3.zero, Vector2.zero
track(floating.InputBegan:Connect(function(inp)
	if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
		logoDrag = true; logoMoved = false; logoInput = inp; logoStart = inp.Position; logoOffset = Vector2.new(floating.Position.X.Offset, floating.Position.Y.Offset)
	end
end))
track(UserInputService.InputChanged:Connect(function(inp)
	if logoDrag and (inp == logoInput or inp.UserInputType == Enum.UserInputType.MouseMovement) then
		local dl = inp.Position - logoStart; if dl.Magnitude >= 8 then logoMoved = true; clampToViewport(floating, logoOffset.X + dl.X, logoOffset.Y + dl.Y) end
	end
end))
track(UserInputService.InputEnded:Connect(function(inp)
	if logoDrag and inp == logoInput then local m = logoMoved; logoDrag = false; logoInput = nil; logoMoved = false; if not m then openPanel() end end
end))

local shellDrag, shellInput, shellStart, shellOffset = false, nil, Vector3.zero, Vector2.zero
track(sidebar.InputBegan:Connect(function(inp)
	if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
		shellDrag = true; shellInput = inp; shellStart = inp.Position; shellOffset = Vector2.new(shell.Position.X.Offset, shell.Position.Y.Offset)
	end
end))
track(UserInputService.InputChanged:Connect(function(inp)
	if shellDrag and (inp == shellInput or inp.UserInputType == Enum.UserInputType.MouseMovement) then
		local dl = inp.Position - shellStart; clampToViewport(shell, shellOffset.X + dl.X, shellOffset.Y + dl.Y)
	end
end))
track(UserInputService.InputEnded:Connect(function(inp) if shellDrag and inp == shellInput then shellDrag = false; shellInput = nil end end))

track(UserInputService.TouchStarted:Connect(function(inp)
	activeTouches[inp] = true; swipeStarts[inp] = inp.Position
	local n = 0; for _ in pairs(activeTouches) do n += 1 end; if n >= 3 then swipeThreePlus = true end
end))
track(UserInputService.TouchEnded:Connect(function(inp)
	local st = swipeStarts[inp]; local moved = st and ((inp.Position - st).Magnitude >= 45)
	activeTouches[inp] = nil; swipeStarts[inp] = nil
	local rem = 0; for _ in pairs(activeTouches) do rem += 1 end
	if rem == 0 then if swipeThreePlus and moved and Config.YTMode then setYTMode(false); openPanel() end; swipeThreePlus = false end
end))

task.spawn(function()
	while gui and gui.Parent do
		task.wait(5); if not gui or not gui.Parent then break end
		if Config.ColorCycleEnabled then Config.PaletteIndex = (Config.PaletteIndex % #PALETTES) + 1; applyLook(true) end
	end
end)

applyLook(false)

-- ================= MAIN LOOP =================
local fpsAccum, fpsFrames, lastEsp = 0, 0, 0
RunService:BindToRenderStep("CyberVEX_SailorStep", Enum.RenderPriority.Camera.Value + 1, function(dt)
	Camera = Workspace.CurrentCamera; if not Camera then return end
	fpsAccum += dt; fpsFrames += 1
	if fpsAccum >= 0.5 then
		local fps = math.floor(fpsFrames / fpsAccum)
		local lv = getPlayerLevel()
		local entry, isMax = getQuestGiverForLevel(lv)
		statusBadge.Text = string.format("LV: %d%s\nFPS: %d\nS%d: %s", lv, isMax and " MAX" or "", fps, entry.sea, entry.giver)
		fpsAccum = 0; fpsFrames = 0
	end

	local now = os.clock()

	-- 1. Independent Tower mode (no AutoFarm required)
	if Config.TowerMode then
		autoEquipWeapon()
		local nearMob = findTargetByHint(nil, 85)
		if nearMob then moveStance(nearMob.Position, dt); fireMeleeAndSwordSkills(now) end
		performAutoDodge(now)
	end

	-- 2. Proximity damage when standing near NPCs (no AutoFarm required)
	if Config.ProximityDamage then
		local nearNpc = findTargetByHint(nil, 28)
		if nearNpc then autoEquipWeapon(); fireMeleeAndSwordSkills(now) end
	end

	-- 3. AutoFarm: Level -> Quest Giver -> Assess Quest Target -> Kill
	if Config.AutoFarm then
		autoEquipWeapon()
		performAutoDodge(now)
		local lv = getPlayerLevel()
		local entry = getQuestGiverForLevel(lv)
		if Config.AutoQuest and (now - lastRouteTime < 3.0) then
			local giverPos = findPartByName(entry.giver)
			if giverPos then moveToward(giverPos, dt, Vector3.new(0, 3, 0)) end
			triggerPrompts()
		else
			local questTargetHint = assessQuestTargetName()
			local targetRoot = findTargetByHint(questTargetHint, nil) or findTargetByHint(nil, nil)
			if targetRoot then
				moveStance(targetRoot.Position, dt)
				fireMeleeAndSwordSkills(now)
			elseif Config.AutoQuest then
				lastRouteTime = now
			end
		end
		if Config.AutoQuest and (now - lastQuestCheck >= 6.0) then
			lastQuestCheck = now; lastRouteTime = now; triggerPrompts()
		end
		if Config.AutoCollect then collectDrops() end
	end

	if now - lastEsp >= 0.4 then lastEsp = now; pcall(updateESP) end
end)

print("[CyberVEX:SailorPiece] Gojo HUD (Zero Black Fills, Quest Sub-Tabs, Tower & Dodge) loaded.")
