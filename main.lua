--[[
    CYBER//VEX — SAILOR PIECE (Gojo / Limitless High-Contrast Edition)
    Fixed Text Legibility (Strokes + Scrims) | Gojo Portrait Slot + Fallback Emblem
    Visuals > Look (Theme & Style) | Sea 1 / Sea 2 / Endgame / Dec 2026 Naruto x Sasuke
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

-- Paste your uploaded Roblox Decal/Image asset ID here, e.g. "rbxassetid://1234567890"
local GOJO_IMAGE_ASSET_ID = ""
local SAILOR_PIECE_PLACE_IDS = {}

local REDEEM_CODES = {
	"NARUTOXSASUKE",
	"SHINOBIUPDATE",
	"UZUMAKI",
	"UCHIHA",
	"SORRYFORWAIT",
	"RIMURUUPDATE",
	"BIGBUGFIXX",
}

local function isAllowedPlace()
	if next(SAILOR_PIECE_PLACE_IDS) == nil then return true end
	return SAILOR_PIECE_PLACE_IDS[game.PlaceId] == true
end

if not isAllowedPlace() then
	warn("[CyberVEX:SailorPiece] PlaceId not in allowlist; stopped.")
	return
end

-- ================= FULL ERA PANELS =================
local PROGRESSION_PANELS = {
	{
		id = "0. UPDATE 1 -> DEC 2026",
		body = table.concat({
			"Early Era: Starter/Jungle/Desert/Snow -> Katana > Dark Blade > Gryphon",
			"Mid/Ascension: Hollow/Shinjuku/Slime (Rimuru), Academy, Judgement, Soul Society",
			"May 10 Huge Update: Cap 20,000, Sun God & Dual Wielder, Spirit Warrior, Raids",
			"Dec 2026 Naruto x Sasuke: Final Valley trials, clones, scrolls, rival bosses",
		}, "\n"),
		checklist = "CODES: " .. table.concat(REDEEM_CODES, ", ") .. "\n(Note: several Dec codes require Lv. 12,500+)",
	},
	{
		id = "1. SEA 1 (LV. 0 - 12,750)",
		body = table.concat({
			"0-249 Starter: Thief Hunter -> Thief Boss, Katana, PvP OFF, codes",
			"250-749 Jungle: Monkey Hunter -> Monkey Boss",
			"750-1,499 Desert: Desert Bandit (Gems start) -> Desert Boss",
			"1,500-2,999 Snow: Frost Rogue -> Winter Warden, Dark Blade, Artifacts (2,500)",
			"3,000-5,000 Shibuya: Sorcerer Hunter -> Panda Boss, Gryphon",
			"5,000-6,250 Hollow: Hollow Hunter, Worthiness Frag (25%) -> Aizen/Manip",
			"6,250-8,000 Shinjuku: Strong Sorcerer -> Curse Hunter",
			"8,000-9,000 Slime: Slime Warrior, DMG/CRIT tree, Keys -> Rimuru + F-move",
			"9,000-10,000 Academy: Challenge, Demonite Core x2 -> Calamity Seals",
			"10,000-10,750 Judgement: Blade Masters",
			"10,750-11,500 Soul Society/Dominion: 6 Hogyoku Frags (8,500+), Quincy",
			"11,500-12,000 Ninja: Ninja Slayer, Passive/Power Shards",
			"12,000-12,750 Lawless: Arena Fighter, Tower + Boss Rush",
		}, "\n"),
		checklist = table.concat({
			"PRE-SEA 2 CHECKLIST:",
			"[ ] Armament Haki (3-part trainer) | Observation (250k Gold + 300 Gems) | Conqueror",
			"[ ] Swords: Katana > Dark Blade > Gryphon > Soul Reaper > Shadow Monarch",
		}, "\n"),
	},
	{
		id = "2. SEA 2 (LV. 12,750 - 20,000+)",
		body = table.concat({
			"Unlock: World Island -> Sea Traveller (Ancient Frags + Map Pieces)",
			"12,750-13,500 Starter: Delinquent -> Strong Fighter, Blood Flowers -> Isolation",
			"13,500-14,500 Bizarre: Strong Bandit, Bloodline Stones & Relic Parts",
			"14,500-16,000 Punch: Fast Ninja, Crystal Defense",
			"16,000-18,000 Blue Planet: Spirit Fighter",
			"18,000-18,500 Slayer: Strong Slayer",
			"18,500-20,000+ Isolation: Ghoul Member, Black Reaper style/boss",
		}, "\n"),
		checklist = table.concat({
			"STYLES & SECRET RACES:",
			"- Spirit Warrior: Empyrean Trainer (Spirit Stones + Empyrean bloodline)",
			"- Secret Archangel: Celestial Guide (4 map halos + 3 boss halos + Secret)",
			"- Secret Reaper: Soul Harvester (1,500 NPCs, Sea 2 bosses, 10 Krakens, 10 Raids)",
		}, "\n"),
	},
	{
		id = "3. ENDGAME MIN-MAX",
		body = table.concat({
			"Swords: Sun God / Dual Wielder / Abyssal Empress / Atomic -> Ice Queen",
			"  -> Great Mage (Frieren) -> Dragon Goddess (Castorice) + Moon Slayer",
			"Collab: Naruto x Sasuke bosses, scrolls, raids & mastery drops",
		}, "\n"),
		checklist = table.concat({
			"GEAR & TRAITS:",
			"- Kraken Armor (Sea Beasts) | Max Enchants / Blessings / Ascension / Runes",
			"- Roll Celestial / Singularity / Emperor traits",
		}, "\n"),
	},
}

local FeatureMatrix = {
	Combat = {
		"Fast Attack", "Silent Aim", "Skill Z", "Skill X", "Skill C", "Skill V", "Skill F",
		"Auto Haki/Aura", "Auto Buso", "Auto Observation", "Auto Block/Parry", "Combo Cancel",
		"Crit Priority", "Boss Lock", "Multi-Hit Scan", "Hitbox Assist", "Camera Recoil Fix",
	},
	AutoFarm = {
		"Mob Farm", "Boss Farm", "Event Farm", "Raid Farm", "Tower Loop", "Boss Rush",
		"Quest Loop", "Auto Accept", "Auto Turn-In", "Auto Equip Best", "Auto Weapon",
		"Auto Style", "Auto Chest", "Auto Drops", "Safe Orbit", "Above Height", "Behind Target",
	},
	Naruto_x_Sasuke_Dec2026 = {
		"Final Valley Farm", "Clone Clear", "Scroll Magnet", "Sasuke Phase Helper",
		"Naruto Phase Helper", "Susanoo Dodge", "Kurama Burst", "Event Quest Tracker",
		"Token Milestone Alert", "Collab Boss Queue", "Rift Portal Scan",
	},
	Visuals_ESP = {
		"NPC ESP", "Boss ESP", "Event Mob ESP", "Quest NPC ESP", "Chest ESP", "Drop ESP",
		"Distance Tags", "HP Bars", "Tracers", "Highlight Glow", "Level Filter", "Offscreen Arrows",
	},
	Progression_Systems = {
		"Haki Tracker", "Artifact Helper", "Slime Key Tracker", "Calamity Seal Tracker",
		"Hogyoku Tracker", "Blood Flower Tracker", "Halo Tracker", "Enchant Preset",
	},
}

local BASE_FEATURE_COUNT = 0
for _, list in pairs(FeatureMatrix) do BASE_FEATURE_COUNT += #list end
local COMBO_FEATURE_COUNT = BASE_FEATURE_COUNT * 5 * 4

-- ================= GOJO / LIMITLESS PALETTES & STYLES =================
local PANEL_SIZES = {
	COMPACT = { w = 344, h = 404 },
	MED = { w = 390, h = 436 },
	LARGE = { w = 440, h = 468 },
}
local PANEL_SIZE_ORDER = { "COMPACT", "MED", "LARGE" }
local FARM_STANCES = { "ABOVE", "BEHIND", "ORBIT", "GROUND" }
local FARM_MODES = { "QUEST+MOB", "BOSS", "NARUTO_SASUKE", "RAID_TOWER", "MOBS_ONLY" }
local CROSSHAIR_STYLES = { "OFF", "DOT", "CROSS", "RING", "T-SHAPE" }
local TABS = { "FARM", "QUESTS", "COMBAT", "VISUALS", "SYSTEM" }

local PALETTES = {
	{
		name = "LIMITLESS_GOJO",
		accent = Color3.fromRGB(115, 245, 255),
		secondary = Color3.fromRGB(235, 95, 255),
		panel = Color3.fromRGB(26, 15, 52),
		active = Color3.fromRGB(72, 34, 132),
		surface = Color3.fromRGB(12, 8, 26),
	},
	{
		name = "HOLLOW_PURPLE",
		accent = Color3.fromRGB(228, 135, 255),
		secondary = Color3.fromRGB(95, 215, 255),
		panel = Color3.fromRGB(32, 14, 56),
		active = Color3.fromRGB(92, 32, 142),
		surface = Color3.fromRGB(14, 7, 26),
	},
	{
		name = "SIX_EYES_CYAN",
		accent = Color3.fromRGB(65, 245, 255),
		secondary = Color3.fromRGB(170, 115, 255),
		panel = Color3.fromRGB(14, 28, 52),
		active = Color3.fromRGB(24, 78, 118),
		surface = Color3.fromRGB(8, 14, 26),
	},
	{
		name = "UCHIHA_CRIMSON",
		accent = Color3.fromRGB(255, 95, 135),
		secondary = Color3.fromRGB(205, 95, 255),
		panel = Color3.fromRGB(36, 15, 38),
		active = Color3.fromRGB(96, 28, 68),
		surface = Color3.fromRGB(16, 8, 18),
	},
	{
		name = "KURAMA_AMBER",
		accent = Color3.fromRGB(255, 195, 85),
		secondary = Color3.fromRGB(255, 95, 145),
		panel = Color3.fromRGB(40, 22, 18),
		active = Color3.fromRGB(102, 52, 26),
		surface = Color3.fromRGB(18, 10, 10),
	},
}

local HUD_STYLES = {
	{ name = "GOJO_SOLID", corner = 12, btnCorner = 7, stroke = 1.8, bgTrans = 0.0, panelTrans = 0.0 },
	{ name = "LIMITLESS_NEON", corner = 16, btnCorner = 9, stroke = 2.3, bgTrans = 0.0, panelTrans = 0.04 },
	{ name = "VOID_STEALTH", corner = 5, btnCorner = 4, stroke = 1.2, bgTrans = 0.0, panelTrans = 0.08 },
	{ name = "FROST_HUD", corner = 18, btnCorner = 10, stroke = 1.5, bgTrans = 0.10, panelTrans = 0.16 },
}

local Config = {
	AutoFarm = false,
	AutoQuest = true,
	AutoAttack = true,
	AutoSkills = true,
	AutoCollect = true,
	EventPriority = true,
	FarmModeIndex = 1,
	StanceIndex = 1,
	FarmDistance = 8,
	FarmSpeed = 120,
	PanelIndex = 2,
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
	ModuleStates = {},
}

for category, list in pairs(FeatureMatrix) do
	for _, feat in ipairs(list) do
		Config.ModuleStates[category .. ":" .. feat] = (category == "Combat" or category == "AutoFarm")
	end
end

local WHITE = Color3.fromRGB(255, 255, 255)
local SOFT_TEXT = Color3.fromRGB(238, 234, 255)
local INK_STROKE = Color3.fromRGB(8, 4, 22)
local GREEN = Color3.fromRGB(115, 255, 195)
local AMBER = Color3.fromRGB(255, 220, 110)

local function resolveGuiParent()
	if typeof(gethui) == "function" then
		local ok, hui = pcall(gethui)
		if ok and typeof(hui) == "Instance" then return hui end
	end
	local okCore, coreGui = pcall(function() return game:GetService("CoreGui") end)
	if okCore and typeof(coreGui) == "Instance" then
		local testOk = pcall(function()
			local f = Instance.new("Folder")
			f.Parent = coreGui
			f:Destroy()
		end)
		if testOk then return coreGui end
	end
	return LocalPlayer:WaitForChild("PlayerGui")
end

pcall(function() RunService:UnbindFromRenderStep("CyberVEX_SailorStep") end)
local guiParent = resolveGuiParent()
local old = guiParent:FindFirstChild("CyberVEX_SailorPiece")
if old then pcall(function() old:Destroy() end) end

local connections = {}
local styledStrokes = {}
local styledPanels = {}
local styledSurfaces = {}
local styledAccents = {}
local styledCorners = {}
local espBillboards = {}
local toggleSyncers = {}
local tabPages = {}
local tabButtons = {}
local savedVisualState = {}
local lastToggleTime = 0
local lastAttackTime = 0
local lastSkillTime = 0
local lastQuestCheck = 0
local orbitAngle = 0
local activeTouches = {}
local swipeThreePlus = false
local swipeStarts = {}

local function track(conn)
	table.insert(connections, conn)
	return conn
end

local function make(className, props, parent)
	local obj = Instance.new(className)
	for k, v in pairs(props or {}) do obj[k] = v end
	if obj:IsA("TextLabel") or obj:IsA("TextButton") then
		if obj.TextStrokeTransparency == 0 or props == nil or props.TextStrokeTransparency == nil then
			obj.TextStrokeColor3 = INK_STROKE
			obj.TextStrokeTransparency = 0.12
		end
	end
	obj.Parent = parent
	return obj
end

local function addCorner(obj, radius, kind)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius or 6)
	c.Parent = obj
	if kind then table.insert(styledCorners, { corner = c, kind = kind }) end
	return c
end

local function addStroke(obj, color, thickness, role)
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = thickness or 1.2
	s.Parent = obj
	if role then table.insert(styledStrokes, { stroke = s, role = role }) end
	return s
end

local function registerTheme(obj, role)
	if role == "panel" then table.insert(styledPanels, obj)
	elseif role == "surface" then table.insert(styledSurfaces, obj)
	elseif role == "accent" then table.insert(styledAccents, obj) end
end

-- ================= WORLD / NPC / QUEST DISCOVERY =================
local function getRoot(char)
	if not char then return nil end
	local r = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
	return (r and r:IsA("BasePart")) and r or nil
end

local function isEventName(name)
	local l = string.lower(tostring(name or ""))
	return string.find(l, "sasuke", 1, true) or string.find(l, "naruto", 1, true)
		or string.find(l, "uchiha", 1, true) or string.find(l, "uzumaki", 1, true)
		or string.find(l, "valley", 1, true) or string.find(l, "susanoo", 1, true)
		or string.find(l, "kurama", 1, true) or string.find(l, "chakra", 1, true)
		or string.find(l, "rimuru", 1, true) or string.find(l, "event", 1, true)
end

local function isBossName(name)
	local l = string.lower(tostring(name or ""))
	return string.find(l, "boss", 1, true) or string.find(l, "warden", 1, true)
		or string.find(l, "lord", 1, true) or string.find(l, "kraken", 1, true)
		or string.find(l, "raid", 1, true) or string.find(l, "tower", 1, true)
end

local function findNearestTarget()
	local myChar = LocalPlayer.Character
	local myRoot = getRoot(myChar)
	if not myRoot then return nil end
	local mode = FARM_MODES[Config.FarmModeIndex] or "QUEST+MOB"
	local bestModel, bestRoot, bestScore = nil, nil, math.huge
	for _, obj in ipairs(Workspace:GetDescendants()) do
		if obj:IsA("Model") and obj ~= myChar then
			local hum = obj:FindFirstChildOfClass("Humanoid")
			local root = getRoot(obj)
			if hum and root and hum.Health > 0 and not Players:GetPlayerFromCharacter(obj) then
				local dist = (root.Position - myRoot.Position).Magnitude
				local score = dist
				local isEv = isEventName(obj.Name)
				local isBs = isBossName(obj.Name)
				if mode == "NARUTO_SASUKE" and not isEv then score += 5000
				elseif mode == "BOSS" and not isBs then score += 3000
				elseif mode == "RAID_TOWER" and not isBs and not isEv then score += 2500
				elseif Config.EventPriority and isEv then score -= 350 end
				if score < bestScore then bestScore = score; bestModel = obj; bestRoot = root end
			end
		end
	end
	return bestModel, bestRoot
end

local function triggerPromptsAndQuests()
	local myRoot = getRoot(LocalPlayer.Character)
	if not myRoot then return end
	for _, desc in ipairs(Workspace:GetDescendants()) do
		if desc:IsA("ProximityPrompt") and desc.Enabled then
			local p = desc.Parent and (desc.Parent:IsA("BasePart") and desc.Parent or desc.Parent:FindFirstChildWhichIsA("BasePart", true))
			if p and (p.Position - myRoot.Position).Magnitude <= 24 then
				pcall(function()
					if fireproximityprompt then fireproximityprompt(desc)
					else desc:InputHoldBegin(); task.delay(0.05, function() pcall(function() desc:InputHoldEnd() end) end) end
				end)
			end
		end
	end
end

local function collectNearbyDrops()
	local myRoot = getRoot(LocalPlayer.Character)
	if not myRoot then return end
	for _, obj in ipairs(Workspace:GetDescendants()) do
		if obj:IsA("BasePart") then
			local n = string.lower(obj.Name)
			if string.find(n, "chest", 1, true) or string.find(n, "drop", 1, true)
				or string.find(n, "scroll", 1, true) or string.find(n, "shard", 1, true)
				or string.find(n, "hogyoku", 1, true) or string.find(n, "flower", 1, true)
				or string.find(n, "halo", 1, true) or string.find(n, "demonite", 1, true) then
				if (obj.Position - myRoot.Position).Magnitude <= 95 then
					pcall(function()
						if firetouchinterest then firetouchinterest(myRoot, obj, 0); firetouchinterest(myRoot, obj, 1) end
					end)
				end
			end
		end
	end
end

local function autoEquipWeapon()
	local char = LocalPlayer.Character
	local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
	if not char or not backpack or char:FindFirstChildOfClass("Tool") then return end
	local tool = backpack:FindFirstChildOfClass("Tool")
	if tool then pcall(function() tool.Parent = char end) end
end

local function fireCombatRotation(now)
	if Config.AutoAttack and (now - lastAttackTime >= 0.14) then
		lastAttackTime = now
		pcall(function()
			VirtualInputManager:SendMouseButtonEvent(Camera.ViewportSize.X * 0.5, Camera.ViewportSize.Y * 0.5, 0, true, game, 0)
			task.delay(0.02, function() pcall(function() VirtualInputManager:SendMouseButtonEvent(Camera.ViewportSize.X * 0.5, Camera.ViewportSize.Y * 0.5, 0, false, game, 0) end) end)
		end)
	end
	if Config.AutoSkills and (now - lastSkillTime >= 1.1) then
		lastSkillTime = now
		for _, kc in ipairs({ Enum.KeyCode.Z, Enum.KeyCode.X, Enum.KeyCode.C, Enum.KeyCode.V, Enum.KeyCode.F }) do
			pcall(function() VirtualInputManager:SendKeyEvent(true, kc, false, game) end)
			task.delay(0.03, function() pcall(function() VirtualInputManager:SendKeyEvent(false, kc, false, game) end) end)
		end
	end
end

local function moveToward(targetPos, dt)
	local root = getRoot(LocalPlayer.Character)
	if not root then return end
	local stance = FARM_STANCES[Config.StanceIndex] or "ABOVE"
	local d = Config.FarmDistance
	local desired = targetPos
	if stance == "ABOVE" then desired = targetPos + Vector3.new(0, d, 0)
	elseif stance == "BEHIND" then desired = targetPos - Vector3.new(0, 0, d)
	elseif stance == "ORBIT" then
		orbitAngle += dt * 3.2
		desired = targetPos + Vector3.new(math.cos(orbitAngle) * d, 2.5, math.sin(orbitAngle) * d)
	else desired = targetPos + Vector3.new(0, 0, 2) end
	local delta = desired - root.Position
	if delta.Magnitude > 0.5 then
		local step = math.min(delta.Magnitude, Config.FarmSpeed * dt)
		root.AssemblyLinearVelocity = Vector3.zero
		root.CFrame = CFrame.lookAt(root.Position + delta.Unit * step, targetPos)
	end
end

local function clearESP()
	for _, bb in pairs(espBillboards) do pcall(function() bb:Destroy() end) end
	table.clear(espBillboards)
end

local function updateESP()
	if Config.YTMode or not (Config.ESP_NPC or Config.ESP_Boss or Config.ESP_Event) then clearESP(); return end
	local myChar = LocalPlayer.Character
	local myRoot = getRoot(myChar)
	if not myRoot then return end
	local active = {}
	for _, obj in ipairs(Workspace:GetDescendants()) do
		if obj:IsA("Model") and obj ~= myChar and not Players:GetPlayerFromCharacter(obj) then
			local hum = obj:FindFirstChildOfClass("Humanoid")
			local root = getRoot(obj)
			if hum and root and hum.Health > 0 then
				local isEv = isEventName(obj.Name)
				local isBs = isBossName(obj.Name)
				if (isEv and Config.ESP_Event) or (isBs and Config.ESP_Boss) or (not isEv and not isBs and Config.ESP_NPC) then
					active[obj] = true
					local bb = espBillboards[obj]
					if not bb then
						bb = Instance.new("BillboardGui")
						bb.Size = UDim2.fromOffset(162, 22); bb.StudsOffset = Vector3.new(0, 3.2, 0); bb.AlwaysOnTop = true; bb.Parent = root
						local lbl = Instance.new("TextLabel")
						lbl.Size = UDim2.fromScale(1, 1); lbl.BackgroundTransparency = 0.15; lbl.BackgroundColor3 = PALETTES[Config.PaletteIndex].surface
						lbl.Font = Enum.Font.GothamBold; lbl.TextSize = 9; lbl.TextStrokeColor3 = INK_STROKE; lbl.TextStrokeTransparency = 0.1; lbl.Parent = bb
						Instance.new("UICorner", lbl).CornerRadius = UDim.new(0, 5)
						espBillboards[obj] = bb
					end
					local lbl = bb:FindFirstChildOfClass("TextLabel")
					if lbl then
						local dist = math.floor((root.Position - myRoot.Position).Magnitude)
						local tag = isEv and "[N×S] " or (isBs and "[BOSS] " or "[NPC] ")
						lbl.Text = string.format("%s%s %dHP %dst", tag, obj.Name, math.floor(hum.Health), dist)
						lbl.TextColor3 = isEv and AMBER or (isBs and PALETTES[Config.PaletteIndex].accent or WHITE)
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

-- ================= GOJO-THEMED GUI BUILD =================
local gui = make("ScreenGui", { Name = "CyberVEX_SailorPiece", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 50 }, guiParent)

local floating = make("TextButton", {
	Size = UDim2.fromOffset(60, 42), Position = UDim2.fromOffset(12, 200),
	BackgroundColor3 = PALETTES[1].panel, Text = "VEX", TextColor3 = PALETTES[1].accent,
	Font = Enum.Font.GothamBlack, TextSize = 13, AutoButtonColor = false, Visible = true, ZIndex = 10,
}, gui)
addCorner(floating, 8, "btn"); addStroke(floating, PALETTES[1].accent, 1.8, "accent")
registerTheme(floating, "panel"); registerTheme(floating, "accent")

local main = make("Frame", {
	Size = UDim2.fromOffset(PANEL_SIZES.COMPACT.w, PANEL_SIZES.COMPACT.h), Position = UDim2.fromOffset(145, 58),
	BackgroundColor3 = PALETTES[1].surface, BorderSizePixel = 0, ClipsDescendants = true, Visible = false, ZIndex = 9,
}, gui)
addCorner(main, 12, "panel"); addStroke(main, PALETTES[1].accent, 1.8, "accent")
registerTheme(main, "surface")

-- Gojo portrait slot (if rbxassetid is set) + Limitless Six-Eyes emblem card
local gojoBanner = make("Frame", {
	Size = UDim2.new(1, -12, 0, 56), Position = UDim2.fromOffset(6, 70),
	BackgroundColor3 = PALETTES[1].panel, BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 10,
}, main)
addCorner(gojoBanner, 8, "btn"); addStroke(gojoBanner, PALETTES[1].secondary, 1.2, nil)
registerTheme(gojoBanner, "panel")

if GOJO_IMAGE_ASSET_ID ~= "" then
	make("ImageLabel", {
		Size = UDim2.fromScale(1, 1), BackgroundTransparency = 0.25,
		Image = GOJO_IMAGE_ASSET_ID, ScaleType = Enum.ScaleType.Crop, ZIndex = 10,
	}, gojoBanner)
else
	local eyeLeft = make("Frame", { Size = UDim2.fromOffset(22, 10), Position = UDim2.new(0.5, -30, 0.5, -12), BackgroundColor3 = PALETTES[1].accent, BorderSizePixel = 0, ZIndex = 11 }, gojoBanner)
	addCorner(eyeLeft, 99, nil); registerTheme(eyeLeft, "accent")
	local eyeRight = make("Frame", { Size = UDim2.fromOffset(22, 10), Position = UDim2.new(0.5, 8, 0.5, -12), BackgroundColor3 = PALETTES[1].accent, BorderSizePixel = 0, ZIndex = 11 }, gojoBanner)
	addCorner(eyeRight, 99, nil); registerTheme(eyeRight, "accent")
	make("TextLabel", {
		Size = UDim2.new(1, 0, 0, 18), Position = UDim2.new(0, 0, 1, -22), BackgroundTransparency = 1,
		Text = "GOJO // SIX EYES · LIMITLESS", TextColor3 = WHITE, Font = Enum.Font.GothamBlack, TextSize = 10, ZIndex = 11,
	}, gojoBanner)
end

local header = make("Frame", { Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = PALETTES[1].panel, BorderSizePixel = 0, ZIndex = 11 }, main)
registerTheme(header, "panel")

local titleLbl = make("TextLabel", {
	Size = UDim2.new(0.62, 0, 1, 0), Position = UDim2.fromOffset(10, 0), BackgroundTransparency = 1,
	Text = "VEX // GOJO N×S", TextColor3 = PALETTES[1].accent, Font = Enum.Font.GothamBlack, TextSize = 11,
	TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 11,
}, header)
registerTheme(titleLbl, "accent")

local fpsLabel = make("TextLabel", {
	Size = UDim2.new(0.16, 0, 1, 0), Position = UDim2.new(0.62, 0, 0, 0), BackgroundTransparency = 1,
	Text = "FPS:--", TextColor3 = GREEN, Font = Enum.Font.GothamBold, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 11,
}, header)

local minBtn = make("TextButton", { Size = UDim2.fromOffset(24, 24), Position = UDim2.new(1, -56, 0, 5), BackgroundColor3 = PALETTES[1].surface, Text = "-", TextColor3 = WHITE, Font = Enum.Font.GothamBold, TextSize = 14, ZIndex = 11 }, header)
addCorner(minBtn, 5, "btn"); addStroke(minBtn, PALETTES[1].accent, 1.1, "accent")

local closeBtn = make("TextButton", { Size = UDim2.fromOffset(24, 24), Position = UDim2.new(1, -29, 0, 5), BackgroundColor3 = PALETTES[1].surface, Text = "x", TextColor3 = PALETTES[1].accent, Font = Enum.Font.GothamBold, TextSize = 12, ZIndex = 11 }, header)
addCorner(closeBtn, 5, "btn"); addStroke(closeBtn, PALETTES[1].accent, 1.1, "accent")
registerTheme(closeBtn, "accent")

local tabBar = make("Frame", { Size = UDim2.new(1, -12, 0, 26), Position = UDim2.fromOffset(6, 39), BackgroundTransparency = 1, ZIndex = 11 }, main)

local function selectTab(name)
	Config.ActiveTab = name
	local pal = PALETTES[Config.PaletteIndex]
	for k, pg in pairs(tabPages) do pg.Visible = (k == name) end
	for k, b in pairs(tabButtons) do
		local sel = (k == name)
		b.BackgroundColor3 = sel and pal.active or pal.panel
		b.TextColor3 = sel and pal.accent or SOFT_TEXT
	end
end

for i, name in ipairs(TABS) do
	local ws = 1 / #TABS
	local tb = make("TextButton", {
		Size = UDim2.new(ws, -3, 1, 0), Position = UDim2.new((i - 1) * ws, 1.5, 0, 0),
		BackgroundColor3 = (name == Config.ActiveTab) and PALETTES[1].active or PALETTES[1].panel, Text = name,
		TextColor3 = (name == Config.ActiveTab) and PALETTES[1].accent or SOFT_TEXT, Font = Enum.Font.GothamBold, TextSize = 9, AutoButtonColor = false, ZIndex = 11,
	}, tabBar)
	addCorner(tb, 5, "btn"); addStroke(tb, PALETTES[1].accent, 1.1, "accent")
	tabButtons[name] = tb

	local pg = make("ScrollingFrame", {
		Name = "Page_" .. name, Size = UDim2.new(1, -12, 1, -138), Position = UDim2.fromOffset(6, 132),
		BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = PALETTES[1].accent,
		CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = (name == Config.ActiveTab), ZIndex = 11,
	}, main)
	make("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, pg)
	tabPages[name] = pg
	track(tb.Activated:Connect(function() selectTab(name) end))
end

local function addToggle(parent, label, initial, order, onChange)
	local val = initial
	local btn = make("TextButton", {
		Size = UDim2.new(1, -4, 0, 29), BackgroundColor3 = val and PALETTES[1].active or PALETTES[1].panel,
		Text = string.format("  %s : %s", label, val and "ON" or "OFF"),
		TextColor3 = val and PALETTES[1].accent or SOFT_TEXT, Font = Enum.Font.GothamBold, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = order, ZIndex = 11,
	}, parent)
	addCorner(btn, 6, "btn"); addStroke(btn, PALETTES[1].accent, 1.1, "accent")
	local function sync(nv)
		val = nv; local pal = PALETTES[Config.PaletteIndex]
		btn.Text = string.format("  %s : %s", label, val and "ON" or "OFF")
		btn.TextColor3 = val and pal.accent or SOFT_TEXT
		btn.BackgroundColor3 = val and pal.active or pal.panel
	end
	track(btn.Activated:Connect(function() val = not val; sync(val); onChange(val) end))
	toggleSyncers[label] = sync
	return sync
end

local function addAction(parent, label, order, onClick)
	local btn = make("TextButton", {
		Size = UDim2.new(1, -4, 0, 29), BackgroundColor3 = PALETTES[1].panel,
		Text = "  " .. label, TextColor3 = WHITE, Font = Enum.Font.GothamBold, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = order, ZIndex = 11,
	}, parent)
	addCorner(btn, 6, "btn"); addStroke(btn, PALETTES[1].accent, 1.1, "accent")
	registerTheme(btn, "panel")
	if onClick then track(btn.Activated:Connect(onClick)) end
	return btn
end

-- ================= TAB 1: FARM =================
local farmPage = tabPages.FARM
addToggle(farmPage, "AUTO FARM", Config.AutoFarm, 1, function(v) Config.AutoFarm = v end)
addToggle(farmPage, "AUTO QUEST LOOP", Config.AutoQuest, 2, function(v) Config.AutoQuest = v end)
addToggle(farmPage, "NARUTO x SASUKE PRIORITY", Config.EventPriority, 3, function(v) Config.EventPriority = v end)
local farmModeBtn = addAction(farmPage, "MODE : " .. FARM_MODES[Config.FarmModeIndex], 4, nil)
track(farmModeBtn.Activated:Connect(function() Config.FarmModeIndex = (Config.FarmModeIndex % #FARM_MODES) + 1; farmModeBtn.Text = "  MODE : " .. FARM_MODES[Config.FarmModeIndex] end))
local stanceBtn = addAction(farmPage, "STANCE : " .. FARM_STANCES[Config.StanceIndex], 5, nil)
track(stanceBtn.Activated:Connect(function() Config.StanceIndex = (Config.StanceIndex % #FARM_STANCES) + 1; stanceBtn.Text = "  STANCE : " .. FARM_STANCES[Config.StanceIndex] end))
addToggle(farmPage, "AUTO ATTACK", Config.AutoAttack, 6, function(v) Config.AutoAttack = v end)
addToggle(farmPage, "AUTO SKILLS (ZXCVF)", Config.AutoSkills, 7, function(v) Config.AutoSkills = v end)
addToggle(farmPage, "AUTO COLLECT DROPS", Config.AutoCollect, 8, function(v) Config.AutoCollect = v end)

-- ================= TAB 2: QUESTS =================
local questPage = tabPages.QUESTS
local panelCycleBtn = addAction(questPage, "PANEL : " .. PROGRESSION_PANELS[Config.PanelIndex].id, 1, nil)

local panelBody = make("TextLabel", {
	Size = UDim2.new(1, -4, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
	BackgroundColor3 = PALETTES[1].surface, BackgroundTransparency = 0.0,
	TextColor3 = WHITE, Font = Enum.Font.Gotham, TextSize = 9.5, TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, LayoutOrder = 2, ZIndex = 11,
}, questPage)
addCorner(panelBody, 7, "btn"); addStroke(panelBody, PALETTES[1].accent, 1.1, "accent")
make("UIPadding", { PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6), PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }, panelBody)
registerTheme(panelBody, "surface")

local panelChecklist = make("TextLabel", {
	Size = UDim2.new(1, -4, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
	BackgroundColor3 = PALETTES[1].panel, BackgroundTransparency = 0.0,
	TextColor3 = AMBER, Font = Enum.Font.GothamBold, TextSize = 9, TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, LayoutOrder = 3, ZIndex = 11,
}, questPage)
addCorner(panelChecklist, 7, "btn"); addStroke(panelChecklist, PALETTES[1].secondary, 1.0, nil)
make("UIPadding", { PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6), PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }, panelChecklist)
registerTheme(panelChecklist, "panel")

local function refreshProgressionPanel()
	local p = PROGRESSION_PANELS[Config.PanelIndex]
	panelCycleBtn.Text = "  PANEL : " .. p.id .. "  (TAP TO SWITCH)"
	panelBody.Text = p.body
	panelChecklist.Text = p.checklist
end
refreshProgressionPanel()

track(panelCycleBtn.Activated:Connect(function() Config.PanelIndex = (Config.PanelIndex % #PROGRESSION_PANELS) + 1; refreshProgressionPanel() end))
addAction(questPage, "TRIGGER NEARBY QUEST PROMPTS", 4, triggerPromptsAndQuests)
addAction(questPage, "PRINT DEC 2026 CODES TO F9", 5, function() print("[CyberVEX:SailorPiece] Codes -> " .. table.concat(REDEEM_CODES, ", ")) end)

-- ================= TAB 3: COMBAT & MATRIX =================
local combatPage = tabPages.COMBAT
local matrixSummary = make("TextLabel", {
	Size = UDim2.new(1, -4, 0, 32), BackgroundColor3 = PALETTES[1].panel,
	Text = string.format("  MATRIX: %d CORE + %d LOOK/STANCE COMBOS", BASE_FEATURE_COUNT, COMBO_FEATURE_COUNT),
	TextColor3 = GREEN, Font = Enum.Font.GothamBold, TextSize = 9.5, TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 1, ZIndex = 11,
}, combatPage)
addCorner(matrixSummary, 6, "btn"); addStroke(matrixSummary, PALETTES[1].accent, 1.1, "accent")
registerTheme(matrixSummary, "panel")

local orderIdx = 2
for category, list in pairs(FeatureMatrix) do
	for _, feat in ipairs(list) do
		local key = category .. ":" .. feat
		addToggle(combatPage, feat, Config.ModuleStates[key] == true, orderIdx, function(v) Config.ModuleStates[key] = v end)
		orderIdx += 1
	end
end

-- ================= TAB 4: VISUALS (+ LOOK) =================
local visualsPage = tabPages.VISUALS
addToggle(visualsPage, "ESP BOSS", Config.ESP_Boss, 1, function(v) Config.ESP_Boss = v; updateESP() end)
addToggle(visualsPage, "ESP N×S EVENT", Config.ESP_Event, 2, function(v) Config.ESP_Event = v; updateESP() end)
addToggle(visualsPage, "ESP NPC", Config.ESP_NPC, 3, function(v) Config.ESP_NPC = v; updateESP() end)

local chBtn = addAction(visualsPage, "CROSSHAIR : " .. CROSSHAIR_STYLES[Config.CrosshairIndex], 4, nil)
track(chBtn.Activated:Connect(function() Config.CrosshairIndex = (Config.CrosshairIndex % #CROSSHAIR_STYLES) + 1; chBtn.Text = "  CROSSHAIR : " .. CROSSHAIR_STYLES[Config.CrosshairIndex] end))
addToggle(visualsPage, "COLOR CYCLE", Config.ColorCycleEnabled, 5, function(v) Config.ColorCycleEnabled = v end)

make("TextLabel", {
	Size = UDim2.new(1, -4, 0, 20), BackgroundTransparency = 1,
	Text = "  LOOK (GOJO / LIMITLESS)", TextColor3 = AMBER, Font = Enum.Font.GothamBlack, TextSize = 10,
	TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 6, ZIndex = 11,
}, visualsPage)

local themeBtn = addAction(visualsPage, "THEME : " .. PALETTES[Config.PaletteIndex].name, 7, nil)
local styleBtn = addAction(visualsPage, "STYLE : " .. HUD_STYLES[Config.StyleIndex].name, 8, nil)

local function applyLookVisuals(animate)
	local pal = PALETTES[Config.PaletteIndex]
	local st = HUD_STYLES[Config.StyleIndex]
	themeBtn.Text = "  THEME : " .. pal.name
	styleBtn.Text = "  STYLE : " .. st.name

	local tInfo = TweenInfo.new(animate and 0.45 or 0.01, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
	main.BackgroundTransparency = st.bgTrans
	header.BackgroundTransparency = st.panelTrans
	floating.BackgroundTransparency = st.panelTrans

	for _, item in ipairs(styledStrokes) do
		if item.stroke and item.stroke.Parent and item.role == "accent" then
			item.stroke.Thickness = st.stroke
			TweenService:Create(item.stroke, tInfo, { Color = pal.accent }):Play()
		end
	end
	for _, obj in ipairs(styledPanels) do
		if obj and obj.Parent then
			if obj ~= header and obj ~= floating then obj.BackgroundTransparency = st.panelTrans end
			TweenService:Create(obj, tInfo, { BackgroundColor3 = pal.panel }):Play()
		end
	end
	for _, obj in ipairs(styledSurfaces) do
		if obj and obj.Parent then TweenService:Create(obj, tInfo, { BackgroundColor3 = pal.surface }):Play() end
	end
	for _, obj in ipairs(styledAccents) do
		if obj and obj.Parent then
			if obj:IsA("Frame") then TweenService:Create(obj, tInfo, { BackgroundColor3 = pal.accent }):Play()
			elseif obj:IsA("TextLabel") or obj:IsA("TextButton") then TweenService:Create(obj, tInfo, { TextColor3 = pal.accent }):Play() end
		end
	end
	for _, item in ipairs(styledCorners) do
		if item.corner and item.corner.Parent then
			item.corner.CornerRadius = UDim.new(0, item.kind == "panel" and st.corner or st.btnCorner)
		end
	end
	selectTab(Config.ActiveTab)
end

track(themeBtn.Activated:Connect(function() Config.PaletteIndex = (Config.PaletteIndex % #PALETTES) + 1; applyLookVisuals(false) end))
track(styleBtn.Activated:Connect(function() Config.StyleIndex = (Config.StyleIndex % #HUD_STYLES) + 1; applyLookVisuals(false) end))

-- ================= TAB 5: SYSTEM =================
local systemPage = tabPages.SYSTEM
addToggle(systemPage, "OPTIMISE LAG", Config.Optimised, 1, function(v) applyOptimisation(v) end)
local sizeBtn = addAction(systemPage, "PANEL SIZE : " .. PANEL_SIZE_ORDER[Config.SizeIndex], 2, nil)
track(sizeBtn.Activated:Connect(function()
	Config.SizeIndex = (Config.SizeIndex % #PANEL_SIZE_ORDER) + 1
	sizeBtn.Text = "  PANEL SIZE : " .. PANEL_SIZE_ORDER[Config.SizeIndex]
	local pr = PANEL_SIZES[PANEL_SIZE_ORDER[Config.SizeIndex]]
	TweenService:Create(main, TweenInfo.new(0.18), { Size = UDim2.fromOffset(pr.w, pr.h) }):Play()
end))

local function setYTMode(enabled)
	Config.YTMode = enabled
	if toggleSyncers["YT MODE"] then toggleSyncers["YT MODE"](enabled) end
	if enabled then clearESP(); main.Visible = false; floating.Visible = false
	else floating.Visible = not main.Visible; updateESP() end
end
addToggle(systemPage, "YT MODE", Config.YTMode, 3, setYTMode)

local function cleanup()
	pcall(function() RunService:UnbindFromRenderStep("CyberVEX_SailorStep") end)
	clearESP()
	for _, c in ipairs(connections) do pcall(function() c:Disconnect() end) end
	table.clear(connections)
	pcall(function() gui:Destroy() end)
end
addAction(systemPage, "UNLOAD HUD", 4, cleanup)

-- ================= DRAGGABLE LOGO + DEBOUNCED OPEN/CLOSE =================
local function openPanel()
	local now = os.clock()
	if now - lastToggleTime < 0.25 then return end
	lastToggleTime = now
	if not Config.YTMode then main.Visible = true; floating.Visible = false; clampToViewport(main, main.Position.X.Offset, main.Position.Y.Offset) end
end

local function minimizePanel()
	local now = os.clock()
	if now - lastToggleTime < 0.25 then return end
	lastToggleTime = now
	main.Visible = false
	if not Config.YTMode then floating.Visible = true; clampToViewport(floating, floating.Position.X.Offset, floating.Position.Y.Offset) end
end

track(minBtn.Activated:Connect(minimizePanel))
track(closeBtn.Activated:Connect(cleanup))

local logoDrag, logoMoved, logoInput = false, false, nil
local logoStart, logoOffset = Vector3.zero, Vector2.zero
track(floating.InputBegan:Connect(function(inp)
	if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
		logoDrag = true; logoMoved = false; logoInput = inp; logoStart = inp.Position
		logoOffset = Vector2.new(floating.Position.X.Offset, floating.Position.Y.Offset)
	end
end))
track(UserInputService.InputChanged:Connect(function(inp)
	if logoDrag and (inp == logoInput or inp.UserInputType == Enum.UserInputType.MouseMovement) then
		local dl = inp.Position - logoStart
		if dl.Magnitude >= 8 then logoMoved = true; clampToViewport(floating, logoOffset.X + dl.X, logoOffset.Y + dl.Y) end
	end
end))
track(UserInputService.InputEnded:Connect(function(inp)
	if logoDrag and inp == logoInput then
		local moved = logoMoved; logoDrag = false; logoInput = nil; logoMoved = false
		if not moved then openPanel() end
	end
end))

local panelDrag, panelInput = false, nil
local panelStart, panelOffset = Vector3.zero, Vector2.zero
track(header.InputBegan:Connect(function(inp)
	if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
		panelDrag = true; panelInput = inp; panelStart = inp.Position
		panelOffset = Vector2.new(main.Position.X.Offset, main.Position.Y.Offset)
	end
end))
track(UserInputService.InputChanged:Connect(function(inp)
	if panelDrag and (inp == panelInput or inp.UserInputType == Enum.UserInputType.MouseMovement) then
		local dl = inp.Position - panelStart
		clampToViewport(main, panelOffset.X + dl.X, panelOffset.Y + dl.Y)
	end
end))
track(UserInputService.InputEnded:Connect(function(inp)
	if panelDrag and inp == panelInput then panelDrag = false; panelInput = nil end
end))

track(UserInputService.TouchStarted:Connect(function(inp)
	activeTouches[inp] = true; swipeStarts[inp] = inp.Position
	local n = 0; for _ in pairs(activeTouches) do n += 1 end
	if n >= 3 then swipeThreePlus = true end
end))
track(UserInputService.TouchEnded:Connect(function(inp)
	local st = swipeStarts[inp]
	local moved = st and ((inp.Position - st).Magnitude >= 45)
	activeTouches[inp] = nil; swipeStarts[inp] = nil
	local rem = 0; for _ in pairs(activeTouches) do rem += 1 end
	if rem == 0 then
		if swipeThreePlus and moved and Config.YTMode then setYTMode(false); openPanel() end
		swipeThreePlus = false
	end
end))

task.spawn(function()
	while gui and gui.Parent do
		task.wait(5)
		if not gui or not gui.Parent then break end
		if Config.ColorCycleEnabled then
			Config.PaletteIndex = (Config.PaletteIndex % #PALETTES) + 1
			applyLookVisuals(true)
		end
	end
end)

applyLookVisuals(false)

local fpsAccum, fpsFrames, lastEsp = 0, 0, 0
RunService:BindToRenderStep("CyberVEX_SailorStep", Enum.RenderPriority.Camera.Value + 1, function(dt)
	Camera = Workspace.CurrentCamera
	if not Camera then return end
	fpsAccum += dt; fpsFrames += 1
	if fpsAccum >= 0.5 then
		fpsLabel.Text = "FPS:" .. tostring(math.floor(fpsFrames / fpsAccum))
		fpsAccum = 0; fpsFrames = 0
	end
	local now = os.clock()
	if Config.AutoFarm then
		autoEquipWeapon()
		local _, targetRoot = findNearestTarget()
		if targetRoot then moveToward(targetRoot.Position, dt); fireCombatRotation(now) end
		if Config.AutoQuest and (now - lastQuestCheck >= 1.5) then lastQuestCheck = now; triggerPromptsAndQuests() end
		if Config.AutoCollect then collectNearbyDrops() end
	end
	if now - lastEsp >= 0.4 then lastEsp = now; pcall(updateESP) end
end)

print("[CyberVEX:SailorPiece] Gojo High-Contrast HUD loaded.")
