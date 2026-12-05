-- Anime Pixel Legends: readable main script.
-- Client-side key/session checks removed at the user's request.
-- Names are inferred, not original source names. Game execution has not been tested.
if not game:IsLoaded() then
	pcall(function()
		game.Loaded:Wait()
	end)
	local startedAt3 = os.clock()
	while not game:IsLoaded() and (os.clock() - startedAt3) < 20 do
		task.wait(0.2)
	end
end

-- ======================================================================
-- Roblox services and game detection
-- ======================================================================
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local VirtualUser = game:GetService("VirtualUser")
local TeleportService = game:GetService("TeleportService")
local localPlayer = Players.LocalPlayer
if not localPlayer then
	local startedAt4 = os.clock()
	while not Players.LocalPlayer and (os.clock() - startedAt4) < 15 do
		task.wait(0.2)
	end
	localPlayer = Players.LocalPlayer
end
if not localPlayer then
	warn("[Song Hub] LocalPlayer not found!")
	return
end
local function isAnimePixelLegends()
	if game.PlaceId == 127888232241302 or game.GameId == 10774764208 then
		return true
	end
	local shared = ReplicatedStorage:FindFirstChild("Shared")
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	return shared ~= nil
		and shared:FindFirstChild("Net") ~= nil
		and remotes ~= nil
		and remotes:FindFirstChild("GearAbility") ~= nil
end

if not isAnimePixelLegends() then
	warn("[Song Hub] This script is exclusively for Anime Pixel Legends (PlaceId: 127888232241302)!")
	return
end
local globalEnv = (type(getgenv) == "function" and getgenv()) or _G
if type(globalEnv._AplCleanup) == "function" then
	pcall(globalEnv._AplCleanup)
elseif type(_G._AplCleanup) == "function" then
	pcall(_G._AplCleanup)
end
local runGeneration = tick()
globalEnv._AnimePixelLegendsRunning = runGeneration
_G._AnimePixelLegendsRunning = runGeneration

-- ======================================================================
-- Default settings
-- ======================================================================
local settings = {
	AutoMaxLegalSpeed = false,
	AutoSpecialSync = false,
	AutoGearAbility = false,
	SmartTarget = false,
	TargetPriority = "Boss -> Healer -> Lowest HP",
	InfiniteWaveResetAt = 0,
	AutoWaveResetSync = false,
	BossWaveKillLoop = false,
	BossWaveLoopMode = "💎 Full Wave Clear (Gem x2 + Crest + Bond + Ore)",
	BossWaveLoopMinWave = 1,
	BossOptMaxClearSec = 2.0,
	ImmortalAntiWipe = false,
	AntiWipeHpPct = 25,
	AutoReviveToken = false,
	DisableHeavyFX = false,
	AutoStory = false,
	StoryChapter = "Ch.1 WISTERIA SHRINE",
	StoryStage = 1,
	StoryDifficulty = "NORMAL",
	StoryMode = "Push Highest Unlocked",
	AutoStoryServerAuto = false,
	AutoDungeonLoop = false,
	DungeonEnterMode = "Play Solo",
	AutoDungeonPerfectCombat = true,
	AutoDungeonPickChoice = true,
	DungeonChoicePriority = "Heal Low HP -> Revive -> Power Surge -> Attack",
	AutoBossRush = false,
	AutoBossRushContinue = true,
	AutoElemRush = false,
	ElemRushBoss = "er_puck (Puck)",
	AutoRaid = false,
	RaidBoss = "raid_gun (Gun Devil)",
	RaidDifficulty = "NORMAL",
	RaidEnterMode = "Play Solo",
	AutoWorldBoss = false,
	AutoSecretAccept = false,
	AutoArena = false,
	AutoGuildBoss = false,
	AutoLoopEnabled = false,
	AutoLoopRepeatCycle = true,
	AutoLoopSkipUnavailable = true,
	AutoLoopAutoLeaveStory = true,
	AutoLoopElemTeam = false,
	LoopDraftMode = "🏯 Dungeon (ดันเจี้ยน)",
	LoopDraftRounds = 3,
	LoopDungeonEnterMode = "Play Solo",
	LoopStoryMode = "Push Highest Unlocked",
	LoopStoryChapter = "Ch.1 WISTERIA SHRINE",
	LoopStoryStage = 1,
	LoopStoryDifficulty = "NORMAL",
	LoopRaidBoss = "raid_gun (Gun Devil)",
	LoopRaidDifficulty = "NORMAL",
	LoopRaidEnterMode = "Play Solo",
	LoopElemRushBoss = "er_puck (Puck)",
	AutoLoopQueue = {},
	AutoSummon = false,
	SummonBanner = "Standard Banner",
	SummonCount = "10x",
	SkipSummonAnim = true,
	MinGemsReserve = 0,
	AutoClaimFreePull = false,
	AutoFeedDupes = false,
	AutoFeedScrolls = false,
	ScrollTargetMode = "Weakest Active Team Member",
	AutoEvolveTeam = false,
	AutoBondRotate = false,
	AutoEquipBestGear = false,
	AutoUpgradeTeamGear = false,
	AutoSalvageGear = false,
	SalvageMaxRarity = "Epic (<= 3)",
	AutoCrestRoll = false,
	CrestTargetSlot = "Team Slot 1",
	CrestMinRarity = "Mythic (>= 4)",
	AutoCrestKeepBetter = true,
	CrestPopupMode = "Higher Rarity or Better Stats (สูงกว่า/สเตตัสดีกว่า -> Equip)",
	AutoHatchPets = false,
	PetEggType = "Pet Egg (petEggs)",
	AutoFusePets = false,
	AutoSellPets = false,
	SellPetsMaxRarity = "Common (<= 1)",
	AutoSellExtras = false,
	AutoClaimAll = false,
	AutoOpenBags = false,
	AutoCookRamen = false,
	AutoEatRamen = false,
	AutoGemRamen = false,
	RamenMealChoice = "Cosmic Parfait (parfait)",
	AutoTavern = false,
	AutoTokenShopGuild = false,
	AutoTokenShopArena = false,
	AntiAfk = true,
	UIToggleKey = "RightControl",
	AutoSaveConfig = true,
	UITheme = "🌌 Aurora Borealis (แสงเหนือออโรร่า)",
	UIAnimationStyle = "Auto (ตามธีมอัตโนมัติ)",
	UIBackgroundAnimation = true,
	UIAnimationSpeed = 8,
}
local config = {}
for index3, setting in pairs(settings) do
	config[index3] = setting
end

-- ======================================================================
-- Runtime state and cancellation
-- ======================================================================
local runtime = {
	alive = true,
	execId = runGeneration,
	conns = {},
	window = nil,
	modeText = "Idle",
	lastActionText = "Ready",
	lastTargetId = nil,
	lastGearTap = {},
	lastDgTurnKey = "",
	lastDgChoiceKey = "",
	lastRamenEatAt = 0,
	lastFreeCheckAt = 0,
	lastClaimAt = 0,
	lastBagsAt = 0,
	lastTavernAt = 0,
	lastWbViewAt = 0,
	wbCached = nil,
	inWorldBoss = false,
	lastSetTeamResetAt = 0,
	bossWaveNum = 0,
	bossWaveTargetId = nil,
	bossWaveLoopCount = 0,
	bossWaveResetPending = false,
	antiWipeCount = 0,
	waveStartedAt = 0,
	waveTrackedNum = 0,
	awaitingWaveSpawn = false,
	waveAntiWipeHit = false,
	optLockedWave = 0,
	bestOptWave = 0,
	bestOptGps = 0,
	optWaveGps = {},
	optDropToWave1Pending = false,
	lastClearedWallAt = 0,
	lastClearSec = 0,
	lastClearWave = 0,
	lastClearGems = 0,
	lastGemsPerSec = 0,
	lastGemsPerHour = 0,
	lastRamenGemAt = 0,
	lastExtraPetsAt = 0,
	lastBondCheckAt = 0,
	bondRotatePending = false,
	bondRotateCount = 0,
	customCodeInput = "",
	windGuis = {},
}
local function isRunning()
	if not runtime.alive then
		return false
	end
	if globalEnv._AnimePixelLegendsRunning ~= runGeneration then
		return false
	end
	return true
end
local function elevateThreadIdentity()
	if type(setthreadidentity) == "function" then
		pcall(setthreadidentity, 8)
	end
end
local function trackConnection(value156)
	if value156 then
		table.insert(runtime.conns, value156)
	end
	return value156
end

-- ======================================================================
-- Profiles: persistence, autoload and UI synchronization
-- ======================================================================
local profileManager = {
	ROOT_FOLDER = "SongHub_AnimePixelLegends",
	PROFILES_FOLDER = "SongHub_AnimePixelLegends/configs",
	AUTOLOAD_PATH = "SongHub_AnimePixelLegends/autoload.txt",
	loadedProfile = "default",
	selectedProfile = "default",
	inputProfile = "default",
	isBatchApplying = false,
	wasAutoLoaded = false,
	autoSavePending = false,
	RegisteredControls = {},
}
do
	local function ensureProfileFolders()
		if typeof(isfolder) == "function" and typeof(makefolder) == "function" then
			pcall(function()
				if not isfolder(profileManager.ROOT_FOLDER) then
					makefolder(profileManager.ROOT_FOLDER)
				end
				if not isfolder(profileManager.PROFILES_FOLDER) then
					makefolder(profileManager.PROFILES_FOLDER)
				end
			end)
		end
	end
	ensureProfileFolders()
	profileManager.sanitizeProfileName = function(profileName)
		local text3 = tostring(profileName or ""):gsub("^%s+", ""):gsub("%s+$", ""):gsub("[^%w_%-%s]", "")
		if text3 == "" or text3:lower() == "none" then
			return "default"
		end
		return text3
	end
	profileManager.getSavedProfilesList = function()
		ensureProfileFolders()
		local entries5, entries6 = {}, {}
		do
			if
				typeof(listfiles) == "function"
				and typeof(isfolder) == "function"
				and isfolder(profileManager.PROFILES_FOLDER)
			then
				local success3, result3 = pcall(listfiles, profileManager.PROFILES_FOLDER)
				if success3 and type(result3) == "table" then
					for index4, result3Entry in ipairs(result3) do
						local text4 = string.match(result3Entry, "([^\\/]+)%.json$")
						if text4 and text4 ~= "" and not entries6[text4] then
							entries6[text4] = true
							table.insert(entries5, text4)
						end
					end
				end
			end
			if not entries6.default then
				table.insert(entries5, 1, "default")
			end
			table.sort(entries5, function(record, record2)
				if record == "default" then
					return true
				end
				if record2 == "default" then
					return false
				end
				return record:lower() < record2:lower()
			end)
		end
		return entries5
	end
	profileManager.getAutoLoadProfile = function()
		if typeof(isfile) == "function" and typeof(readfile) == "function" then
			if isfile(profileManager.AUTOLOAD_PATH) then
				local success4, result4 = pcall(readfile, profileManager.AUTOLOAD_PATH)
				if success4 and type(result4) == "string" then
					local text5 = result4:gsub("^%s+", ""):gsub("%s+$", "")
					if text5 ~= "" then
						return text5
					end
				end
			elseif typeof(writefile) == "function" then
				pcall(writefile, profileManager.AUTOLOAD_PATH, "default")
			end
		end
		return "default"
	end
	profileManager.setAutoLoadProfile = function(profileName2)
		ensureProfileFolders()
		if typeof(writefile) == "function" then
			local text6 = "none"
			if profileName2 and profileName2 ~= "" and profileName2 ~= "none" then
				text6 = profileManager.sanitizeProfileName(profileName2)
			end
			pcall(writefile, profileManager.AUTOLOAD_PATH, text6)
		end
	end
	local function copyLoopQueue(queue)
		local entries7 = {}
		if type(queue) ~= "table" then
			return entries7
		end
		for index5, queueEntry in ipairs(queue) do
			if type(queueEntry) == "table" and type(queueEntry.mode) == "string" then
				local entries8 = {}
				if type(queueEntry.params) == "table" then
					for index6, param in pairs(queueEntry.params) do
						local valueType = type(param)
						if
							(type(index6) == "string" or type(index6) == "number")
							and (valueType == "boolean" or valueType == "number" or valueType == "string")
						then
							entries8[index6] = param
						end
					end
				end
				table.insert(entries7, {
					mode = queueEntry.mode,
					label = tostring(queueEntry.label or queueEntry.mode),
					rounds = math.max(1, math.floor(tonumber(queueEntry.rounds) or 1)),
					detail = tostring(queueEntry.detail or ""),
					params = entries8,
				})
			end
		end
		return entries7
	end
	profileManager.saveProfileToDisk = function(profileName3)
		ensureProfileFolders()
		local sanitizeProfileNameResult =
			profileManager.sanitizeProfileName(profileName3 or profileManager.selectedProfile)
		local entries9 = {}
		for index7, configEntry in pairs(config) do
			local valueType2 = type(configEntry)
			if valueType2 == "boolean" or valueType2 == "number" or valueType2 == "string" then
				entries9[index7] = configEntry
			elseif index7 == "AutoLoopQueue" and valueType2 == "table" then
				entries9[index7] = copyLoopQueue(configEntry)
			end
		end
		local success5, result5 = pcall(function()
			return HttpService:JSONEncode(entries9)
		end)
		if success5 and result5 and typeof(writefile) == "function" then
			local value7 = profileManager.PROFILES_FOLDER .. "/" .. sanitizeProfileNameResult .. ".json"
			if pcall(writefile, value7, result5) then
				profileManager.loadedProfile = sanitizeProfileNameResult
				profileManager.selectedProfile = sanitizeProfileNameResult
				return true, sanitizeProfileNameResult
			end
		end
		return false, sanitizeProfileNameResult
	end
	profileManager.loadProfileFromDisk = function(profileName4)
		ensureProfileFolders()
		local sanitizeProfileNameResult2 = profileManager.sanitizeProfileName(profileName4)
		local value8 = profileManager.PROFILES_FOLDER .. "/" .. sanitizeProfileNameResult2 .. ".json"
		if typeof(isfile) == "function" and isfile(value8) and typeof(readfile) == "function" then
			local success6, result6 = pcall(readfile, value8)
			if success6 and result6 and #result6 > 2 then
				local success7, result7 = pcall(function()
					return HttpService:JSONDecode(result6)
				end)
				if success7 and type(result7) == "table" then
					for index8, result7Entry in pairs(result7) do
						if index8 == "AutoLoopQueue" and type(result7Entry) == "table" then
							config[index8] = copyLoopQueue(result7Entry)
						elseif settings[index8] ~= nil and type(result7Entry) == type(settings[index8]) then
							config[index8] = result7Entry
						end
					end
					profileManager.loadedProfile = sanitizeProfileNameResult2
					profileManager.selectedProfile = sanitizeProfileNameResult2
					profileManager.inputProfile = sanitizeProfileNameResult2
					return true
				end
			end
		end
		return false
	end
	profileManager.scheduleAutoSave = function()
		do
			if profileManager.isBatchApplying or not config.AutoSaveConfig then
				return
			end
			if profileManager.autoSavePending then
				return
			end
			profileManager.autoSavePending = true
			task.delay(0.45, function()
				profileManager.autoSavePending = false
				if isRunning() and config.AutoSaveConfig and not profileManager.isBatchApplying then
					profileManager.saveProfileToDisk(profileManager.selectedProfile)
				end
			end)
		end
	end
	profileManager.setKeyAndUI = function(settingName, settingValue)
		config[settingName] = settingValue
		local value9 = profileManager.RegisteredControls[settingName]
		if value9 and value9.elem then
			pcall(function()
				if (value9.kind == "Toggle" or value9.kind == "Slider") and value9.elem.Set then
					value9.elem:Set(settingValue)
				elseif value9.kind == "Input" and value9.elem.Set then
					value9.elem:Set(tostring(settingValue))
				elseif value9.kind == "Dropdown" and value9.elem.Select then
					value9.elem:Select(settingValue)
				end
			end)
			if type(value9.callback) == "function" then
				pcall(value9.callback, settingName == "BossWaveLoopMinWave" and tostring(settingValue) or settingValue)
			end
		end
	end
	profileManager.resolveKeyCode = function(keyCode)
		if typeof(keyCode) == "EnumItem" then
			return keyCode, keyCode.Name
		elseif type(keyCode) == "string" and keyCode ~= "" then
			local success8, result8 = pcall(function()
				return Enum.KeyCode[keyCode]
			end)
			if success8 and result8 then
				return result8, keyCode
			end
		end
		return Enum.KeyCode.RightControl, "RightControl"
	end
	local autoLoadProfile = profileManager.getAutoLoadProfile()
	if autoLoadProfile and autoLoadProfile ~= "none" then
		if profileManager.loadProfileFromDisk(autoLoadProfile) then
			profileManager.wasAutoLoaded = true
		else
			profileManager.selectedProfile = profileManager.sanitizeProfileName(autoLoadProfile)
			profileManager.inputProfile = profileManager.selectedProfile
		end
	end
end

-- ======================================================================
-- Game modules and remote-call helpers
-- ======================================================================
local sharedFolder = ReplicatedStorage:WaitForChild("Shared", 15)
local clientFolder = ReplicatedStorage:WaitForChild("Client", 15)
local remotesFolder = ReplicatedStorage:WaitForChild("Remotes", 15)
local function requireChildModule(parentFolder, moduleName)
	if not parentFolder then
		return nil
	end
	local findFirstChildResult = parentFolder:FindFirstChild(moduleName)
	if not findFirstChildResult then
		return nil
	end
	local success9, result9 = pcall(require, findFirstChildResult)
	if success9 then
		return result9
	end
	return nil
end
local modules = {
	Net = requireChildModule(sharedFolder, "Net"),
	Defs = requireChildModule(sharedFolder, "Defs"),
	Balance = requireChildModule(sharedFolder, "Balance"),
	Meta = requireChildModule(sharedFolder, "Meta"),
	Story = requireChildModule(sharedFolder, "Story"),
	Dungeon = requireChildModule(sharedFolder, "Dungeon"),
	Raid = requireChildModule(sharedFolder, "Raid"),
	BossRush = requireChildModule(sharedFolder, "BossRush"),
	ElemRush = requireChildModule(sharedFolder, "ElemRush"),
	WorldBoss = requireChildModule(sharedFolder, "WorldBoss"),
	Arena = requireChildModule(sharedFolder, "Arena"),
	Crests = requireChildModule(sharedFolder, "Crests"),
	Pets = requireChildModule(sharedFolder, "Pets"),
	Equip = requireChildModule(sharedFolder, "Equip"),
	Ramen = requireChildModule(sharedFolder, "Ramen"),
	Tavern = requireChildModule(sharedFolder, "Tavern"),
	Bond = requireChildModule(sharedFolder, "Bond"),
	TokenShop = requireChildModule(sharedFolder, "TokenShop"),
	World = requireChildModule(sharedFolder, "World"),
	WorldGrid = requireChildModule(sharedFolder, "WorldGrid"),
	Speed = requireChildModule(sharedFolder, "Speed"),
	Elements = requireChildModule(sharedFolder, "Elements"),
	UI = requireChildModule(clientFolder, "UI"),
	Field = requireChildModule(clientFolder, "Field"),
	Clock = requireChildModule(clientFolder, "Clock"),
	BannerUI = requireChildModule(clientFolder, "BannerUI"),
	StoryUI = requireChildModule(clientFolder, "StoryUI"),
	DungeonUI = requireChildModule(clientFolder, "DungeonUI"),
	RaidUI = requireChildModule(clientFolder, "RaidUI"),
	BossRushUI = requireChildModule(clientFolder, "BossRushUI"),
	ElemRushUI = requireChildModule(clientFolder, "ElemRushUI"),
	ArenaUI = requireChildModule(clientFolder, "ArenaUI"),
	WorldBossUI = requireChildModule(clientFolder, "WorldBossUI"),
	BlacksmithUI = requireChildModule(clientFolder, "BlacksmithUI"),
	CrestsUI = requireChildModule(clientFolder, "CrestsUI"),
	PetsUI = requireChildModule(clientFolder, "PetsUI"),
	RamenUI = requireChildModule(clientFolder, "RamenUI"),
	TavernUI = requireChildModule(clientFolder, "TavernUI"),
	BondUI = requireChildModule(clientFolder, "BondUI"),
	TokenShopUI = requireChildModule(clientFolder, "TokenShopUI"),
	AuctionUI = requireChildModule(clientFolder, "AuctionUI"),
	Menus = requireChildModule(clientFolder, "Menus"),
	InventoryUI = requireChildModule(clientFolder, "InventoryUI"),
	MoreUI = requireChildModule(clientFolder, "MoreUI"),
	GuildUI = requireChildModule(clientFolder, "GuildUI"),
	SpeedUI = requireChildModule(clientFolder, "SpeedUI"),
	WorldUI = requireChildModule(clientFolder, "WorldUI"),
	FX = requireChildModule(clientFolder, "FX"),
}
local function findRemoteEvent(remoteName)
	return remotesFolder and remotesFolder:FindFirstChild(remoteName)
end
local function findRemoteFunction(remoteName2)
	return remotesFolder and remotesFolder:FindFirstChild(remoteName2)
end
local function fireRemote(remoteName3, ...)
	local findRemoteEventResult = findRemoteEvent(remoteName3)
	if not findRemoteEventResult then
		return false
	end
	local arguments = table.pack(...)
	local success10 = pcall(function()
		findRemoteEventResult:FireServer(table.unpack(arguments, 1, arguments.n))
	end)
	return success10
end
local function invokeRemote(remoteName4, ...)
	local findRemoteFunctionResult = findRemoteFunction(remoteName4)
	if not findRemoteFunctionResult then
		return false, nil
	end
	local arguments2 = table.pack(...)
	local success11, result10 = pcall(function()
		return findRemoteFunctionResult:InvokeServer(table.unpack(arguments2, 1, arguments2.n))
	end)
	return success11, result10
end
local function getPlayerData()
	if modules.UI and type(modules.UI.Data) == "function" then
		local success12, result11 = pcall(modules.UI.Data)
		if success12 and type(result11) == "table" then
			return result11
		end
	end
	return {}
end
local function setActionStatus(message)
	runtime.lastActionText = tostring(message)
end

-- ======================================================================
-- Dropdown options and game metadata
-- ======================================================================
local options = {
	storyChapters = {},
	storyChapterByLabel = {},
	storyDiffs = { "NORMAL", "HARD", "NIGHTMARE", "ABYSS" },
	storyDiffByName = { NORMAL = 1, HARD = 2, NIGHTMARE = 3, ABYSS = 4 },
	banners = { "Standard Banner" },
	bannerIdByLabel = {},
	raidBosses = {},
	raidBossByLabel = {},
	raidDiffs = { "NORMAL", "NIGHTMARE", "ABYSS" },
	raidDiffIdByName = { NORMAL = 1, NIGHTMARE = 2, ABYSS = 3 },
	elemBosses = {},
	elemBossByLabel = {},
	ramenMeals = {},
	ramenIdByLabel = {},
	worldZones = {},
	worldZoneByLabel = {},
	knownCodes = { "RELEASE", "LAUNCH", "UPDATE1", "UPDATE2", "UPDATE3", "PIXEL", "LEGENDS", "SORRY" },
}
do
	if modules.Story and type(modules.Story.Chapters) == "table" then
		for index9, chapter in ipairs(modules.Story.Chapters) do
			local value10 = (type(chapter) == "table" and chapter.name) or tostring(chapter)
			local text7 = string.format("Ch.%d %s", index9, tostring(value10))
			table.insert(options.storyChapters, text7)
			options.storyChapterByLabel[text7] = index9
		end
	end
	if #options.storyChapters == 0 then
		table.insert(options.storyChapters, "Ch.1 WISTERIA SHRINE")
		options.storyChapterByLabel["Ch.1 WISTERIA SHRINE"] = 1
	end
	if modules.Defs and type(modules.Defs.Banners) == "table" then
		for index10, banner in ipairs(modules.Defs.Banners) do
			if type(banner) == "table" and banner.id then
				local text8 = string.format("%s (%s)", tostring(banner.name or banner.id), tostring(banner.id))
				table.insert(options.banners, text8)
				options.bannerIdByLabel[text8] = banner.id
			end
		end
	end
	if modules.Raid and type(modules.Raid.Bosses) == "table" then
		for index11, bosse in pairs(modules.Raid.Bosses) do
			if type(bosse) == "table" and bosse.raid and not bosse.part then
				local text9 = string.format("%s (%s)", tostring(index11), tostring(bosse.name or index11))
				table.insert(options.raidBosses, text9)
				options.raidBossByLabel[text9] = index11
			end
		end
		table.sort(options.raidBosses)
	end
	if #options.raidBosses == 0 then
		table.insert(options.raidBosses, "raid_gun (Gun Devil)")
		options.raidBossByLabel["raid_gun (Gun Devil)"] = "raid_gun"
	end
	if modules.ElemRush and type(modules.ElemRush.List) == "table" then
		for index12, listEntry in ipairs(modules.ElemRush.List) do
			local defs = modules.Defs and modules.Defs.Bosses and modules.Defs.Bosses[listEntry]
			local text10 = string.format("%s (%s)", tostring(listEntry), tostring(defs and defs.name or listEntry))
			table.insert(options.elemBosses, text10)
			options.elemBossByLabel[text10] = listEntry
		end
	end
	if #options.elemBosses == 0 then
		table.insert(options.elemBosses, "er_puck (Puck)")
		options.elemBossByLabel["er_puck (Puck)"] = "er_puck"
	end
	if modules.Ramen and type(modules.Ramen.Meals) == "table" then
		for index13, meal in ipairs(modules.Ramen.Meals) do
			if type(meal) == "table" and meal.id then
				local text11 = string.format("%s (%s)", tostring(meal.name or meal.id), tostring(meal.id))
				table.insert(options.ramenMeals, text11)
				options.ramenIdByLabel[text11] = meal.id
			end
		end
	end
	if #options.ramenMeals == 0 then
		table.insert(options.ramenMeals, "COSMIC PARFAIT (parfait)")
		options.ramenIdByLabel["COSMIC PARFAIT (parfait)"] = "parfait"
	end
	if modules.World and type(modules.World.Maps) == "table" then
		for index14, map in pairs(modules.World.Maps) do
			if type(map) == "table" then
				local spawn = map.spawn or { x = 836, y = 500 }
				local text12 = string.format("[%s] Spawn", tostring(map.name or index14))
				table.insert(options.worldZones, text12)
				options.worldZoneByLabel[text12] = { map = index14, x = spawn.x or 836, y = spawn.y or 500 }
				for index15, zone in ipairs(map.zones or {}) do
					if type(zone) == "table" and (zone.id or zone.to or zone.name) then
						local text13 = tostring(zone.id or zone.to or zone.name)
						local text14 = string.format("[%s] %s", tostring(map.name or index14), text13)
						if not options.worldZoneByLabel[text14] then
							table.insert(options.worldZones, text14)
							options.worldZoneByLabel[text14] = {
								map = index14,
								x = zone.x or 836,
								y = zone.y or 500,
								to = zone.to,
							}
						end
					end
				end
			end
		end
		table.sort(options.worldZones)
	end
end

-- ======================================================================
-- Automation helpers: targeting, gear, pets, dungeons and rewards
-- ======================================================================
local automation = {}
do
	automation.fmtNum = function(amount)
		local amount2 = math.floor(tonumber(amount) or 0)
		do
			if amount2 >= 1e9 then
				return string.format("%.2fB", amount2 / 1e9)
			end
			if amount2 >= 1e6 then
				return string.format("%.2fM", amount2 / 1e6)
			end
			if amount2 >= 1e3 then
				return string.format("%.1fK", amount2 / 1e3)
			end
		end
		return tostring(amount2)
	end
	automation.isInSpecialMode = function()
		do
			if runtime.inWorldBoss then
				return true, "World Boss"
			end
			if modules.DungeonUI and type(modules.DungeonUI.InFight) == "function" and modules.DungeonUI.InFight() then
				return true, "Dungeon"
			end
			if modules.SpeedUI and type(modules.SpeedUI.InRun) == "function" and modules.SpeedUI.InRun() then
				return true, "SpeedRun"
			end
			if modules.StoryUI and type(modules.StoryUI.InStory) == "function" and modules.StoryUI.InStory() then
				return true, "Story"
			end
		end
		do
			if modules.RaidUI and type(modules.RaidUI.InRaid) == "function" and modules.RaidUI.InRaid() then
				return true, "Raid"
			end
			if modules.BossRushUI and type(modules.BossRushUI.InRush) == "function" and modules.BossRushUI.InRush() then
				return true, "Boss Rush"
			end
			if
				modules.ElemRushUI
				and type(modules.ElemRushUI.InFight) == "function"
				and modules.ElemRushUI.InFight()
			then
				return true, "Elem Rush"
			end
			if modules.ArenaUI and type(modules.ArenaUI.InArena) == "function" and modules.ArenaUI.InArena() then
				return true, "Arena"
			end
			if modules.GuildUI and type(modules.GuildUI.InFight) == "function" and modules.GuildUI.InFight() then
				return true, "Guild Boss"
			end
		end
		return false, "Infinite"
	end
	automation.getUnitPower = function(playerData, unitKey)
		if not modules.Meta or not modules.Defs or not modules.Defs.Chars or not modules.Defs.Chars[unitKey] then
			return 0
		end
		local success13, result12 = pcall(modules.Meta.FighterStats, playerData, unitKey)
		if not success13 or type(result12) ~= "table" then
			return 0
		end
		local success14, result13 = pcall(modules.Meta.Power, result12)
		if success14 and type(result13) == "number" then
			return result13
		end
		return 0
	end
	automation.scoreGear = function(gear)
		if type(gear) ~= "table" then
			return 0
		end
		local r = tonumber(gear.r) or 1
		local l = tonumber(gear.l) or 0
		local count3 = 0
		if modules.Equip and type(modules.Equip.Quality) == "function" then
			local success16, result15 = pcall(modules.Equip.Quality, gear)
			if success16 and type(result15) == "number" then
				count3 = result15
			end
		end
		return r * 100000 + l * 1000 + math.floor(count3 * 500)
	end
	automation.scorePet = function(pet)
		if type(pet) ~= "table" then
			return 0
		end
		local pets = modules.Pets and type(modules.Pets.Def) == "function" and modules.Pets.Def(pet.k) or nil
		local pets2 = (pets and tonumber(pets.rarity)) or 1
		local value11 = (pet.sh ~= nil) and 1 or 0
		local st = tonumber(pet.st) or 0
		local count2 = 0
		if modules.Pets and type(modules.Pets.Quality) == "function" then
			local success15, result14 = pcall(modules.Pets.Quality, pet.k, pet.s)
			if success15 and type(result14) == "number" then
				count2 = result14
			end
		end
		return value11 * 1000000 + pets2 * 10000 + st * 500 + math.floor(count2 * 100)
	end
end
automation.pickBestTargetId = function()
	if not modules.Field or type(modules.Field.views) ~= "table" then
		return nil
	end
	local entries13 = {}
	for index16, view in pairs(modules.Field.views) do
		if type(view) == "table" and view.side == "foe" and view.alive ~= false and (tonumber(view.hp) or 0) > 0 then
			table.insert(entries13, { id = index16, v = view })
		end
	end
	if #entries13 == 0 then
		return nil
	end
	local targetPriority = config.TargetPriority
	table.sort(entries13, function(record3, record4)
		local v, v2 = record3.v, record4.v
		local defs2 = modules.Defs and type(modules.Defs.Role) == "function" and modules.Defs.Role(v.key) or ""
		local defs3 = modules.Defs and type(modules.Defs.Role) == "function" and modules.Defs.Role(v2.key) or ""
		if targetPriority == "Boss Only" then
			if v.boss ~= v2.boss then
				return v.boss == true
			end
		elseif targetPriority == "Healers First" then
			local value12 = (defs2 == "healer" or defs2 == "support")
			local value13 = (defs3 == "healer" or defs3 == "support")
			if value12 ~= value13 then
				return value12
			end
		elseif targetPriority == "Boss -> Healer -> Lowest HP" then
			if v.boss ~= v2.boss then
				return v.boss == true
			end
			local value14 = (defs2 == "healer" or defs2 == "support")
			local value15 = (defs3 == "healer" or defs3 == "support")
			if value14 ~= value15 then
				return value14
			end
		elseif targetPriority == "Highest HP" then
			return (tonumber(v.hp) or 0) > (tonumber(v2.hp) or 0)
		end
		return (tonumber(v.hp) or 0) < (tonumber(v2.hp) or 0)
	end)
	return entries13[1] and entries13[1].id or nil
end
automation.castReadyGearAbilities = function()
	if not modules.Field or type(modules.Field.views) ~= "table" then
		return 0
	end
	local count4 = 0
	local userId2 = localPlayer.UserId
	local startedAt5 = os.clock()
	for index17, view2 in pairs(modules.Field.views) do
		if
			type(view2) == "table"
			and view2.side == "team"
			and view2.alive ~= false
			and (view2.own == nil or view2.own == userId2)
		then
			if type(view2.gr) == "table" then
				for index18, grEntry in pairs(view2.gr) do
					if grEntry then
						local value16 = tostring(view2.id) .. ":" .. tostring(index18)
						if (startedAt5 - (runtime.lastGearTap[value16] or 0)) >= 0.65 then
							runtime.lastGearTap[value16] = startedAt5
							if fireRemote("GearAbility", view2.id, index18) then
								count4 = count4 + 1
							end
						end
					end
				end
			end
		end
	end
	return count4
end
automation.equipBestTeam = function()
	local playerData3 = getPlayerData()
	if type(playerData3.owned) ~= "table" then
		return 0
	end
	local entries14 = {}
	for index19 in pairs(playerData3.owned) do
		if modules.Defs and modules.Defs.Chars and modules.Defs.Chars[index19] then
			table.insert(entries14, { key = index19, power = automation.getUnitPower(playerData3, index19) })
		end
	end
	table.sort(entries14, function(record5, record6)
		return record5.power > record6.power
	end)
	local defs4 = (modules.Defs and modules.Defs.TeamSize) or 4
	local entries15 = {}
	for index20 = 1, math.min(defs4, #entries14) do
		table.insert(entries15, entries14[index20].key)
	end
	if #entries15 > 0 then
		fireRemote("SetTeam", entries15)
		setActionStatus("Equipped Best Team (" .. #entries15 .. " units)")
	end
	return #entries15
end
local function updateWaveMetrics()
	do
		if not modules.Field then
			return nil
		end
		if type(modules.Field.Views) == "function" then
			local success17, result16 = pcall(modules.Field.Views)
			if success17 and type(result16) == "table" then
				return result16
			end
		end
		if type(modules.Field.views) == "table" then
			return modules.Field.views
		end
	end
	return nil
end
do
	automation.findFieldBossId = function()
		local updateWaveMetricsResult2 = updateWaveMetrics()
		if type(updateWaveMetricsResult2) ~= "table" then
			return nil
		end
		for index22, updateWaveMetricsResult2Entry in pairs(updateWaveMetricsResult2) do
			if
				type(updateWaveMetricsResult2Entry) == "table"
				and updateWaveMetricsResult2Entry.side == "foe"
				and updateWaveMetricsResult2Entry.alive ~= false
				and (tonumber(updateWaveMetricsResult2Entry.hp) or 0) > 0
				and updateWaveMetricsResult2Entry.boss == true
			then
				return updateWaveMetricsResult2Entry.id or index22
			end
		end
		return nil
	end
	automation.isFieldUnitAlive = function(unitId)
		if unitId == nil then
			return false
		end
		local updateWaveMetricsResult = updateWaveMetrics()
		if type(updateWaveMetricsResult) ~= "table" then
			return false
		end
		local value17 = updateWaveMetricsResult[unitId]
		if type(value17) == "table" and value17.side == "foe" then
			return value17.alive ~= false and (tonumber(value17.hp) or 0) > 0
		end
		for index21, updateWaveMetricsResultEntry in pairs(updateWaveMetricsResult) do
			if
				type(updateWaveMetricsResultEntry) == "table"
				and updateWaveMetricsResultEntry.side == "foe"
				and (updateWaveMetricsResultEntry.id == unitId or index21 == unitId)
			then
				return updateWaveMetricsResultEntry.alive ~= false
					and (tonumber(updateWaveMetricsResultEntry.hp) or 0) > 0
			end
		end
		return false
	end
	automation.trySetTeamWaveReset = function(value157, value158, value159)
		local isInSpecialModeResult, value160 = automation.isInSpecialMode()
		if isInSpecialModeResult then
			if not value158 or value160 ~= "Story" then
				return false
			end
		end
		if LoopSys and LoopSys.rt and LoopSys.rt.savedElemTeam then
			return false
		end
		local startedAt6 = os.clock()
		if (startedAt6 - (runtime.lastSetTeamResetAt or 0)) < (tonumber(value159) or 1.0) then
			return false
		end
		local playerData4 = getPlayerData()
		do
			if type(playerData4.team) ~= "table" or #playerData4.team == 0 then
				return false
			end
			runtime.lastSetTeamResetAt = startedAt6
			runtime.bossWaveTargetId = nil
			fireRemote("SetTeam", table.clone(playerData4.team))
			if value157 and value157 ~= "" then
				setActionStatus(value157)
			end
		end
		return true
	end
end
automation.checkImmortalAntiWipe = function()
	if not config.ImmortalAntiWipe or runtime.bossWaveResetPending or runtime.optDropToWave1Pending then
		return false
	end
	local isInSpecialModeResult2, value161 = automation.isInSpecialMode()
	do
		if isInSpecialModeResult2 and value161 ~= "Story" then
			return false
		end
		if LoopSys and LoopSys.rt and LoopSys.rt.savedElemTeam then
			return false
		end
		if (os.clock() - (runtime.lastSetTeamResetAt or 0)) < 2.2 then
			return false
		end
	end
	local updateWaveMetricsResult3 = updateWaveMetrics()
	if type(updateWaveMetricsResult3) ~= "table" then
		return false
	end
	local clampResult = math.clamp(tonumber(config.AntiWipeHpPct) or 25, 1, 90)
	local count5 = 0
	local value18 = nil
	for index23, updateWaveMetricsResult3Entry in pairs(updateWaveMetricsResult3) do
		if
			type(updateWaveMetricsResult3Entry) == "table"
			and updateWaveMetricsResult3Entry.side == "team"
			and not updateWaveMetricsResult3Entry.summon
		then
			count5 = count5 + 1
			local hp = tonumber(updateWaveMetricsResult3Entry.hp) or 0
			local maxHp = tonumber(updateWaveMetricsResult3Entry.maxHp) or 0
			if updateWaveMetricsResult3Entry.alive == false or hp <= 0 then
				value18 = "Ally Down"
				break
			elseif maxHp > 0 and (hp / maxHp) * 100 <= clampResult then
				value18 = string.format("HP %.0f%%", (hp / maxHp) * 100)
				break
			end
		end
	end
	if count5 == 0 or not value18 then
		return false
	end
	local trySetTeamWaveResetResult = automation.trySetTeamWaveReset("", true, 2.2)
	if trySetTeamWaveResetResult then
		runtime.waveAntiWipeHit = true
		runtime.antiWipeCount = (runtime.antiWipeCount or 0) + 1
		setActionStatus(string.format("🛡️ Anti-Wipe Reset (%s) #%d", value18, runtime.antiWipeCount))
		return true
	end
	return false
end
automation.stepAutoGemRamen = function(playerData2, now)
	if not modules.Ramen or type(modules.Ramen.Meal) ~= "function" then
		return false
	end
	local mealResult, value162 = modules.Ramen.Meal(playerData2)
	local mealResult2 = (mealResult and tonumber(mealResult.gems)) or 0
	local value19 = tonumber(value162) or 0
	for index24, entry in ipairs({ "parfait", "taiyaki" }) do
		local value20 = (entry == "parfait") and 0.25 or 0.1
		if (mealResult2 <= 0) or (value19 < 180) or (value20 > mealResult2) then
			local value21 = (type(modules.Ramen.Food) == "function")
					and (tonumber(modules.Ramen.Food(playerData2, entry)) or 0)
				or 0
			if value21 <= 0 and type(modules.Ramen.MaxCook) == "function" then
				local maxCookResult = tonumber(modules.Ramen.MaxCook(playerData2, entry)) or 0
				if maxCookResult > 0 then
					local maxCookResult2 = math.min(maxCookResult, 5)
					local invokeRemoteResult, record7 = invokeRemote("Ramen", "cook", entry, maxCookResult2)
					if invokeRemoteResult and type(record7) == "table" and record7.ok then
						value21 = value21 + maxCookResult2
						setActionStatus("🍜 Cooked Gem Ramen: " .. entry)
					end
				end
			end
			if value21 > 0 then
				local invokeRemoteResult2, record8 = invokeRemote("Ramen", "eat", entry, true)
				if invokeRemoteResult2 and type(record8) == "table" and record8.ok then
					runtime.lastRamenGemAt = now
					setActionStatus(
						string.format("🍜 Buffed +%d%% Gems (%s)", math.floor(value20 * 100 + 0.5), entry)
					)
					return true
				end
			end
		end
	end
	return false
end
automation.sellExtraPets = function(value163)
	if not modules.Pets or type(modules.Pets.Extras) ~= "function" then
		return 0
	end
	local success18, result17 = pcall(modules.Pets.Extras, value163)
	if not success18 or type(result17) ~= "table" or #result17 == 0 then
		return 0
	end
	local invokeRemoteResult3, record9 = invokeRemote("Pet", "extras")
	if invokeRemoteResult3 and type(record9) == "table" and (tonumber(record9.gems) or 0) > 0 then
		setActionStatus(
			string.format(
				"🐾 Sold %d Extra Pets (+%s Gems)",
				tonumber(record9.sold) or #result17,
				automation.fmtNum(record9.gems)
			)
		)
		return tonumber(record9.gems) or 0
	end
	return 0
end
do
	local entries19 = {
		atk = 100,
		sp = 95,
		crit = 90,
		en = 75,
		ls = 70,
		spd = 65,
		dr = 55,
		hp = 50,
		dodge = 45,
	}
	automation.scoreCrest = function(crest)
		if type(crest) ~= "string" or crest == "" then
			return 0, 0
		end
		local crests = modules.Crests and modules.Crests.Defs and modules.Crests.Defs[crest]
		if type(crests) ~= "table" then
			return 0, 0
		end
		local r2 = tonumber(crests.r) or 0
		local count6 = 0
		if type(crests.stats) == "table" then
			for index25, stat in pairs(crests.stats) do
				local value22 = entries19[index25] or 40
				count6 = count6 + (tonumber(stat) or 0) * value22
			end
		end
		return r2, count6
	end
	automation.shouldEquipNewCrest = function(value164, value165)
		if type(value165) ~= "string" or value165 == "" then
			return false
		end
		if type(value164) ~= "string" or value164 == "" then
			return true
		end
		if value164 == value165 then
			return false
		end
		local crestPopupMode = config.CrestPopupMode
		if crestPopupMode == "Always Keep Old (กด KEEP OLD ตลอด)" then
			return false
		elseif crestPopupMode == "Always Equip New (กด EQUIP NEW ตลอด)" then
			return true
		end
		local scoreCrestResult, value166 = automation.scoreCrest(value164)
		local scoreCrestResult2, value167 = automation.scoreCrest(value165)
		if
			crestPopupMode
			== "Higher Rarity Only (รับเฉพาะระดับสูงกว่า -> ต่ำ/เท่ากัน Keep Old)"
		then
			return scoreCrestResult2 > scoreCrestResult
		end
		if scoreCrestResult2 ~= scoreCrestResult then
			return scoreCrestResult2 > scoreCrestResult
		end
		return value167 > value166 + 1e-6
	end
	automation.stepCrestPopupResolver = function(record10)
		if not config.AutoCrestKeepBetter and not config.AutoCrestRoll then
			return false
		end
		local startedAt7 = os.clock()
		if runtime.crestResolveBusy or (startedAt7 - (runtime.crestLastResolveAt or 0)) < 0.25 then
			return false
		end
		record10 = record10 or getPlayerData()
		local value23 = (type(record10) == "table" and type(record10.crestPending) == "table") and record10.crestPending
			or nil
		local localPlayer2 = localPlayer and localPlayer:FindFirstChild("PlayerGui")
		local localPlayer22 = localPlayer2 and localPlayer2:FindFirstChild("CrestRoll", true) or nil
		if not value23 and not localPlayer22 then
			return false
		end
		runtime.crestResolveBusy = true
		runtime.crestLastResolveAt = startedAt7
		local success19, result18 = pcall(function()
			local value232 = value23 and value23.k or nil
			local value233 = value23 and value23.c or nil
			local value2322 = (value232 and type(record10.crests) == "table") and record10.crests[value232] or nil
			local shouldEquipNewCrestResult = automation.shouldEquipNewCrest(value2322, value233)
			local shouldEquipNewCrestResult2 = shouldEquipNewCrestResult and "replace" or "keep"
			if localPlayer22 and localPlayer22.Parent then
				local shouldEquipNewCrestResult3 = shouldEquipNewCrestResult and "EquipNew" or "KeepOld"
				local findFirstChildResult2 = localPlayer22:FindFirstChild(shouldEquipNewCrestResult3, true)
				if findFirstChildResult2 and firesignal then
					pcall(firesignal, findFirstChildResult2.Activated)
					task.wait(0.12)
				end
			end
			local playerData5 = getPlayerData()
			local value24 = (type(playerData5.crestPending) == "table")
			local localPlayer23 = localPlayer2 and localPlayer2:FindFirstChild("CrestRoll", true) or nil
			if value24 or localPlayer23 then
				local invokeRemoteResult4, record11 = invokeRemote("Crest", shouldEquipNewCrestResult2)
				if invokeRemoteResult4 and type(record11) == "table" and record11.ok then
					playerData5.crestPending = nil
					if shouldEquipNewCrestResult and value232 and value233 then
						playerData5.crests = type(playerData5.crests) == "table" and playerData5.crests or {}
						playerData5.crests[value232] = value233
					end
				end
				if localPlayer23 and localPlayer23.Parent then
					pcall(function()
						localPlayer23:Destroy()
					end)
				end
			end
			local value2332 = value233 and modules.Crests and modules.Crests.Defs and modules.Crests.Defs[value233]
			local value23322 = (value2332 and value2332.name) or tostring(value233 or "?")
			setActionStatus(
				(shouldEquipNewCrestResult and "✅ Crest Equip New: " or "🛡️ Crest Keep Old: ") .. value23322
			)
			return true
		end)
		runtime.crestResolveBusy = false
		return success19 and result18 == true
	end
end
do
	automation.requestOptRescout = function()
		runtime.optLockedWave = 0
		runtime.bestOptWave = 0
		runtime.bestOptGps = 0
		runtime.optWaveGps = {}
		runtime.bossWaveResetPending = false
		local wave = tonumber(getPlayerData().wave) or 0
		local bossOptMaxClearSec = tonumber(config.BossOptMaxClearSec) or 2.0
		if
			wave > 10
			and ((runtime.lastClearSec or 0) <= 0 or (runtime.lastClearSec or 0) >= bossOptMaxClearSec or wave >= 30)
		then
			runtime.optDropToWave1Pending = true
			fireRemote("Setting", "opt", { "waveReset", 1 })
			setActionStatus("⬇️ Dropping W" .. wave .. " -> W1 on clear to scout Peak Gems/s...")
		else
			runtime.optDropToWave1Pending = false
			setActionStatus("🔍 Scouting Peak Gems/sec upward...")
		end
	end
	automation.pickNextBondKey = function(record14, value168)
		if type(record14) ~= "table" or type(record14.owned) ~= "table" then
			return nil
		end
		local value28 = type(record14.bond) == "table" and record14.bond or {}
		local entries21 = {}
		for index26, entry2 in ipairs(type(record14.team) == "table" and record14.team or {}) do
			entries21[entry2] = true
		end
		local value29, value30 = nil, -1
		for index27 in pairs(record14.owned) do
			if not (modules.Defs and modules.Defs.Chars) or modules.Defs.Chars[index27] then
				local value31 = tonumber(value28[index27]) or 0
				if value31 < value168 then
					local value32 = entries21[index27] and 100000 or 0
					local value33 = value32 + value31
					if value33 > value30 then
						value30 = value33
						value29 = index27
					end
				end
			end
		end
		return value29
	end
	automation.stepAutoBondRotate = function(record12)
		if not config.AutoBondRotate then
			return false
		end
		record12 = record12 or getPlayerData()
		if type(record12) ~= "table" or type(record12.owned) ~= "table" then
			return false
		end
		local number16 = 1500
		if modules.Bond and type(modules.Bond.Need) == "table" then
			local max = tonumber(modules.Bond.Max) or 10
			local value25 = tonumber(modules.Bond.Need[max])
			if value25 and value25 > 0 then
				number16 = value25
			end
		end
		local value26 = type(record12.bond) == "table" and record12.bond or {}
		local bondOn = record12.bondOn
		local bondOn2 = bondOn and (tonumber(value26[bondOn]) or 0) or number16
		local value27 = (not bondOn) or (record12.owned[bondOn] == nil) or (bondOn2 >= number16)
		if not value27 then
			return false
		end
		local pickNextBondKeyResult = automation.pickNextBondKey(record12, number16)
		if not pickNextBondKeyResult or pickNextBondKeyResult == bondOn then
			return false
		end
		local invokeRemoteResult5, record13 = invokeRemote("Bond", "focus", pickNextBondKeyResult)
		if invokeRemoteResult5 and type(record13) == "table" and record13.ok then
			runtime.bondRotateCount = (runtime.bondRotateCount or 0) + 1
			local defs5 = (
				modules.Defs
				and modules.Defs.Chars
				and modules.Defs.Chars[pickNextBondKeyResult]
				and modules.Defs.Chars[pickNextBondKeyResult].name
			) or pickNextBondKeyResult
			local text15 = string.format(
				"💖 Bond Focus -> %s (%d/%d)",
				tostring(defs5),
				tonumber(value26[pickNextBondKeyResult]) or 0,
				number16
			)
			setActionStatus(text15)
			if Window and Window._Notify then
				pcall(Window._Notify, "💖 Auto Bond Rotator", text15, 2.5)
			end
			return true
		end
		return false
	end
	automation.equipBestGearOnTeam = function()
		local playerData7 = getPlayerData()
		local team = playerData7.team or {}
		local gear2 = playerData7.gear or {}
		if #team == 0 or next(gear2) == nil then
			return 0
		end
		local entries22 = {}
		for index29, gear2Entry in pairs(gear2) do
			table.insert(entries22, { id = index29, g = gear2Entry, score = automation.scoreGear(gear2Entry) })
		end
		table.sort(entries22, function(record16, record17)
			return record16.score > record17.score
		end)
		local meta = (modules.Meta and modules.Meta.GearSlots) or 2
		local entries23 = {}
		local count7 = 0
		for index30, teamEntry in ipairs(team) do
			local entries24 = {}
			for index31 = 1, meta do
				local value36 = nil
				for index32, entries22Entry in ipairs(entries22) do
					if
						not entries23[entries22Entry.id]
						and entries22Entry.g
						and entries22Entry.g.t
						and not entries24[entries22Entry.g.t]
					then
						value36 = entries22Entry
						break
					end
				end
				if value36 then
					entries23[value36.id] = true
					entries24[value36.g.t] = true
					local equip = playerData7.equip
						and playerData7.equip[teamEntry]
						and playerData7.equip[teamEntry][index31]
					if equip ~= value36.id then
						local invokeRemoteResult7, record18 =
							invokeRemote("Gear", "equip", teamEntry, index31, value36.id)
						if invokeRemoteResult7 and type(record18) == "table" and record18.ok then
							count7 = count7 + 1
						end
						task.wait(0.08)
					end
				end
			end
		end
		if count7 > 0 then
			setActionStatus("Auto-Equipped " .. count7 .. " Best Gear")
		end
		return count7
	end
	automation.equipBestPet = function()
		local playerData6 = getPlayerData()
		local petBag = playerData6.petBag or {}
		local value34, value35 = nil, -1
		for index28, petBagEntry in pairs(petBag) do
			local scorePetResult = automation.scorePet(petBagEntry)
			if scorePetResult > value35 then
				value35 = scorePetResult
				value34 = index28
			end
		end
		if value34 and playerData6.petId ~= value34 then
			local invokeRemoteResult6, record15 = invokeRemote("Pet", "equip", value34)
			if invokeRemoteResult6 and type(record15) == "table" and record15.ok then
				setActionStatus("Equipped Best Pet: " .. tostring(petBag[value34].k))
				return true
			end
		end
		return false
	end
end
do
	automation.fuseDuplicatePets = function()
		local playerData8 = getPlayerData()
		local petBag2 = playerData8.petBag or {}
		local pets3 = (modules.Pets and modules.Pets.MaxStars) or 5
		local count8 = 0
		local entries25 = {}
		do
			for index33, petBag2Entry in pairs(petBag2) do
				if type(petBag2Entry) == "table" and petBag2Entry.k then
					entries25[petBag2Entry.k] = entries25[petBag2Entry.k] or {}
					table.insert(
						entries25[petBag2Entry.k],
						{ id = index33, p = petBag2Entry, score = automation.scorePet(petBag2Entry) }
					)
				end
			end
			for index34, entries25Entry in pairs(entries25) do
				if #entries25Entry >= 2 then
					table.sort(entries25Entry, function(record19, record20)
						return record19.score > record20.score
					end)
					local value37 = entries25Entry[1]
					if (tonumber(value37.p.st) or 0) < pets3 then
						for index35 = #entries25Entry, 2, -1 do
							local value38 = entries25Entry[index35]
							if value38.id ~= playerData8.petId and not value38.p.sh then
								local invokeRemoteResult8, record21 =
									invokeRemote("Pet", "fuse", value37.id, value38.id)
								if invokeRemoteResult8 and type(record21) == "table" and record21.ok then
									count8 = count8 + 1
									task.wait(0.12)
								end
								if
									(
										tonumber(
											getPlayerData().petBag
												and getPlayerData().petBag[value37.id]
												and getPlayerData().petBag[value37.id].st
										) or pets3
									) >= pets3
								then
									break
								end
							end
						end
					end
				end
			end
			if count8 > 0 then
				setActionStatus("Fused " .. count8 .. " Pets")
			end
		end
		return count8
	end
	automation.sellWeakPets = function(maxRarity)
		local playerData10 = getPlayerData()
		local petBag3 = playerData10.petBag or {}
		local entries28 = {}
		for index37, petBag3Entry in pairs(petBag3) do
			if index37 ~= playerData10.petId and petBag3Entry.sh == nil and (tonumber(petBag3Entry.st) or 0) == 0 then
				local pets4 = modules.Pets and type(modules.Pets.Def) == "function" and modules.Pets.Def(petBag3Entry.k)
					or nil
				local pets42 = (pets4 and tonumber(pets4.rarity)) or 1
				if pets42 <= maxRarity then
					table.insert(entries28, index37)
				end
			end
		end
		if #entries28 > 0 then
			local invokeRemoteResult9, record22 = invokeRemote("Pet", "sellmany", entries28)
			if invokeRemoteResult9 and type(record22) == "table" and record22.ok then
				setActionStatus("Sold " .. #entries28 .. " Weak Pets")
				return #entries28
			end
		end
		return 0
	end
	automation.salvageWeakGear = function(maxRarity2)
		local playerData11 = getPlayerData()
		local gear3 = playerData11.gear or {}
		local entries29 = {}
		for index38, equipEntry in pairs(playerData11.equip or {}) do
			if type(equipEntry) == "table" then
				for index39, equipEntryEntry in pairs(equipEntry) do
					if type(equipEntryEntry) == "string" and equipEntryEntry ~= "" then
						entries29[equipEntryEntry] = true
					end
				end
			end
		end
		local entries30 = {}
		for index40, gear3Entry in pairs(gear3) do
			if not entries29[index40] and not gear3Entry.lk and (tonumber(gear3Entry.l) or 0) == 0 then
				if (tonumber(gear3Entry.r) or 1) <= maxRarity2 then
					table.insert(entries30, index40)
				end
			end
		end
		if #entries30 > 0 then
			local invokeRemoteResult10, record23 = invokeRemote("Gear", "salvagemany", entries30)
			if invokeRemoteResult10 and type(record23) == "table" and record23.ok then
				setActionStatus("Salvaged " .. #entries30 .. " Weak Gear")
				return #entries30
			end
		end
		return 0
	end
	automation.claimEverything = function()
		local playerData9 = getPlayerData()
		do
			invokeRemote("Claim", "all")
			invokeRemote("Claim", "bonus")
			if not (playerData9.daily and playerData9.daily.claimed) then
				invokeRemote("Claim", "daily")
			end
			if not playerData9.groupGift then
				invokeRemote("Claim", "group")
			end
			if
				modules.Meta
				and type(modules.Meta.Achievements) == "table"
				and type(modules.Meta.MilestoneProgress) == "function"
			then
				for index36, achievement in ipairs(modules.Meta.Achievements) do
					if not (playerData9.ms and playerData9.ms[achievement.id]) then
						local success20, result19 = pcall(modules.Meta.MilestoneProgress, playerData9, achievement)
						if success20 and type(result19) == "number" and result19 >= (achievement.goal or 0) then
							invokeRemote("Claim", "milestone", achievement.id)
							task.wait(0.06)
						end
					end
				end
			end
			setActionStatus("Claimed Quests / Daily / Milestones")
		end
	end
end
automation.handleDungeonTurn = function(turnState)
	if type(turnState) ~= "table" or not isRunning() then
		return
	end
	if config.AutoDungeonPerfectCombat and type(turnState.def) == "table" and type(turnState.def.who) == "table" then
		local userId3 = localPlayer.UserId
		local findResult = table.find(turnState.def.who, userId3) or table.find(turnState.def.who, 0)
		if findResult then
			local value39 = "dodge:" .. tostring(turnState.def.k)
			if runtime.lastDgTurnKey ~= value39 then
				runtime.lastDgTurnKey = value39
				local zone2 = tonumber(turnState.def.zone) or 0.6
				task.spawn(function()
					local dungeon = (
						modules.Dungeon
						and modules.Dungeon.Mini
						and modules.Dungeon.Mini.dodge
						and modules.Dungeon.Mini.dodge.lead
					) or 0.25
					task.wait(math.max(0.25, tonumber(turnState.def.lead) or dungeon))
					if isRunning() then
						invokeRemote("Dungeon", "act", { a = "dodge", aim = zone2 })
						setActionStatus("Dungeon Perfect Dodge!")
					end
				end)
			end
		end
	end
	if config.AutoDungeonPerfectCombat and turnState.wait == true and turnState.owner == localPlayer.UserId then
		local value40 = "turn:"
			.. tostring(turnState.floor)
			.. ":"
			.. tostring(turnState.round)
			.. ":"
			.. tostring(turnState.actor)
		if runtime.lastDgTurnKey ~= value40 then
			runtime.lastDgTurnKey = value40
			local userId4 = localPlayer.UserId
			local enabled2 = false
			for index41, skill in ipairs(turnState.skills or {}) do
				if (skill[1] == userId4 or skill[1] == 0) and (tonumber(skill[4]) or 0) <= 0 then
					enabled2 = true
					break
				end
			end
			local count9, number20 = 0, 99
			if type(turnState.bars) == "table" then
				count9 = tonumber(turnState.bars[1]) or tonumber(turnState.bars.have) or 0
				number20 = tonumber(turnState.bars[2]) or tonumber(turnState.bars.need) or 99
			end
			local text16 = "attack"
			if count9 >= number20 and number20 > 0 then
				text16 = "ult"
			elseif enabled2 then
				text16 = "skill"
			end
			local zone3 = tonumber(turnState.zone) or 0.6
			task.spawn(function()
				task.wait(0.18)
				if isRunning() then
					invokeRemote("Dungeon", "act", { a = text16, aim = zone3 })
					setActionStatus("Dungeon Act: " .. text16 .. " (Perfect)")
				end
			end)
		end
	end
end
automation.handleDungeonChoice = function(choiceState)
	if not config.AutoDungeonPickChoice or type(choiceState) ~= "table" or type(choiceState.options) ~= "table" then
		return
	end
	if #choiceState.options == 0 then
		return
	end
	local value41 = "choice:" .. tostring(choiceState.floor) .. ":" .. tostring(#choiceState.options)
	if runtime.lastDgChoiceKey == value41 then
		return
	end
	runtime.lastDgChoiceKey = value41
	local number21, value42 = 1, -999
	for index42, option in ipairs(choiceState.options) do
		local count10 = 0
		local text17 = tostring(option.id or "")
		local text18 = tostring(option.tier or "")
		if text17 == "fullheal" or text17 == "partyheal" then
			count10 = 90
		elseif text17 == "revive" then
			count10 = 85
		elseif text17 == "surge" or text18 == "rare" then
			count10 = 75
		elseif text17 == "bars" then
			count10 = 65
		elseif text17 == "atk" then
			count10 = 60
		elseif text17 == "chest" then
			count10 = 58
		elseif text17 == "hp" or text17 == "heal" then
			count10 = 45
		elseif text18 == "cursed" or text17 == "pact" then
			if config.DungeonChoicePriority == "Aggressive Cursed Pact First" then
				count10 = 100
			else
				count10 = 15
			end
		end
		if count10 > value42 then
			value42 = count10
			number21 = index42
		end
	end
	task.spawn(function()
		task.wait(0.25)
		if isRunning() then
			invokeRemote("Dungeon", "pick", number21)
			setActionStatus("Dungeon Picked Blessing #" .. number21)
		end
	end)
end
automation.autoTavernStep = function()
	if not modules.Tavern then
		return
	end
	local playerData12 = getPlayerData()
	local runsResult = modules.Tavern.Runs(playerData12, modules.Tavern.Now())
	for index43, runsResultEntry in ipairs(runsResult) do
		if
			type(runsResultEntry) == "table"
			and (tonumber(runsResultEntry.left) or 999) <= 0
			and runsResultEntry.run
			and runsResultEntry.run.idx
		then
			invokeRemote("Tavern", "collect", runsResultEntry.run.idx)
			setActionStatus("Collected Tavern Expedition #" .. tostring(runsResultEntry.run.idx))
			task.wait(0.2)
		end
	end
	playerData12 = getPlayerData()
	local value43 = #modules.Tavern.Runs(playerData12, modules.Tavern.Now())
	local slotCountResult = modules.Tavern.SlotCount(playerData12)
	if value43 >= slotCountResult then
		return
	end
	local todayResult, value169 = modules.Tavern.Today(playerData12)
	local boardResult = modules.Tavern.Board(localPlayer.UserId, todayResult, value169)
	if type(boardResult) ~= "table" then
		return
	end
	local entries32 = {}
	for index44, runsResultEntry2 in ipairs(modules.Tavern.Runs(playerData12, modules.Tavern.Now())) do
		if runsResultEntry2.run and runsResultEntry2.run.idx then
			entries32[runsResultEntry2.run.idx] = true
		end
		if runsResultEntry2.run and type(runsResultEntry2.run.f) == "table" then
			for index45, fEntry in ipairs(runsResultEntry2.run.f) do
				entries32["unit:" .. fEntry] = true
			end
		end
	end
	for index46, teamEntry2 in ipairs(playerData12.team or {}) do
		entries32["unit:" .. teamEntry2] = true
	end
	local entries33 = {}
	for index47 in pairs(playerData12.owned or {}) do
		if
			not entries32["unit:" .. index47]
			and modules.Defs
			and modules.Defs.Chars
			and modules.Defs.Chars[index47]
		then
			table.insert(entries33, index47)
		end
	end
	for index48, boardResultEntry in ipairs(boardResult) do
		if value43 >= slotCountResult then
			break
		end
		if
			type(boardResultEntry) == "table"
			and not entries32[boardResultEntry.idx]
			and not (
				playerData12.tav
				and playerData12.tav.took
				and playerData12.tav.took[tostring(boardResultEntry.idx)]
			)
		then
			local size = tonumber(boardResultEntry.size) or 2
			local entries34 = {}
			for index49, entries33Entry in ipairs(entries33) do
				if not entries32["unit:" .. entries33Entry] then
					table.insert(entries34, entries33Entry)
				end
			end
			if #entries34 >= size then
				local entries35 = {}
				if type(modules.Tavern.Fits) == "function" then
					for index50, entries34Entry in ipairs(entries34) do
						local success21, result20 =
							pcall(modules.Tavern.Fits, playerData12, entries34Entry, boardResultEntry)
						if success21 and result20 then
							table.insert(entries35, entries34Entry)
							if #entries35 >= size then
								break
							end
						end
					end
				end
				if #entries35 < size then
					for index51, entries34Entry2 in ipairs(entries34) do
						if not table.find(entries35, entries34Entry2) then
							table.insert(entries35, entries34Entry2)
							if #entries35 >= size then
								break
							end
						end
					end
				end
				local value44 = #entries35 == size
				if value44 and type(modules.Tavern.Met) == "function" then
					local success22, result21 = pcall(modules.Tavern.Met, playerData12, entries35, boardResultEntry)
					if success22 and type(result21) == "table" and result21.all == false then
						value44 = false
					end
				end
				if value44 then
					local invokeRemoteResult11, record24 =
						invokeRemote("Tavern", "send", boardResultEntry.idx, entries35)
					if invokeRemoteResult11 and type(record24) == "table" and record24.ok then
						for index52, entries35Entry in ipairs(entries35) do
							entries32["unit:" .. entries35Entry] = true
						end
						entries32[boardResultEntry.idx] = true
						value43 = value43 + 1
						setActionStatus("Sent Tavern #" .. tostring(boardResultEntry.idx))
						task.wait(0.2)
					end
				end
			end
		end
	end
end

automation.worldTeleportTo = function(zoneId, value170, value171)
	do
		if modules.WorldUI and type(modules.WorldUI.Travel) == "function" and modules.WorldUI.Map() ~= zoneId then
			pcall(modules.WorldUI.Travel, zoneId)
			task.wait(0.15)
		end
		fireRemote(
			"World",
			"move",
			zoneId,
			math.floor(tonumber(value170) or 836),
			math.floor(tonumber(value171) or 500),
			0
		)
		setActionStatus(
			"Moved to ["
				.. tostring(zoneId)
				.. "] ("
				.. math.floor(tonumber(value170) or 0)
				.. ","
				.. math.floor(tonumber(value171) or 0)
				.. ")"
		)
	end
end

-- ======================================================================
-- Auto-loop queue and battle-state machine
-- ======================================================================
local autoLoop = {}
do
	autoLoop.MODE_OPTIONS = {
		"🏯 Dungeon (ดันเจี้ยน)",
		"📖 Story (เนื้อเรื่อง)",
		"⚡ Story Speed Run (สปีดรันแชปเตอร์)",
		"👹 Raid Boss (เรดบอส)",
		"🌀 Boss Rush (บอสรัช)",
		"⚡ Elemental Rush (บอสธาตุ)",
		"⚔️ Arena PvP (อารีน่า)",
		"🏰 Guild Boss (บอสกิลด์)",
		"🐉 World Boss (เวิลด์บอสเมื่อเกิด)",
		"♾️ Infinite Wave Hold (พักฟาร์มเวฟ)",
	}
	autoLoop.MODE_BY_LABEL = {
		["🏯 Dungeon (ดันเจี้ยน)"] = "dungeon",
		["📖 Story (เนื้อเรื่อง)"] = "story",
		["⚡ Story Speed Run (สปีดรันแชปเตอร์)"] = "speedrun",
		["👹 Raid Boss (เรดบอส)"] = "raid",
		["🌀 Boss Rush (บอสรัช)"] = "bossrush",
		["⚡ Elemental Rush (บอสธาตุ)"] = "elemrush",
		["⚔️ Arena PvP (อารีน่า)"] = "arena",
		["🏰 Guild Boss (บอสกิลด์)"] = "guildboss",
		["🐉 World Boss (เวิลด์บอสเมื่อเกิด)"] = "worldboss",
		["♾️ Infinite Wave Hold (พักฟาร์มเวฟ)"] = "infinite",
	}
	autoLoop.LABEL_BY_MODE = {}
end
do
	for index54, mODEBYLABELEntry in pairs(autoLoop.MODE_BY_LABEL) do
		autoLoop.LABEL_BY_MODE[mODEBYLABELEntry] = index54
	end
	autoLoop.rt = {
		stepIdx = 1,
		roundDone = 0,
		cycleCount = 0,
		totalDone = {},
		inFlight = nil,
		storyOwnedStep = nil,
		lastLaunchAt = 0,
		lastCycleScanAt = 0,
		leavingUntil = 0,
		storyTransitioningUntil = 0,
		lastRushChoiceAt = 0,
		statusText = "Idle (Stopped)",
		savedElemTeam = nil,
		emptyNotified = false,
		arenaFoughtDay = 0,
		arenaFoughtIds = {},
		onStatusChanged = nil,
	}
	autoLoop.notifyUI = function()
		if type(autoLoop.rt.onStatusChanged) == "function" then
			elevateThreadIdentity()
			pcall(autoLoop.rt.onStatusChanged)
		end
	end
	autoLoop.normalizeQueue = function()
		if type(config.AutoLoopQueue) ~= "table" then
			config.AutoLoopQueue = {}
		end
		local entries38 = {}
		do
			for index53, autoLoopQueueEntry in ipairs(config.AutoLoopQueue) do
				if
					type(autoLoopQueueEntry) == "table"
					and type(autoLoopQueueEntry.mode) == "string"
					and autoLoop.LABEL_BY_MODE[autoLoopQueueEntry.mode]
				then
					table.insert(entries38, {
						mode = autoLoopQueueEntry.mode,
						label = autoLoopQueueEntry.label or autoLoop.LABEL_BY_MODE[autoLoopQueueEntry.mode],
						rounds = math.max(1, math.floor(tonumber(autoLoopQueueEntry.rounds) or 1)),
						detail = tostring(autoLoopQueueEntry.detail or ""),
						params = type(autoLoopQueueEntry.params) == "table" and autoLoopQueueEntry.params or {},
					})
				end
			end
			config.AutoLoopQueue = entries38
			if autoLoop.rt.stepIdx < 1 or autoLoop.rt.stepIdx > #entries38 then
				autoLoop.rt.stepIdx = 1
				autoLoop.rt.roundDone = 0
			end
		end
		return entries38
	end
end
autoLoop.snapshotParams = function(value172)
	if value172 == "dungeon" then
		return { enterMode = config.LoopDungeonEnterMode }, tostring(config.LoopDungeonEnterMode)
	elseif value172 == "story" then
		local value45 = (config.LoopStoryMode == "Push Highest Unlocked")
				and ("Push | " .. tostring(config.LoopStoryDifficulty))
			or (
				tostring(config.LoopStoryChapter)
				.. " S"
				.. tostring(config.LoopStoryStage)
				.. " | "
				.. tostring(config.LoopStoryDifficulty)
			)
		return {
			storyMode = config.LoopStoryMode,
			chapter = config.LoopStoryChapter,
			stage = config.LoopStoryStage,
			difficulty = config.LoopStoryDifficulty,
		},
			value45
	elseif value172 == "speedrun" then
		local value46 = tostring(config.LoopStoryChapter) .. " | " .. tostring(config.LoopStoryDifficulty)
		return { chapter = config.LoopStoryChapter, difficulty = config.LoopStoryDifficulty }, value46
	elseif value172 == "raid" then
		local value47 = tostring(config.LoopRaidBoss)
			.. " | "
			.. tostring(config.LoopRaidDifficulty)
			.. " | "
			.. tostring(config.LoopRaidEnterMode)
		return {
			boss = config.LoopRaidBoss,
			difficulty = config.LoopRaidDifficulty,
			enterMode = config.LoopRaidEnterMode,
		},
			value47
	elseif value172 == "elemrush" then
		local value48 = tostring(config.LoopElemRushBoss) .. (config.AutoLoopElemTeam and " | AutoElemTeam" or "")
		return { boss = config.LoopElemRushBoss, autoElemTeam = config.AutoLoopElemTeam }, value48
	elseif value172 == "infinite" then
		return {}, "Clear Waves"
	end
	return {}, "Auto"
end
autoLoop.addStep = function(value173, value174)
	autoLoop.normalizeQueue()
	local value49 = autoLoop.MODE_BY_LABEL[value173] or "dungeon"
	local number26 = math.max(1, math.floor(tonumber(value174) or 1))
	local snapshotParamsResult, value175 = autoLoop.snapshotParams(value49)
	do
		table.insert(config.AutoLoopQueue, {
			mode = value49,
			label = value173 or autoLoop.LABEL_BY_MODE[value49],
			rounds = number26,
			detail = value175,
			params = snapshotParamsResult,
		})
		autoLoop.rt.emptyNotified = false
		profileManager.scheduleAutoSave()
		autoLoop.notifyUI()
		setActionStatus("Loop Added: " .. value49 .. " x" .. number26)
	end
	return #config.AutoLoopQueue
end
autoLoop.removeLast = function()
	autoLoop.normalizeQueue()
	local value50 = #config.AutoLoopQueue
	if value50 > 0 then
		local removeResult = table.remove(config.AutoLoopQueue, value50)
		if autoLoop.rt.stepIdx > #config.AutoLoopQueue then
			autoLoop.rt.stepIdx = 1
			autoLoop.rt.roundDone = 0
			autoLoop.rt.inFlight = nil
			autoLoop.rt.storyOwnedStep = nil
		elseif autoLoop.rt.storyOwnedStep and autoLoop.rt.storyOwnedStep > #config.AutoLoopQueue then
			autoLoop.rt.storyOwnedStep = nil
		end
		profileManager.scheduleAutoSave()
		autoLoop.notifyUI()
		setActionStatus("Loop Removed: " .. tostring(removeResult.label))
	end
end
do
	autoLoop.clearQueue = function()
		config.AutoLoopQueue = {}
		autoLoop.rt.stepIdx = 1
		autoLoop.rt.roundDone = 0
		autoLoop.rt.inFlight = nil
		autoLoop.rt.storyOwnedStep = nil
		autoLoop.restoreElemTeamIfSaved()
		profileManager.scheduleAutoSave()
		autoLoop.notifyUI()
		setActionStatus("Cleared Auto Loop Queue")
	end
	autoLoop.resetCounters = function()
		do
			autoLoop.rt.stepIdx = 1
			autoLoop.rt.roundDone = 0
			autoLoop.rt.cycleCount = 0
			autoLoop.rt.totalDone = {}
			autoLoop.rt.inFlight = nil
			autoLoop.rt.storyOwnedStep = nil
		end
		autoLoop.rt.lastCycleScanAt = 0
		autoLoop.rt.leavingUntil = 0
		autoLoop.rt.storyTransitioningUntil = 0
		autoLoop.rt.arenaFoughtIds = {}
		autoLoop.restoreElemTeamIfSaved()
		autoLoop.notifyUI()
		setActionStatus("Reset Auto Loop Counters")
	end
	autoLoop.restoreElemTeamIfSaved = function()
		if type(autoLoop.rt.savedElemTeam) == "table" and #autoLoop.rt.savedElemTeam > 0 then
			fireRemote("SetTeam", autoLoop.rt.savedElemTeam)
			autoLoop.rt.savedElemTeam = nil
		end
	end
	autoLoop.resolveStoryTarget = function(value176, value177)
		local value51 = type(value176) == "table" and value176 or {}
		local storyMode = value51.storyMode or config.LoopStoryMode
		local value52 = options.storyDiffByName[value51.difficulty or config.LoopStoryDifficulty] or 1
		local number29 = 1
		if storyMode == "Push Highest Unlocked" and modules.Story then
			if type(modules.Story.DiffUnlocked) == "function" and not modules.Story.DiffUnlocked(value177, value52) then
				value52 = 1
			end
			local value53 = type(modules.Story.Prog) == "function" and modules.Story.Prog(value177, value52) or {}
			for index55 = 1, (modules.Story.Count or 65) do
				if type(modules.Story.Unlocked) == "function" and modules.Story.Unlocked(value53, index55) then
					number29 = index55
				end
			end
		else
			local value54 = options.storyChapterByLabel[value51.chapter or config.LoopStoryChapter] or 1
			local story = (modules.Story and modules.Story.PerChapter) or 5
			number29 = (value54 - 1) * story + math.clamp(tonumber(value51.stage or config.LoopStoryStage) or 1, 1, 5)
		end
		return number29, value52, storyMode
	end
end
autoLoop.cleanupModeExit = function(value178, value179)
	if value178 == "dungeon" then
		invokeRemote("Dungeon", "leave")
	elseif value178 == "bossrush" then
		invokeRemote("Rush", "leave")
	elseif value178 == "raid" then
		invokeRemote("Raid", "back")
		task.wait(0.15)
		if modules.RaidUI and type(modules.RaidUI.InRaid) == "function" and modules.RaidUI.InRaid() then
			invokeRemote("Raid", "leave")
		end
	elseif value178 == "elemrush" then
		invokeRemote("Elem", "leave")
		task.wait(0.2)
		autoLoop.restoreElemTeamIfSaved()
	elseif value178 == "arena" then
		invokeRemote("Arena", "leave")
	elseif value178 == "guildboss" then
		invokeRemote("Guild", "bossquit")
	elseif value178 == "worldboss" then
		invokeRemote("WorldBoss", "quit")
		runtime.inWorldBoss = false
	elseif value178 == "story" or value178 == "speedrun" then
		if value179 then
			invokeRemote("Story", "leave")
		end
	end
	runtime.activeSpecialEnded = nil
end
autoLoop.advanceStep = function(value180)
	autoLoop.normalizeQueue()
	autoLoop.restoreElemTeamIfSaved()
	autoLoop.rt.inFlight = nil
	autoLoop.rt.storyOwnedStep = nil
	autoLoop.rt.roundDone = 0
	local autoLoopQueue = config.AutoLoopQueue
	do
		if #autoLoopQueue == 0 then
			autoLoop.rt.stepIdx = 1
			autoLoop.notifyUI()
			return
		end
		autoLoop.rt.stepIdx = autoLoop.rt.stepIdx + 1
		if autoLoop.rt.stepIdx > #autoLoopQueue then
			autoLoop.rt.cycleCount = autoLoop.rt.cycleCount + 1
			autoLoop.rt.stepIdx = 1
			autoLoop.rt.lastCycleScanAt = os.clock()
			autoLoop.rt.arenaFoughtIds = {}
			if not config.AutoLoopRepeatCycle then
				config.AutoLoopEnabled = false
				local autoLoopEnabled = profileManager.RegisteredControls.AutoLoopEnabled
				if autoLoopEnabled and autoLoopEnabled.elem and type(autoLoopEnabled.elem.Set) == "function" then
					elevateThreadIdentity()
					profileManager.isBatchApplying = true
					pcall(function()
						autoLoopEnabled.elem:Set(false)
					end)
					profileManager.isBatchApplying = false
				end
				profileManager.scheduleAutoSave()
				autoLoop.rt.statusText = "Completed Cycle #" .. autoLoop.rt.cycleCount
				Window._Notify(
					"🔁 Auto Loop Complete!",
					"ลงครบทุกโหมดตามจำนวนรอบแล้ว (Cycle #"
						.. autoLoop.rt.cycleCount
						.. ")",
					4
				)
			end
		end
		autoLoop.notifyUI()
		if value180 then
			setActionStatus(value180)
		end
	end
end
autoLoop.markRoundFinished = function(value181)
	local inFlight = autoLoop.rt.inFlight
	if not inFlight or inFlight.finishing then
		return
	end
	inFlight.finishing = true
	local normalizeQueueResult = autoLoop.normalizeQueue()
	local value55 = normalizeQueueResult[inFlight.stepIdx]
	do
		if not value55 or value55.mode ~= inFlight.mode then
			autoLoop.rt.inFlight = nil
			return
		end
		autoLoop.rt.roundDone = autoLoop.rt.roundDone + 1
		autoLoop.rt.totalDone[value55.mode] = (autoLoop.rt.totalDone[value55.mode] or 0) + 1
	end
	local value56 = (autoLoop.rt.roundDone >= value55.rounds)
	do
		if value55.mode == "infinite" then
			if value56 then
				autoLoop.rt.inFlight = nil
				autoLoop.advanceStep("Loop Done: infinite (" .. value55.rounds .. "x)")
			else
				inFlight.finishing = false
				inFlight.startedAt = os.clock()
				local wave2 = tonumber(getPlayerData().wave) or inFlight.infLastWave or 0
				inFlight.infLastWave = wave2
				autoLoop.rt.statusText = string.format(
					"Step %d/%d: Infinite Wave (%d/%d)",
					inFlight.stepIdx,
					#normalizeQueueResult,
					autoLoop.rt.roundDone,
					value55.rounds
				)
				setActionStatus(
					string.format(
						"Loop infinite: Round %d/%d (%s)",
						autoLoop.rt.roundDone,
						value55.rounds,
						tostring(value181 or "ok")
					)
				)
				autoLoop.notifyUI()
			end
			return
		end
		autoLoop.rt.inFlight = nil
		if value55.mode == "story" and not value56 then
			local stepIdx = inFlight.stepIdx
			local value552 = value55
			local value57 = (value181 == "storydefeat")
			autoLoop.rt.storyTransitioningUntil = os.clock() + 3.0
			setActionStatus(
				string.format(
					"Loop story: Round %d/%d (%s)",
					autoLoop.rt.roundDone,
					value55.rounds,
					tostring(value181 or "ok")
				)
			)
			autoLoop.notifyUI()
			task.spawn(function()
				task.wait(0.25)
				if not isRunning() or not config.AutoLoopEnabled then
					autoLoop.rt.storyTransitioningUntil = 0
					return
				end
				local normalizeQueueResult2 = autoLoop.normalizeQueue()
				if autoLoop.rt.stepIdx ~= stepIdx or normalizeQueueResult2[stepIdx] ~= value552 then
					autoLoop.rt.storyTransitioningUntil = 0
					return
				end
				local resolveStoryTargetResult, value182, value183 =
					autoLoop.resolveStoryTarget(value552.params, getPlayerData())
				local value58 = (value183 == "Push Highest Unlocked" and not value57) and "next" or "retry"
				local invokeRemoteResult12, record25 = invokeRemote("Story", value58)
				do
					if invokeRemoteResult12 and type(record25) == "table" and record25.ok then
						runtime.activeSpecialEnded = nil
						autoLoop.rt.storyTransitioningUntil = 0
						autoLoop.rt.inFlight = {
							stepIdx = stepIdx,
							mode = "story",
							startedAt = os.clock(),
							sawInMode = true,
							infLastWave = 0,
						}
						autoLoop.rt.statusText = string.format(
							"Step %d/%d: %s [Round %d/%d]",
							stepIdx,
							#normalizeQueueResult2,
							value552.label,
							autoLoop.rt.roundDone + 1,
							value552.rounds
						)
						autoLoop.notifyUI()
						return
					end
					invokeRemote("Story", "leave")
					runtime.activeSpecialEnded = nil
					autoLoop.rt.storyTransitioningUntil = 0
					autoLoop.rt.leavingUntil = os.clock() + 0.6
				end
			end)
			return
		end
		if value55.mode == "story" or value55.mode == "speedrun" then
			local value562 = value56 and config.AutoLoopAutoLeaveStory or (value55.mode == "speedrun")
			if value562 then
				autoLoop.rt.leavingUntil = os.clock() + 1.4
				local mode = value55.mode
				task.spawn(function()
					task.wait(0.15)
					autoLoop.cleanupModeExit(mode, value562)
					autoLoop.rt.leavingUntil = 0
				end)
			end
		else
			autoLoop.rt.leavingUntil = os.clock() + 1.5
			local mode2 = value55.mode
			task.spawn(function()
				task.wait(0.15)
				autoLoop.cleanupModeExit(mode2, true)
				autoLoop.rt.leavingUntil = 0
			end)
		end
		if value56 then
			autoLoop.rt.storyOwnedStep = nil
			autoLoop.advanceStep("Loop Done: " .. value55.mode .. " (" .. value55.rounds .. "x)")
		else
			setActionStatus(
				string.format(
					"Loop %s: Round %d/%d (%s)",
					value55.mode,
					autoLoop.rt.roundDone,
					value55.rounds,
					tostring(value181 or "ok")
				)
			)
			autoLoop.notifyUI()
		end
	end
end
autoLoop.onBattleEvent = function(value184, record26)
	if value184 == "state" and type(record26) == "table" then
		if type(record26.gboss) == "table" then
			runtime.inWorldBoss = (record26.gboss.world == true)
		else
			runtime.inWorldBoss = false
		end
		if
			record26.dg
			or record26.story
			or record26.raid
			or record26.arena
			or record26.erush
			or record26.gboss
			or (record26.rush and record26.state == "fight")
		then
			runtime.activeSpecialEnded = nil
		end
		if record26.state == "rushchoice" then
			local autoBossRushContinue = config.AutoBossRushContinue
				or (config.AutoLoopEnabled and autoLoop.rt.inFlight and autoLoop.rt.inFlight.mode == "bossrush")
			if autoBossRushContinue and (os.clock() - (autoLoop.rt.lastRushChoiceAt or 0)) >= 0.8 then
				autoLoop.rt.lastRushChoiceAt = os.clock()
				task.delay(0.2, function()
					if isRunning() then
						invokeRemote("Rush", "continue")
						setActionStatus("Boss Rush: Auto Continued!")
					end
				end)
			end
		end
	elseif
		value184 == "worldboss"
		and type(record26) == "table"
		and (record26.fell or record26.left or record26.paid)
	then
		runtime.inWorldBoss = false
	elseif
		value184 == "dgend"
		or value184 == "storyend"
		or value184 == "speedrun"
		or value184 == "raidend"
		or value184 == "rushend"
		or value184 == "erushend"
		or value184 == "arenaend"
		or value184 == "gbossend"
	then
		runtime.activeSpecialEnded = value184
	end
	if not config.AutoLoopEnabled or not autoLoop.rt.inFlight then
		return
	end
	local inFlight2 = autoLoop.rt.inFlight
	local mode3 = inFlight2.mode
	if value184 == "cleared" and mode3 == "infinite" then
		local startedAt8 = os.clock()
		if (startedAt8 - (inFlight2.lastClearAt or 0)) >= 0.15 then
			local value59 = (type(record26) == "table" and (tonumber(record26.wave) or tonumber(record26.w)))
				or tonumber(getPlayerData().wave)
				or 0
			inFlight2.lastClearAt = startedAt8
			inFlight2.infLastWave = value59
			autoLoop.markRoundFinished("cleared W" .. value59)
		end
	elseif value184 == "dgend" and mode3 == "dungeon" then
		autoLoop.markRoundFinished("dgend")
	elseif value184 == "storyend" and mode3 == "story" then
		local value60 = (type(record26) == "table" and record26.win == false)
		autoLoop.markRoundFinished(value60 and "storydefeat" or "storyend")
	elseif value184 == "storyend" and mode3 == "speedrun" then
		local value61 = (type(record26) == "table" and type(record26.run) == "table") and record26.run or nil
		local value62 = (type(record26) == "table" and tonumber(record26.stage)) or 0
		local value63 = (type(record26) == "table" and (record26.failed or record26.win == false))
			or (value61 and value61.failed)
		local value64 = (type(record26) == "table" and record26.done)
			or (value61 and (value61.done or (value61.idx and value61.of and value61.idx >= value61.of)))
			or (value62 > 0 and inFlight2.speedEndStage and value62 >= inFlight2.speedEndStage)
		if value63 then
			autoLoop.markRoundFinished("speedrun failed")
		elseif value64 then
			autoLoop.markRoundFinished("speedrun complete")
		else
			inFlight2.startedAt = os.clock()
			local inFlight22 = inFlight2
			task.delay(0.25, function()
				if
					isRunning()
					and config.AutoLoopEnabled
					and autoLoop.rt.inFlight == inFlight22
					and not inFlight22.finishing
				then
					inFlight22.startedAt = os.clock()
					local invokeRemoteResult13, record27 = invokeRemote("Story", "next")
					if not (invokeRemoteResult13 and type(record27) == "table" and record27.ok) then
						autoLoop.markRoundFinished("speedrun stalled")
					end
				end
			end)
		end
	elseif value184 == "speedrun" and mode3 == "speedrun" then
		autoLoop.markRoundFinished("speedrun")
	elseif value184 == "raidend" and mode3 == "raid" then
		autoLoop.markRoundFinished("raidend")
	elseif value184 == "rushend" and mode3 == "bossrush" then
		autoLoop.markRoundFinished("rushend")
	elseif value184 == "erushend" and mode3 == "elemrush" then
		autoLoop.markRoundFinished("erushend")
	elseif value184 == "arenaend" and mode3 == "arena" then
		autoLoop.markRoundFinished("arenaend")
	elseif value184 == "gbossend" and mode3 == "guildboss" then
		autoLoop.markRoundFinished("gbossend")
	elseif
		(value184 == "gbossend" and mode3 == "worldboss")
		or (
			value184 == "worldboss"
			and mode3 == "worldboss"
			and type(record26) == "table"
			and (record26.fell or record26.left or record26.paid)
		)
	then
		runtime.inWorldBoss = false
		autoLoop.markRoundFinished("worldboss")
	end
end
autoLoop.tryLaunchStep = function(record28, record29)
	local params = record28.params or {}
	local mode4 = record28.mode
	if mode4 == "infinite" then
		return "launched", { infLastWave = tonumber(record29.wave) or 0, isInfinite = true }
	elseif mode4 == "dungeon" then
		local enabled3 = false
		local text19 = "Dungeon blocked"
		if (params.enterMode or config.LoopDungeonEnterMode) == "Join Open Party -> Else Solo" then
			local invokeRemoteResult14, record30 = invokeRemote("Dungeon", "open")
			if
				invokeRemoteResult14
				and type(record30) == "table"
				and type(record30.list) == "table"
				and record30.list[1]
				and record30.list[1].id
			then
				local invokeRemoteResult15, record31 = invokeRemote("Dungeon", "join", record30.list[1].id)
				if invokeRemoteResult15 and type(record31) == "table" and record31.ok then
					enabled3 = true
				end
			end
		end
		if not enabled3 then
			local invokeRemoteResult16, record32 = invokeRemote("Dungeon", "solo")
			if invokeRemoteResult16 and type(record32) == "table" and record32.ok then
				enabled3 = true
			elseif invokeRemoteResult16 and type(record32) == "table" and record32.msg then
				text19 = record32.msg
			end
		end
		return enabled3 and "launched" or "unavailable", text19
	elseif mode4 == "story" then
		if not modules.Story then
			return "unavailable", "Story module missing"
		end
		local resolveStoryTargetResult2, value185 = autoLoop.resolveStoryTarget(params, record29)
		local invokeRemoteResult17, record33 = invokeRemote("Story", "start", resolveStoryTargetResult2, value185)
		if invokeRemoteResult17 and type(record33) == "table" and record33.ok then
			return "launched", "Story S" .. resolveStoryTargetResult2
		end
		return "unavailable", (invokeRemoteResult17 and type(record33) == "table" and record33.msg) or "Story blocked"
	elseif mode4 == "speedrun" then
		local value65 = options.storyChapterByLabel[params.chapter or config.LoopStoryChapter] or 1
		local value66 = options.storyDiffByName[params.difficulty or config.LoopStoryDifficulty] or 1
		local story2 = (modules.Story and modules.Story.PerChapter) or 5
		local invokeRemoteResult18, record34 = invokeRemote("Story", "run", (value65 - 1) * story2 + 1, value66)
		if invokeRemoteResult18 and type(record34) == "table" and record34.ok then
			return "launched", { speedEndStage = value65 * story2 }
		end
		return "unavailable",
			(invokeRemoteResult18 and type(record34) == "table" and record34.msg) or "SpeedRun blocked"
	elseif mode4 == "raid" then
		local enabled4 = false
		if (params.enterMode or config.LoopRaidEnterMode) == "Join Open Party -> Else Solo" then
			local invokeRemoteResult19, record35 = invokeRemote("Raid", "list")
			local invokeRemoteResult192 = invokeRemoteResult19
					and type(record35) == "table"
					and (record35.parties or record35.list)
				or nil
			if type(invokeRemoteResult192) == "table" and invokeRemoteResult192[1] and invokeRemoteResult192[1].id then
				local invokeRemoteResult20, record36 = invokeRemote("Raid", "join", invokeRemoteResult192[1].id)
				if invokeRemoteResult20 and type(record36) == "table" and record36.ok then
					enabled4 = true
				end
			end
		end
		if not enabled4 then
			local value67 = options.raidBossByLabel[params.boss or config.LoopRaidBoss] or "raid_gun"
			local value68 = options.raidDiffIdByName[params.difficulty or config.LoopRaidDifficulty] or 1
			local invokeRemoteResult21, record37 = invokeRemote("Raid", "create", value68, value67)
			if not (invokeRemoteResult21 and type(record37) == "table" and record37.ok) then
				invokeRemote("Raid", "leave")
				task.wait(0.2)
				invokeRemoteResult21, record37 = invokeRemote("Raid", "create", value68, value67)
			end
			if invokeRemoteResult21 and type(record37) == "table" and record37.ok then
				invokeRemote("Raid", "start")
				enabled4 = true
			end
		end
		return enabled4 and "launched" or "unavailable", "Raid"
	elseif mode4 == "bossrush" then
		if modules.BossRush and type(modules.BossRush.RestLeft) == "function" then
			local restLeftResult = modules.BossRush.RestLeft(record29.rushClearAt, record29.now or os.time())
			if restLeftResult > 0 then
				return "unavailable", "Cooldown " .. math.ceil(restLeftResult) .. "s"
			end
		end
		local invokeRemoteResult22, record38 = invokeRemote("Rush", "start", "bijuu")
		if invokeRemoteResult22 and type(record38) == "table" and record38.ok then
			return "launched", "Boss Rush"
		end
		return "unavailable", "Boss Rush blocked"
	elseif mode4 == "elemrush" then
		local value69 = options.elemBossByLabel[params.boss or config.LoopElemRushBoss] or "er_puck"
		if modules.ElemRush then
			local day = record29.day or math.floor(os.time() / 86400)
			local value70 = (type(modules.ElemRush.WinsLeft) == "function")
					and modules.ElemRush.WinsLeft(record29, value69, day)
				or 0
			local pets5 = (modules.Pets and type(modules.Pets.Eggs) == "function")
					and modules.Pets.Eggs(record29, "ekey")
				or (tonumber(record29.elemKeys) or 0)
			if value70 <= 0 and pets5 <= 0 then
				return "unavailable", "No wins/keys"
			end
		end
		if
			(params.autoElemTeam or config.AutoLoopElemTeam)
			and modules.ElemRush
			and modules.ElemRush.Bosses
			and modules.ElemRush.Bosses[value69]
		then
			local weak = modules.ElemRush.Bosses[value69].weak
			if weak and modules.Elements and type(modules.Elements.Of) == "function" then
				local entries46 = {}
				for index56 in pairs(record29.owned or {}) do
					if modules.Elements.Of(index56) == weak then
						table.insert(entries46, { key = index56, power = automation.getUnitPower(record29, index56) })
					end
				end
				table.sort(entries46, function(record39, record40)
					return record39.power > record40.power
				end)
				if #entries46 > 0 then
					autoLoop.rt.savedElemTeam = type(record29.team) == "table" and { table.unpack(record29.team) }
						or nil
					local defs6 = (modules.Defs and modules.Defs.TeamSize) or 4
					local entries47 = {}
					for index57 = 1, math.min(defs6, #entries46) do
						table.insert(entries47, entries46[index57].key)
					end
					fireRemote("SetTeam", entries47)
					task.wait(0.15)
				end
			end
		end
		local invokeRemoteResult23, record41 = invokeRemote("Elem", "start", value69)
		if invokeRemoteResult23 and type(record41) == "table" and record41.ok then
			return "launched", value69
		end
		autoLoop.restoreElemTeamIfSaved()
		return "unavailable", "Elem Rush blocked"
	elseif mode4 == "arena" then
		local day2 = record29.day or math.floor(os.time() / 86400)
		if autoLoop.rt.arenaFoughtDay ~= day2 then
			autoLoop.rt.arenaFoughtDay = day2
			autoLoop.rt.arenaFoughtIds = {}
		end
		local invokeRemoteResult24, record42 = invokeRemote("Arena", "find")
		if
			invokeRemoteResult24
			and type(record42) == "table"
			and record42.ok
			and (tonumber(record42.left) or 0) > 0
			and type(record42.list) == "table"
			and #record42.list > 0
		then
			local value71, value72 = nil, record42.list[1]
			for index58, listEntry2 in ipairs(record42.list) do
				if (tonumber(listEntry2.power) or 9e15) < (tonumber(value72.power) or 9e15) then
					value72 = listEntry2
				end
				local text20 = tostring(listEntry2.userId)
				local value73 = autoLoop.rt.arenaFoughtIds[text20]
					or listEntry2.beaten
					or listEntry2.fought
					or listEntry2.done
				if not value73 then
					if not value71 or (tonumber(listEntry2.power) or 9e15) < (tonumber(value71.power) or 9e15) then
						value71 = listEntry2
					end
				end
			end
			local value712 = value71 or value72
			if value712 and value712.userId then
				local invokeRemoteResult25, record43 = invokeRemote("Arena", "fight", value712.userId)
				if invokeRemoteResult25 and type(record43) == "table" and record43.ok then
					autoLoop.rt.arenaFoughtIds[tostring(value712.userId)] = true
					return "launched", tostring(value712.name or value712.userId)
				end
			end
		end
		return "unavailable",
			(invokeRemoteResult24 and type(record42) == "table" and record42.msg) or "Arena unavailable"
	elseif mode4 == "guildboss" then
		if type(record29.guild) ~= "string" or record29.guild == "" then
			return "unavailable", "No Guild"
		end
		invokeRemote("Guild", "bossclaim")
		local invokeRemoteResult26, record44 = invokeRemote("Guild", "bossstart")
		if invokeRemoteResult26 and type(record44) == "table" and record44.ok then
			return "launched", "Guild Boss"
		end
		return "unavailable",
			(invokeRemoteResult26 and type(record44) == "table" and record44.msg) or "Guild Boss cooldown"
	elseif mode4 == "worldboss" then
		local invokeRemoteResult27, record45 = invokeRemote("WorldBoss", "view")
		if invokeRemoteResult27 and type(record45) == "table" and record45.ok then
			runtime.wbCached = record45
			if record45.up and not record45.dead then
				local invokeRemoteResult28, record46 = invokeRemote("WorldBoss", "fight")
				if invokeRemoteResult28 and type(record46) == "table" and record46.ok then
					runtime.inWorldBoss = true
					return "launched", "World Boss"
				end
			end
		end
		return "unavailable", "World Boss not live"
	end
	return "unavailable", "Unknown mode"
end
autoLoop.tick = function(record47, value186, value187)
	local normalizeQueueResult3 = autoLoop.normalizeQueue()
	local startedAt9 = os.clock()
	if #normalizeQueueResult3 == 0 then
		autoLoop.rt.statusText = "Queue Empty — Add modes below!"
		if not autoLoop.rt.emptyNotified then
			autoLoop.rt.emptyNotified = true
			Window._Notify(
				"🔁 Auto Loop",
				"คิวว่างอยู่! กด ➕ Add Mode To Loop Queue หรือเลือก Preset ก่อนเปิดใช้งาน",
				4
			)
		end
		return
	end
	local clampResult2 = math.clamp(autoLoop.rt.stepIdx, 1, #normalizeQueueResult3)
	autoLoop.rt.stepIdx = clampResult2
	local value74 = normalizeQueueResult3[clampResult2]
	do
		if not value186 then
			if runtime.activeSpecialEnded then
				runtime.activeSpecialEnded = nil
			end
			if (autoLoop.rt.leavingUntil or 0) > startedAt9 and not autoLoop.rt.savedElemTeam then
				autoLoop.rt.leavingUntil = 0
			end
		end
		if (autoLoop.rt.storyTransitioningUntil or 0) > startedAt9 then
			autoLoop.rt.statusText =
				string.format("Step %d/%d: %s (Next stage...)", clampResult2, #normalizeQueueResult3, value74.label)
			return
		end
		if (autoLoop.rt.leavingUntil or 0) > startedAt9 then
			autoLoop.rt.statusText = string.format("Cleaning up mode (%s)...", tostring(value187 or value74.mode))
			return
		end
		if autoLoop.rt.inFlight then
			local inFlight3 = autoLoop.rt.inFlight
			if inFlight3.mode == "infinite" then
				if value186 then
					autoLoop.rt.statusText = string.format("Paused Infinite (%s active)", tostring(value187))
					return
				end
				local wave3 = tonumber(record47.wave) or 0
				if wave3 > (inFlight3.infLastWave or 0) and (startedAt9 - (inFlight3.lastClearAt or 0)) >= 0.8 then
					inFlight3.lastClearAt = startedAt9
					inFlight3.infLastWave = wave3
					autoLoop.markRoundFinished("wave " .. wave3)
				else
					autoLoop.rt.statusText = string.format(
						"Step %d/%d: Infinite Wave (%d/%d)",
						clampResult2,
						#normalizeQueueResult3,
						autoLoop.rt.roundDone,
						value74.rounds
					)
				end
				return
			end
			if value186 then
				inFlight3.sawInMode = true
				inFlight3.exitSeenAt = nil
				if
					inFlight3.mode == "speedrun"
					and inFlight3.sawDoneStoryEnd
					and (startedAt9 - inFlight3.sawDoneStoryEnd) >= 1.2
				then
					autoLoop.markRoundFinished("speedrun done")
					return
				end
				autoLoop.rt.statusText = string.format(
					"Step %d/%d: %s [Round %d/%d]",
					clampResult2,
					#normalizeQueueResult3,
					value74.label,
					autoLoop.rt.roundDone + 1,
					value74.rounds
				)
				return
			end
			if inFlight3.sawInMode then
				inFlight3.exitSeenAt = inFlight3.exitSeenAt or startedAt9
				if (startedAt9 - inFlight3.exitSeenAt) >= 0.6 then
					autoLoop.markRoundFinished("mode exit")
				end
				return
			end
			local value75 = (inFlight3.mode == "worldboss") and 120.0 or 18.0
			if (startedAt9 - inFlight3.startedAt) >= value75 then
				if inFlight3.mode == "worldboss" then
					local invokeRemoteResult29, record48 = invokeRemote("WorldBoss", "view")
					if invokeRemoteResult29 and type(record48) == "table" and record48.ok then
						runtime.wbCached = record48
						if record48.dead or not record48.up then
							runtime.inWorldBoss = false
							autoLoop.markRoundFinished("wb ended")
							return
						end
					end
					runtime.inWorldBoss = false
				end
				autoLoop.markRoundFinished("timeout fallback")
				return
			end
			autoLoop.rt.statusText =
				string.format("Starting %s... (%ds)", value74.label, math.floor(startedAt9 - inFlight3.startedAt))
			return
		end
	end
	do
		if value186 then
			if runtime.activeSpecialEnded then
				local entries48 = {
					Dungeon = "dungeon",
					Story = "story",
					SpeedRun = "speedrun",
					Raid = "raid",
					["Boss Rush"] = "bossrush",
					["Elem Rush"] = "elemrush",
					Arena = "arena",
					["Guild Boss"] = "guildboss",
					["World Boss"] = "worldboss",
				}
				local value76 = entries48[value187]
				if value76 then
					autoLoop.rt.leavingUntil = startedAt9 + 1.2
					autoLoop.rt.statusText = "Closing finished modal (" .. tostring(value187) .. ")..."
					task.spawn(function()
						autoLoop.cleanupModeExit(value76, true)
					end)
					return
				end
			end
			if
				config.AutoLoopAutoLeaveStory
				and value187 == "Story"
				and value74.mode ~= "story"
				and value74.mode ~= "speedrun"
			then
				autoLoop.rt.leavingUntil = startedAt9 + 1.0
				invokeRemote("Story", "leave")
				task.wait(0.3)
				return
			end
			autoLoop.rt.statusText = "Waiting current mode (" .. tostring(value187) .. ") to finish..."
			return
		end
		if (startedAt9 - autoLoop.rt.lastLaunchAt) < 1.2 then
			return
		end
		if
			autoLoop.rt.lastCycleScanAt > 0
			and (startedAt9 - autoLoop.rt.lastCycleScanAt) < 2.0
			and autoLoop.rt.stepIdx == 1
			and autoLoop.rt.roundDone == 0
		then
			autoLoop.rt.statusText = string.format("Cooldown pause before Cycle #%d...", autoLoop.rt.cycleCount + 1)
			return
		end
		autoLoop.rt.lastLaunchAt = startedAt9
	end
	local tryLaunchStepResult, record49 = autoLoop.tryLaunchStep(value74, record47)
	if tryLaunchStepResult == "launched" then
		runtime.activeSpecialEnded = nil
		if value74.mode == "story" then
			autoLoop.rt.storyOwnedStep = clampResult2
		end
		autoLoop.rt.inFlight = {
			stepIdx = clampResult2,
			mode = value74.mode,
			startedAt = startedAt9,
			sawInMode = false,
			lastClearAt = 0,
			infLastWave = type(record49) == "table" and record49.infLastWave or 0,
			speedEndStage = type(record49) == "table" and record49.speedEndStage or nil,
		}
		autoLoop.rt.statusText = string.format(
			"Step %d/%d: %s [Round %d/%d]",
			clampResult2,
			#normalizeQueueResult3,
			value74.label,
			autoLoop.rt.roundDone + 1,
			value74.rounds
		)
		setActionStatus(
			string.format(
				"Loop %d/%d: %s (%d/%d)",
				clampResult2,
				#normalizeQueueResult3,
				value74.mode,
				autoLoop.rt.roundDone + 1,
				value74.rounds
			)
		)
		autoLoop.notifyUI()
		task.wait(0.8)
	else
		if config.AutoLoopSkipUnavailable then
			autoLoop.rt.statusText = string.format("Skipped %s (%s)", value74.mode, tostring(record49))
			autoLoop.advanceStep("Loop Skipped " .. value74.mode .. ": " .. tostring(record49))
		else
			autoLoop.rt.statusText = string.format("Waiting %s (%s)", value74.mode, tostring(record49))
			autoLoop.notifyUI()
		end
	end
end
autoLoop.formatStatusText = function()
	local normalizeQueueResult4 = autoLoop.normalizeQueue()
	local rt = autoLoop.rt
	local autoLoopEnabled2 = config.AutoLoopEnabled and ("🟢 RUNNING — " .. tostring(rt.statusText))
		or "🔴 STOPPED (Standalone Mode Control Active)"
	local entries50 = {
		"⚡ Status: " .. autoLoopEnabled2,
		string.format(
			"🔁 Cycles Completed: %d  |  📌 Current Queue Step: %d/%d  |  Round: %d",
			rt.cycleCount,
			math.min(rt.stepIdx, math.max(1, #normalizeQueueResult4)),
			#normalizeQueueResult4,
			rt.roundDone
		),
	}
	if #normalizeQueueResult4 == 0 then
		table.insert(
			entries50,
			"📋 Queue: (ยังว่าง — เลือกโหมด & จำนวนรอบด้านล่าง แล้วกด ➕ Add Mode)"
		)
	else
		table.insert(entries50, "📋 Queue Schedule:")
		for index59, normalizeQueueResult4Entry in ipairs(normalizeQueueResult4) do
			local value77 = (index59 == rt.stepIdx and config.AutoLoopEnabled) and "▶️ " or "   "
			local value78 = (index59 == rt.stepIdx and config.AutoLoopEnabled)
					and string.format(" [%d/%d]", rt.roundDone, normalizeQueueResult4Entry.rounds)
				or ""
			local value79 = (normalizeQueueResult4Entry.detail ~= "")
					and (" (" .. normalizeQueueResult4Entry.detail .. ")")
				or ""
			table.insert(
				entries50,
				string.format(
					"%s%d. %s — %d รอบ%s%s",
					value77,
					index59,
					normalizeQueueResult4Entry.label,
					normalizeQueueResult4Entry.rounds,
					value79,
					value78
				)
			)
		end
	end
	return table.concat(entries50, "\n")
end
local mainWindow = nil
do
	if isfile and readfile and isfile("WindUI_cache.lua") then
		local success23, result22 = pcall(readfile, "WindUI_cache.lua")
		if success23 and type(result22) == "string" and #result22 > 100000 then
			local success24, result23 = pcall(function()
				return loadstring(result22)()
			end)
			if success24 and result23 then
				mainWindow = result23
			end
		end
	end
	if not mainWindow then
		local entries51 = {
			"https://raw.githubusercontent.com/Footagesus/WindUI/main/dist/main.lua",
			"https://github.com/Footagesus/WindUI/releases/latest/download/main.lua",
			"https://tree-hub.vercel.app/api/ui/main",
		}
		for index60, entries51Entry in ipairs(entries51) do
			local success25, result24 = pcall(function()
				return game:HttpGet(entries51Entry)
			end)
			if success25 and type(result24) == "string" and #result24 > 10000 then
				local success26, result25 = pcall(function()
					return loadstring(result24)()
				end)
				if success26 and result25 then
					mainWindow = result25
					if #result24 > 100000 and writefile then
						pcall(writefile, "WindUI_cache.lua", result24)
					end
					break
				end
			end
		end
	end
end
if not mainWindow then
	warn("[Song Hub] Failed to load WindUI!")
	return
end

-- ======================================================================
-- Themes and animated background
-- ======================================================================
local uiThemes = {
	["🌌 Aurora Borealis (แสงเหนือออโรร่า)"] = {
		Id = "APL_AuroraBorealis",
		Effect = "AuroraFlow",
		Accent = "#132A38",
		Background = "#0A101D",
		Dialog = "#0F172A",
		Outline = "#5EEAD4",
		Text = "#F1F5F9",
		Placeholder = "#94A3B8",
		Button = "#1E3A5F",
		Icon = "#7DD3FC",
		Toggle = "#2DD4BF",
		Slider = "#38BDF8",
		SliderIcon = "#BAE6FD",
		Checkbox = "#2DD4BF",
		Primary = "#5EEAD4",
		ElementBackground = "#152238",
		PanelBackground = "#0E1729",
		LabelBackground = "#0B1322",
		Grad1 = Color3.fromHex("#090F1C"),
		Grad2 = Color3.fromHex("#112236"),
		Grad3 = Color3.fromHex("#151932"),
		Orb1 = Color3.fromHex("#5EEAD4"),
		Orb2 = Color3.fromHex("#7DD3FC"),
		Orb3 = Color3.fromHex("#C4B5FD"),
		Orb4 = Color3.fromHex("#F9A8D4"),
		Particle1 = Color3.fromHex("#99F6E4"),
		Particle2 = Color3.fromHex("#BAE6FD"),
	},
	["🌸 Sakura Twilight (ซากุระยามสนธยา)"] = {
		Id = "APL_SakuraTwilight",
		Effect = "SakuraPetals",
		Accent = "#2D1630",
		Background = "#110B1A",
		Dialog = "#191026",
		Outline = "#F9A8D4",
		Text = "#FDF2F8",
		Placeholder = "#D8B4FE",
		Button = "#3B1D4A",
		Icon = "#F472B6",
		Toggle = "#EC4899",
		Slider = "#C084FC",
		SliderIcon = "#FBCFE8",
		Checkbox = "#F472B6",
		Primary = "#F9A8D4",
		ElementBackground = "#211533",
		PanelBackground = "#160E24",
		LabelBackground = "#120A1E",
		Grad1 = Color3.fromHex("#110A19"),
		Grad2 = Color3.fromHex("#231332"),
		Grad3 = Color3.fromHex("#19112E"),
		Orb1 = Color3.fromHex("#F9A8D4"),
		Orb2 = Color3.fromHex("#C4B5FD"),
		Orb3 = Color3.fromHex("#FDBA74"),
		Orb4 = Color3.fromHex("#A5B4FC"),
		Particle1 = Color3.fromHex("#FBCFE8"),
		Particle2 = Color3.fromHex("#DDD6FE"),
	},
	["🌊 Ocean Serenity (มหาสมุทรครามสบายตา)"] = {
		Id = "APL_OceanSerenity",
		Effect = "OceanBubbles",
		Accent = "#0F293D",
		Background = "#07121C",
		Dialog = "#0C1D2C",
		Outline = "#67E8F9",
		Text = "#F0F9FF",
		Placeholder = "#7DD3FC",
		Button = "#163B56",
		Icon = "#38BDF8",
		Toggle = "#06B6D4",
		Slider = "#38BDF8",
		SliderIcon = "#CFFAFE",
		Checkbox = "#22D3EE",
		Primary = "#67E8F9",
		ElementBackground = "#112638",
		PanelBackground = "#0A1926",
		LabelBackground = "#081420",
		Grad1 = Color3.fromHex("#061019"),
		Grad2 = Color3.fromHex("#0E2538"),
		Grad3 = Color3.fromHex("#0B1D30"),
		Orb1 = Color3.fromHex("#67E8F9"),
		Orb2 = Color3.fromHex("#6EE7B7"),
		Orb3 = Color3.fromHex("#818CF8"),
		Orb4 = Color3.fromHex("#7DD3FC"),
		Particle1 = Color3.fromHex("#A5F3FC"),
		Particle2 = Color3.fromHex("#A7F3D0"),
	},
	["🍃 Matcha Zen (มัทฉะเซนธรรมชาติ)"] = {
		Id = "APL_MatchaZen",
		Effect = "StarlightFirefly",
		Accent = "#142E24",
		Background = "#09130F",
		Dialog = "#0E1F18",
		Outline = "#6EE7B7",
		Text = "#F0FDF4",
		Placeholder = "#86EFAC",
		Button = "#1B3D2F",
		Icon = "#34D399",
		Toggle = "#10B981",
		Slider = "#34D399",
		SliderIcon = "#D1FAE5",
		Checkbox = "#10B981",
		Primary = "#6EE7B7",
		ElementBackground = "#132820",
		PanelBackground = "#0C1A15",
		LabelBackground = "#091410",
		Grad1 = Color3.fromHex("#08110E"),
		Grad2 = Color3.fromHex("#12261E"),
		Grad3 = Color3.fromHex("#0F201D"),
		Orb1 = Color3.fromHex("#6EE7B7"),
		Orb2 = Color3.fromHex("#A7F3D0"),
		Orb3 = Color3.fromHex("#FDE68A"),
		Orb4 = Color3.fromHex("#5EEAD4"),
		Particle1 = Color3.fromHex("#A7F3D0"),
		Particle2 = Color3.fromHex("#FEF08A"),
	},
	["🌙 Velvet Amethyst (อเมทิสต์มิดไนท์)"] = {
		Id = "APL_VelvetAmethyst",
		Effect = "StarlightFirefly",
		Accent = "#22183B",
		Background = "#0D0A1A",
		Dialog = "#141029",
		Outline = "#C4B5FD",
		Text = "#EEF2FF",
		Placeholder = "#A5B4FC",
		Button = "#2E2152",
		Icon = "#A78BFA",
		Toggle = "#8B5CF6",
		Slider = "#818CF8",
		SliderIcon = "#E0E7FF",
		Checkbox = "#8B5CF6",
		Primary = "#C4B5FD",
		ElementBackground = "#1A1433",
		PanelBackground = "#120E24",
		LabelBackground = "#0E0B1D",
		Grad1 = Color3.fromHex("#0C0918"),
		Grad2 = Color3.fromHex("#1B1435"),
		Grad3 = Color3.fromHex("#131730"),
		Orb1 = Color3.fromHex("#C4B5FD"),
		Orb2 = Color3.fromHex("#818CF8"),
		Orb3 = Color3.fromHex("#F0ABFC"),
		Orb4 = Color3.fromHex("#7DD3FC"),
		Particle1 = Color3.fromHex("#DDD6FE"),
		Particle2 = Color3.fromHex("#C7D2FE"),
	},
}
local entries52 = {
	"🌌 Aurora Borealis (แสงเหนือออโรร่า)",
	"🌸 Sakura Twilight (ซากุระยามสนธยา)",
	"🌊 Ocean Serenity (มหาสมุทรครามสบายตา)",
	"🍃 Matcha Zen (มัทฉะเซนธรรมชาติ)",
	"🌙 Velvet Amethyst (อเมทิสต์มิดไนท์)",
}
local animationStyleByLabel = {
	["Auto (ตามธีมอัตโนมัติ)"] = "Auto",
	["🌌 Aurora Flow (แสงเหนือไหลนุ่มๆ)"] = "AuroraFlow",
	["🌸 Sakura Petals (กลีบซากุระลอยช้าๆ)"] = "SakuraPetals",
	["✨ Starlight Firefly (ละอองดาวหิ่งห้อย)"] = "StarlightFirefly",
	["🌊 Ocean Bubbles (ฟองอากาศใต้น้ำ)"] = "OceanBubbles",
	["🧘 Minimal Glow Only (เฉพาะแสงออร่า ไม่เอาละออง)"] = "MinimalGlow",
}
local entries53 = {
	"Auto (ตามธีมอัตโนมัติ)",
	"🌌 Aurora Flow (แสงเหนือไหลนุ่มๆ)",
	"🌸 Sakura Petals (กลีบซากุระลอยช้าๆ)",
	"✨ Starlight Firefly (ละอองดาวหิ่งห้อย)",
	"🌊 Ocean Bubbles (ฟองอากาศใต้น้ำ)",
	"🧘 Minimal Glow Only (เฉพาะแสงออร่า ไม่เอาละออง)",
}
pcall(function()
	if typeof(mainWindow.AddTheme) == "function" then
		for index61, uiTheme in pairs(uiThemes) do
			mainWindow:AddTheme({
				Name = uiTheme.Id,
				Accent = Color3.fromHex(uiTheme.Accent),
				Background = Color3.fromHex(uiTheme.Background),
				Dialog = Color3.fromHex(uiTheme.Dialog),
				Outline = Color3.fromHex(uiTheme.Outline),
				Text = Color3.fromHex(uiTheme.Text),
				Placeholder = Color3.fromHex(uiTheme.Placeholder),
				Button = Color3.fromHex(uiTheme.Button),
				Icon = Color3.fromHex(uiTheme.Icon),
				Toggle = Color3.fromHex(uiTheme.Toggle),
				Slider = Color3.fromHex(uiTheme.Slider),
				SliderIcon = Color3.fromHex(uiTheme.SliderIcon),
				Checkbox = Color3.fromHex(uiTheme.Checkbox),
				Primary = Color3.fromHex(uiTheme.Primary),
				ElementBackground = Color3.fromHex(uiTheme.ElementBackground),
				ElementBackgroundTransparency = 0.16,
				PanelBackground = Color3.fromHex(uiTheme.PanelBackground),
				PanelBackgroundTransparency = 0.85,
				LabelBackground = Color3.fromHex(uiTheme.LabelBackground),
				LabelBackgroundTransparency = 0.72,
			})
		end
	end
end)
local themes = (mainWindow.Themes and mainWindow.Themes.APL_AuroraBorealis) and "APL_AuroraBorealis" or "Dark"
do
	if config.UITheme and uiThemes[config.UITheme] then
		local id = uiThemes[config.UITheme].Id
		if mainWindow.Themes and mainWindow.Themes[id] then
			themes = id
		end
	end
	profileManager.toggleKeyEnum, profileManager.toggleKeyName = profileManager.resolveKeyCode(config.UIToggleKey)
	config.UIToggleKey = profileManager.toggleKeyName
end

-- ======================================================================
-- UI framework and window setup
-- ======================================================================
local uiLibrary = mainWindow:CreateWindow({
	Title = "Song Hub  •  Anime Pixel Legends",
	Icon = "swords",
	Author = "Aurora Eye-Care Edition",
	Folder = profileManager.ROOT_FOLDER,
	Size = UDim2.fromOffset(660, 470),
	SideBarWidth = 190,
	Transparent = true,
	Theme = themes,
	ToggleKey = profileManager.toggleKeyEnum,
	OpenButton = {
		Title = "⚔️ Song Hub | Pixel Legends",
		Icon = "swords",
		CornerRadius = UDim.new(0, 14),
		StrokeThickness = 2,
		Color = ColorSequence.new(Color3.fromHex("#5EEAD4"), Color3.fromHex("#818CF8")),
		Enabled = true,
		Draggable = true,
	},
})
do
	runtime.window = uiLibrary
	do
		local success27, result26 = pcall(function()
			return game:GetService("CoreGui")
		end)
		local value80 = (type(gethui) == "function" and pcall(gethui)) and gethui() or nil
		local uiLibrary2 = uiLibrary and uiLibrary.UIElements and uiLibrary.UIElements.Main
		local uiLibrary22 = uiLibrary2 and uiLibrary2:FindFirstAncestorOfClass("ScreenGui")
		local entries55 = {
			WindUI = 10000,
			["WindUI/Dropdowns"] = 10001,
			["WindUI/Notifications"] = 10002,
			["WindUI/Tooltips"] = 10003,
		}
		local function configureGuiLayer(guiObject, layerOrder)
			do
				if not guiObject or not guiObject:IsA("ScreenGui") then
					return
				end
				table.insert(runtime.windGuis, guiObject)
				pcall(function()
					guiObject.DisplayOrder = layerOrder or 10000
				end)
				if success27 and result26 and guiObject.Parent ~= result26 then
					pcall(function()
						guiObject.Parent = result26
					end)
				end
			end
		end
		if uiLibrary22 then
			configureGuiLayer(uiLibrary22, 10000)
		end
		for index62, entry3 in ipairs({ value80, result26 }) do
			if entry3 then
				for index63, getChildrenResultEntry in ipairs(entry3:GetChildren()) do
					if
						getChildrenResultEntry:IsA("ScreenGui")
						and entries55[getChildrenResultEntry.Name]
						and getChildrenResultEntry ~= uiLibrary22
					then
						configureGuiLayer(getChildrenResultEntry, entries55[getChildrenResultEntry.Name])
					end
				end
			end
		end
	end
	uiLibrary._Notify = function(value188, value189, value190)
		pcall(function()
			elevateThreadIdentity()
			mainWindow:Notify({ Title = value188, Content = value189, Duration = value190 or 3, Icon = "sparkles" })
		end)
	end
	pcall(function()
		if typeof(uiLibrary.SetToggleKey) == "function" then
			uiLibrary:SetToggleKey(profileManager.toggleKeyEnum)
		end
		if typeof(uiLibrary.Tag) == "function" then
			uiLibrary:Tag({ Title = "⚔️ Pixel Legends", Color = Color3.fromHex("#2DD4BF") })
		end
	end)
end
do
	local uiLibrary3 = uiLibrary and uiLibrary.UIElements and uiLibrary.UIElements.Main
	local currentTheme = uiThemes[config.UITheme]
		or uiThemes["🌌 Aurora Borealis (แสงเหนือออโรร่า)"]
	local value81, value82, value83, value84 = nil, nil, nil, nil
	local backgroundOrbs, backgroundParticles = {}, {}
	if uiLibrary3 then
		pcall(function()
			do
				for index64, entry4 in ipairs({ "APL_AuroraCanvas", "APL_BorderFrame" }) do
					local findFirstChildResult3 = uiLibrary3:FindFirstChild(entry4)
					if findFirstChildResult3 then
						findFirstChildResult3:Destroy()
					end
				end
				value81 = Instance.new("Frame")
				value81.Name = "APL_AuroraCanvas"
				value81.Size = UDim2.fromScale(1, 1)
			end
			value81.BackgroundColor3 = Color3.new(1, 1, 1)
			value81.BackgroundTransparency = 0.04
			value81.BorderSizePixel = 0
			value81.ClipsDescendants = true
			do
				value81.ZIndex = 4
				value81.Parent = uiLibrary3
				Instance.new("UICorner", value81).CornerRadius = UDim.new(0, 12)
				value82 = Instance.new("UIGradient", value81)
				value82.Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, currentTheme.Grad1),
					ColorSequenceKeypoint.new(0.5, currentTheme.Grad2),
					ColorSequenceKeypoint.new(1, currentTheme.Grad3),
				})
				value82.Rotation = 35
			end
			local entries58 = {
				{
					Pos = UDim2.fromScale(0.18, 0.22),
					Size = UDim2.fromOffset(310, 310),
					Col = currentTheme.Orb1,
				},
				{
					Pos = UDim2.fromScale(0.84, 0.76),
					Size = UDim2.fromOffset(340, 340),
					Col = currentTheme.Orb2,
				},
				{
					Pos = UDim2.fromScale(0.65, 0.24),
					Size = UDim2.fromOffset(270, 270),
					Col = currentTheme.Orb3,
				},
				{
					Pos = UDim2.fromScale(0.28, 0.80),
					Size = UDim2.fromOffset(250, 250),
					Col = currentTheme.Orb4,
				},
			}
			for index65, entries58Entry in ipairs(entries58) do
				local newResult = Instance.new("Frame", value81)
				newResult.Name = "AuroraOrb_" .. index65
				newResult.AnchorPoint = Vector2.new(0.5, 0.5)
				newResult.Position = entries58Entry.Pos
				newResult.Size = entries58Entry.Size
				newResult.BackgroundColor3 = entries58Entry.Col
				newResult.BackgroundTransparency = 0.88
				newResult.BorderSizePixel = 0
				newResult.ZIndex = 5
				Instance.new("UICorner", newResult).CornerRadius = UDim.new(1, 0)
				local newResult2 = Instance.new("UIGradient", newResult)
				newResult2.Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.20),
					NumberSequenceKeypoint.new(0.60, 0.62),
					NumberSequenceKeypoint.new(1, 1),
				})
				table.insert(backgroundOrbs, {
					Frame = newResult,
					BaseX = entries58Entry.Pos.X.Scale,
					BaseY = entries58Entry.Pos.Y.Scale,
					Phase = index65 * 1.65,
				})
			end
			for index66 = 1, 14 do
				local randomResult = math.random(4, 7)
				local newResult3 = Instance.new("Frame", value81)
				newResult3.Name = "AuroraMote_" .. index66
				newResult3.AnchorPoint = Vector2.new(0.5, 0.5)
				newResult3.Size = UDim2.fromOffset(randomResult, randomResult)
				newResult3.Position = UDim2.fromScale(math.random() * 0.94 + 0.03, math.random())
				newResult3.BackgroundColor3 = (index66 % 2 == 0) and currentTheme.Particle1 or currentTheme.Particle2
				newResult3.BackgroundTransparency = 0.55
				newResult3.BorderSizePixel = 0
				newResult3.ZIndex = 6
				local newResult4 = Instance.new("UICorner", newResult3)
				newResult4.CornerRadius = UDim.new(1, 0)
				local newResult5 = Instance.new("UIStroke", newResult3)
				newResult5.Thickness = 1
				newResult5.Transparency = 0.68
				newResult5.Color = (index66 % 2 == 0) and currentTheme.Orb1 or currentTheme.Orb2
				table.insert(backgroundParticles, {
					Frame = newResult3,
					Corner = newResult4,
					Stroke = newResult5,
					X = math.random() * 0.94 + 0.03,
					Y = math.random(),
					Speed = 0.028 + math.random() * 0.04,
					SwayAmp = 0.012 + math.random() * 0.02,
					SwayFreq = 0.9 + math.random() * 1.4,
					Phase = math.random() * 6.28,
					BaseSize = randomResult,
				})
			end
			local newResult6 = Instance.new("Frame", uiLibrary3)
			do
				newResult6.Name = "APL_BorderFrame"
				newResult6.Size = UDim2.fromScale(1, 1)
				newResult6.BackgroundTransparency = 1
				newResult6.ZIndex = 98
				Instance.new("UICorner", newResult6).CornerRadius = UDim.new(0, 12)
			end
			local newResult7 = Instance.new("UIStroke", newResult6)
			do
				newResult7.Thickness = 1.6
				newResult7.Transparency = 0.28
				newResult7.Color = Color3.new(1, 1, 1)
				value83 = Instance.new("UIGradient", newResult7)
				value83.Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, currentTheme.Orb1),
					ColorSequenceKeypoint.new(0.35, currentTheme.Orb2),
					ColorSequenceKeypoint.new(0.70, currentTheme.Orb3),
					ColorSequenceKeypoint.new(1, currentTheme.Orb4),
				})
			end
			local newResult8 = Instance.new("Frame", newResult6)
			do
				newResult8.Position = UDim2.new(0, 16, 0, 48)
				newResult8.Size = UDim2.new(1, -32, 0, 1)
				newResult8.BackgroundColor3 = Color3.new(1, 1, 1)
				newResult8.BackgroundTransparency = 0.25
				newResult8.BorderSizePixel = 0
			end
			do
				newResult8.ZIndex = 98
				value84 = Instance.new("UIGradient", newResult8)
				value84.Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, currentTheme.Orb2),
					ColorSequenceKeypoint.new(0.5, currentTheme.Orb1),
					ColorSequenceKeypoint.new(1, currentTheme.Orb3),
				})
				value84.Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.18, 0.15),
					NumberSequenceKeypoint.new(0.5, 0.05),
					NumberSequenceKeypoint.new(0.82, 0.15),
					NumberSequenceKeypoint.new(1, 1),
				})
			end
		end)
	end
	local function getAnimationEffect()
		local uIAnimationStyle = config.UIAnimationStyle or "Auto (ตามธีมอัตโนมัติ)"
		local value85 = animationStyleByLabel[uIAnimationStyle] or "Auto"
		if value85 == "Auto" then
			return (currentTheme and currentTheme.Effect) or "AuroraFlow"
		end
		return value85
	end
	local function refreshBackgroundParticles()
		local animationEffect = getAnimationEffect()
		local value86 = (config.UIBackgroundAnimation ~= false) and (animationEffect ~= "MinimalGlow")
		for index67, backgroundParticle in ipairs(backgroundParticles) do
			pcall(function()
				do
					backgroundParticle.Frame.Visible = value86
					backgroundParticle.Frame.BackgroundColor3 = (index67 % 2 == 0) and currentTheme.Particle1
						or currentTheme.Particle2
					backgroundParticle.Stroke.Color = (index67 % 2 == 0) and currentTheme.Orb1 or currentTheme.Orb2
				end
				if animationEffect == "AuroraFlow" then
					backgroundParticle.Frame.Size = UDim2.fromOffset(
						backgroundParticle.BaseSize * 2.8,
						math.max(3, math.floor(backgroundParticle.BaseSize * 0.55))
					)
					backgroundParticle.Frame.Rotation = -14
					backgroundParticle.Corner.CornerRadius = UDim.new(1, 0)
				elseif animationEffect == "SakuraPetals" then
					backgroundParticle.Frame.Size =
						UDim2.fromOffset(backgroundParticle.BaseSize * 1.4, backgroundParticle.BaseSize * 0.85)
					backgroundParticle.Corner.CornerRadius = UDim.new(0.45, 0)
				else
					backgroundParticle.Frame.Size =
						UDim2.fromOffset(backgroundParticle.BaseSize, backgroundParticle.BaseSize)
					backgroundParticle.Frame.Rotation = 0
					backgroundParticle.Corner.CornerRadius = UDim.new(1, 0)
				end
			end)
		end
	end
	local function applyUiTheme(themeName, silent)
		local value87 = uiThemes[themeName]
			or uiThemes["🌌 Aurora Borealis (แสงเหนือออโรร่า)"]
		currentTheme = value87
		config.UITheme = themeName
		pcall(function()
			if mainWindow.SetTheme then
				mainWindow:SetTheme(value87.Id)
			elseif uiLibrary.SetTheme then
				uiLibrary:SetTheme(value87.Id)
			end
		end)
		pcall(function()
			do
				if value82 then
					value82.Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, value87.Grad1),
						ColorSequenceKeypoint.new(0.5, value87.Grad2),
						ColorSequenceKeypoint.new(1, value87.Grad3),
					})
				end
				if value83 then
					value83.Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, value87.Orb1),
						ColorSequenceKeypoint.new(0.35, value87.Orb2),
						ColorSequenceKeypoint.new(0.7, value87.Orb3),
						ColorSequenceKeypoint.new(1, value87.Orb4),
					})
				end
				if value84 then
					value84.Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, value87.Orb2),
						ColorSequenceKeypoint.new(0.5, value87.Orb1),
						ColorSequenceKeypoint.new(1, value87.Orb3),
					})
				end
				if backgroundOrbs[1] then
					backgroundOrbs[1].Frame.BackgroundColor3 = value87.Orb1
				end
			end
			do
				if backgroundOrbs[2] then
					backgroundOrbs[2].Frame.BackgroundColor3 = value87.Orb2
				end
				if backgroundOrbs[3] then
					backgroundOrbs[3].Frame.BackgroundColor3 = value87.Orb3
				end
				if backgroundOrbs[4] then
					backgroundOrbs[4].Frame.BackgroundColor3 = value87.Orb4
				end
				refreshBackgroundParticles()
			end
		end)
		if silent then
			uiLibrary._Notify(
				"🎨 เปลี่ยนธีมสำเร็จ",
				"ใช้ธีม: " .. tostring(themeName),
				2.5
			)
		end
	end
	refreshBackgroundParticles()
	local count11 = 0
	trackConnection(RunService.RenderStepped:Connect(function(value191)
		if not isRunning() or not value81 or config.UIBackgroundAnimation == false then
			return
		end
		if uiLibrary.Closed or not uiLibrary3 or not uiLibrary3.Visible then
			return
		end
		local clampResult3 = math.clamp((tonumber(config.UIAnimationSpeed) or 8) / 10, 0.15, 2.5)
		local value88 = math.min(value191, 0.05) * clampResult3
		do
			count11 = count11 + value88
			if value82 then
				value82.Rotation = 35 + math.sin(count11 * 0.35) * 22
			end
			if value83 then
				value83.Rotation = (count11 * 26) % 360
			end
			if value84 then
				value84.Offset = Vector2.new(math.sin(count11 * 0.85) * 0.32, 0)
			end
			for index68, backgroundOrb in ipairs(backgroundOrbs) do
				backgroundOrb.Frame.Position = UDim2.fromScale(
					backgroundOrb.BaseX + math.sin(count11 * 0.42 + backgroundOrb.Phase) * 0.075,
					backgroundOrb.BaseY + math.cos(count11 * 0.34 + backgroundOrb.Phase) * 0.075
				)
				backgroundOrb.Frame.BackgroundTransparency = 0.88
					+ math.sin(count11 * 0.95 + backgroundOrb.Phase) * 0.035
			end
		end
		local animationEffect2 = getAnimationEffect()
		if animationEffect2 == "MinimalGlow" then
			return
		end
		for index69, backgroundParticle2 in ipairs(backgroundParticles) do
			if animationEffect2 == "AuroraFlow" then
				backgroundParticle2.X = backgroundParticle2.X + value88 * backgroundParticle2.Speed * 1.35
				backgroundParticle2.Y = backgroundParticle2.Y - value88 * backgroundParticle2.Speed * 0.32
				if backgroundParticle2.X > 1.06 or backgroundParticle2.Y < -0.05 then
					backgroundParticle2.X = -0.06
					backgroundParticle2.Y = math.random() * 0.92 + 0.04
				end
				backgroundParticle2.Frame.Position = UDim2.fromScale(
					backgroundParticle2.X,
					backgroundParticle2.Y
						+ math.sin(count11 * backgroundParticle2.SwayFreq + backgroundParticle2.Phase)
							* (backgroundParticle2.SwayAmp * 0.6)
				)
			elseif animationEffect2 == "SakuraPetals" then
				backgroundParticle2.Y = backgroundParticle2.Y + value88 * backgroundParticle2.Speed * 0.65
				backgroundParticle2.X = backgroundParticle2.X - value88 * backgroundParticle2.Speed * 0.35
				if backgroundParticle2.Y > 1.05 or backgroundParticle2.X < -0.05 then
					backgroundParticle2.Y = -0.05
					backgroundParticle2.X = math.random() * 1.05
				end
				backgroundParticle2.Frame.Position = UDim2.fromScale(
					backgroundParticle2.X
						+ math.sin(count11 * backgroundParticle2.SwayFreq + backgroundParticle2.Phase)
							* backgroundParticle2.SwayAmp,
					backgroundParticle2.Y
				)
				backgroundParticle2.Frame.Rotation = (count11 * 42 + backgroundParticle2.Phase * 30) % 360
			else
				backgroundParticle2.Y = backgroundParticle2.Y - value88 * backgroundParticle2.Speed * 0.42
				if backgroundParticle2.Y < -0.05 then
					backgroundParticle2.Y = 1.05
					backgroundParticle2.X = math.random() * 0.94 + 0.03
				end
				backgroundParticle2.Frame.Position = UDim2.fromScale(
					backgroundParticle2.X
						+ math.sin(count11 * 0.8 + backgroundParticle2.Phase) * backgroundParticle2.SwayAmp,
					backgroundParticle2.Y
				)
			end
		end
	end))
	uiLibrary._ThemeEngine = {
		ThemeNames = entries52,
		StyleNames = entries53,
		ApplyTheme = applyUiTheme,
		UpdateParticles = refreshBackgroundParticles,
		SetAnimEnabled = function(value192)
			config.UIBackgroundAnimation = value192
			for index70, backgroundOrb2 in ipairs(backgroundOrbs) do
				backgroundOrb2.Frame.Visible = value192
			end
			refreshBackgroundParticles()
		end,
	}
	task.defer(function()
		task.wait(0.15)
		applyUiTheme(config.UITheme, false)
	end)
end

-- ======================================================================
-- UI controls and configuration bindings
-- ======================================================================
local settingKeyByControlTitle = {
	["Auto Max Legal Speed (2x ฟรี / 3x ถ้ามีพาส)"] = "AutoMaxLegalSpeed",
	["Auto Cast Specials Sync (เปิดใช้ท่าไม้ตายอัตโนมัติ)"] = "AutoSpecialSync",
	["Instant Auto Gear Abilities (กดสกิลเกียร์ทันทีเมื่อพร้อม)"] = "AutoGearAbility",
	["Smart Target Enemy (ล็อคเป้าศัตรูอัจฉริยะ)"] = "SmartTarget",
	["Target Priority (ลำดับความสำคัญเป้าหมาย)"] = "TargetPriority",
	["Auto Reset Infinite Wave (ตั้งค่ารีเซ็ตด่าน Infinite)"] = "AutoWaveResetSync",
	["Infinite Reset Wave At (รีเซ็ตเมื่อถึง Wave)"] = "InfiniteWaveResetAt",
	["♾️ Boss Wave Kill-Loop (ฆ่าบอสแล้วรีเวฟเดิมซ้ำไม่หยุด)"] = "BossWaveKillLoop",
	["Boss Loop Mode (โหมดการรีเวฟบอส)"] = "BossWaveLoopMode",
	["Type Loop Wave (พิมพ์เลขเวฟที่ต้องการลูป)"] = "BossWaveLoopMinWave",
	["Optimal Max Clear Time (วินาที/เวฟสูงสุดก่อนล็อค)"] = "BossOptMaxClearSec",
	["🛡️ Immortal Anti-Wipe Shield (กันแพ้รีเวฟ/ฮีลเต็มทันที)"] = "ImmortalAntiWipe",
	["Anti-Wipe Trigger HP % (เกณฑ์เลือดต่ำสุดก่อนรีเวฟ)"] = "AntiWipeHpPct",
	["Auto Revive With Token (ใช้โทเคนฟื้นคืนชีพอัตโนมัติ)"] = "AutoReviveToken",
	["Disable Heavy Battle FX (ปิดเอฟเฟกต์ลดแลค)"] = "DisableHeavyFX",
	["Auto Story Farm (ลงด่านเนื้อเรื่องอัตโนมัติ)"] = "AutoStory",
	["Story Mode Strategy (โหมดการเลือกด่าน Story)"] = "StoryMode",
	["Story Chapter (เลือก Chapter)"] = "StoryChapter",
	["Story Stage (เลือก Stage 1-5)"] = "StoryStage",
	["Story Difficulty (ความยาก Story)"] = "StoryDifficulty",
	["Auto Story Server Auto-Push (ซิงค์ Auto-Story ของเกม)"] = "AutoStoryServerAuto",
	["Auto Enter Dungeon Loop (เข้าดันเจี้ยนอัตโนมัติ)"] = "AutoDungeonLoop",
	["Dungeon Enter Mode (วิธีเข้าดันเจี้ยน)"] = "DungeonEnterMode",
	["Dungeon Perfect Combat Solver (ออโต้สกิล + Perfect Hit & Dodge 100%)"] = "AutoDungeonPerfectCombat",
	["Dungeon Auto-Pick Best Blessing (เลือกการ์ดบัพ/พาสซีฟอัตโนมัติ)"] = "AutoDungeonPickChoice",
	["Blessing Priority (ลำดับเลือกบัพในดัน)"] = "DungeonChoicePriority",
	["Auto Boss Rush (ลง Boss Rush อัตโนมัติเมื่อคูลดาวน์พร้อม)"] = "AutoBossRush",
	["Auto Continue Boss Rush (ซิงค์เล่นต่อ Boss Rush)"] = "AutoBossRushContinue",
	["Auto Elemental Rush (ลงบอสธาตุอัตโนมัติ)"] = "AutoElemRush",
	["Elemental Rush Boss (เลือกบอสธาตุ)"] = "ElemRushBoss",
	["Auto Raid Boss (ลง Raid อัตโนมัติ)"] = "AutoRaid",
	["Raid Boss (เลือกบอส Raid)"] = "RaidBoss",
	["Raid Difficulty (ความยาก Raid)"] = "RaidDifficulty",
	["Raid Enter Mode (วิธีเข้า Raid)"] = "RaidEnterMode",
	["Auto Join World Boss When Live (ตี World Boss ทันทีที่เกิด)"] = "AutoWorldBoss",
	["Auto Accept Secret Boss Offer (รับท้าบอสลับทันทีเมื่อโผล่)"] = "AutoSecretAccept",
	["Auto Arena PvP (ลง Arena หาคู่ต่อสู้อัตโนมัติ)"] = "AutoArena",
	["Auto Guild Boss Start & Claim (เริ่มตีและรับรางวัลบอสกิลด์)"] = "AutoGuildBoss",
	["Enable Auto Loop (เปิดระบบ Auto Loop แยกอิสระ)"] = "AutoLoopEnabled",
	["Repeat Cycle Forever (วนลูปซ้ำเรื่อยๆ เมื่อครบคิว)"] = "AutoLoopRepeatCycle",
	["Skip Unavailable / Cooldown Mode (ข้ามโหมดที่ติดคูลดาวน์อัตโนมัติ)"] = "AutoLoopSkipUnavailable",
	["Auto Leave Story When Rounds Finish (ออกจาก Story อัตโนมัติเมื่อครบรอบ)"] = "AutoLoopAutoLeaveStory",
	["Loop Auto Elemental Counter Team (จัดทีมธาตุชนะทางอัตโนมัติตอนลงบอสธาตุ)"] = "AutoLoopElemTeam",
	["Loop Mode To Add (เลือกโหมดที่จะเพิ่มเข้าคิว)"] = "LoopDraftMode",
	["Rounds Per Step (จำนวนรอบที่ลงต่อชุด)"] = "LoopDraftRounds",
	["Loop Dungeon Enter Mode (วิธีเข้าดันเจี้ยนเฉพาะของ Loop)"] = "LoopDungeonEnterMode",
	["Loop Story Strategy (กลยุทธ์ Story เฉพาะของ Loop)"] = "LoopStoryMode",
	["Loop Story Chapter (เลือก Chapter เฉพาะของ Loop)"] = "LoopStoryChapter",
	["Loop Story Stage (เลือก Stage 1-5 เฉพาะของ Loop)"] = "LoopStoryStage",
	["Loop Story Difficulty (ความยาก Story เฉพาะของ Loop)"] = "LoopStoryDifficulty",
	["Loop Raid Boss (เลือกบอส Raid เฉพาะของ Loop)"] = "LoopRaidBoss",
	["Loop Raid Difficulty (ความยาก Raid เฉพาะของ Loop)"] = "LoopRaidDifficulty",
	["Loop Raid Enter Mode (วิธีเข้า Raid เฉพาะของ Loop)"] = "LoopRaidEnterMode",
	["Loop Elem Rush Boss (เลือกบอสธาตุเฉพาะของ Loop)"] = "LoopElemRushBoss",
	["Auto Summon / Roll (สุ่มตัวละครอัตโนมัติ)"] = "AutoSummon",
	["Banner (เลือกตู้กาชา)"] = "SummonBanner",
	["Roll Amount (จำนวนครั้งต่อรอบ)"] = "SummonCount",
	["Fast Skip Reveal Animation (ข้ามแอนิเมชันเปิดตู้)"] = "SkipSummonAnim",
	["Min Gems Reserve (เก็บเพชรสำรองขั้นต่ำ)"] = "MinGemsReserve",
	["Auto Claim Free 10x Pull (กดสุ่มฟรี 10 โรลเมื่อครบเวลา)"] = "AutoClaimFreePull",
	["Auto Feed Duplicate Units (กินตัวซ้ำอัพเกรดอัตโนมัติ)"] = "AutoFeedDupes",
	["Auto Feed XP Scrolls To Team (ใช้ใบ EXP อัพเวลทีม)"] = "AutoFeedScrolls",
	["Scroll Feed Target (เป้าหมายใบ EXP)"] = "ScrollTargetMode",
	["Auto Evolve Eligible Team Units (ปลุกพลังตัวละครทีมที่พร้อม)"] = "AutoEvolveTeam",
	["💖 Auto Bond 45K-Gem Rotator (สลับตัวอัป Bond 1500 อัตโนมัติ)"] = "AutoBondRotate",
	["Auto Equip Best Gear On Team (สวมใส่เกียร์ดีสุดให้ทีม)"] = "AutoEquipBestGear",
	["Auto Upgrade Equipped Gear (ตีบวกเกียร์ที่สวมใส่อยู่)"] = "AutoUpgradeTeamGear",
	["Auto Salvage Weak Gear (ย่อยเกียร์กากรับ Ore อัตโนมัติ)"] = "AutoSalvageGear",
	["Salvage Max Rarity (ย่อยระดับไม่เกิน)"] = "SalvageMaxRarity",
	["Auto Roll Crest (หมุน Crest หาออฟสูงอัตโนมัติ)"] = "AutoCrestRoll",
	["Crest Target Team Slot (เลือกช่องทีมใส่ Crest)"] = "CrestTargetSlot",
	["Crest Min Rarity (ระดับ Crest ขั้นต่ำ)"] = "CrestMinRarity",
	["Auto Replace Lower Rarity Crest (แทนที่ Crest ทันทีถ้าดีกว่า)"] = "AutoCrestKeepBetter",
	["Crest Keep / Equip Rule (เกณฑ์เลือก Keep Old / Equip New)"] = "CrestPopupMode",
	["Auto Hatch Eggs (ฟักไข่สัตว์เลี้ยงอัตโนมัติ)"] = "AutoHatchPets",
	["Egg Type (ประเภทไข่)"] = "PetEggType",
	["Auto Fuse Duplicate Pets (รวมดาวสัตว์เลี้ยงซ้ำอัตโนมัติ)"] = "AutoFusePets",
	["Auto Sell Weak Pets (ขายสัตว์เลี้ยงกากอัตโนมัติ)"] = "AutoSellPets",
	["Sell Pets Max Rarity (ขายระดับไม่เกิน)"] = "SellPetsMaxRarity",
	["Auto Sell Extra Pets Only (ขายเฉพาะตัวซ้ำ เก็บตัวดีสุด/ไชนี่ไว้)"] = "AutoSellExtras",
	["Auto Claim Quests / Daily / Milestones (เคลมเควสและรางวัลทั้งหมด)"] = "AutoClaimAll",
	["Auto Open Guild & WB Loot Bags (เปิดถุงรางวัลอัตโนมัติ)"] = "AutoOpenBags",
	["Auto Cook Selected Ramen (ทำราเมงอัตโนมัติเมื่อวัตถุดิบพอ)"] = "AutoCookRamen",
	["Auto Eat Ramen Buff (กินราเมงรักษาบัพตลอดเวลา)"] = "AutoEatRamen",
	["🔥 Auto Gem Ramen Smart Stack (+25% Parfait -> +10% Taiyaki)"] = "AutoGemRamen",
	["Ramen Meal (เลือกราเมง)"] = "RamenMealChoice",
	["Auto Tavern Expeditions (ส่งทีมเควส Tavern & รับรางวัลอัตโนมัติ)"] = "AutoTavern",
	["Auto Buy Guild Token Shop (ซื้อของร้านกิลด์อัตโนมัติ)"] = "AutoTokenShopGuild",
	["Auto Buy Arena Token Shop (ซื้อของร้านอารีน่าอัตโนมัติ)"] = "AutoTokenShopArena",
	["Anti-AFK (กันหลุดเกมอัตโนมัติ 24/7)"] = "AntiAfk",
	["UI Color Theme (โทนสีสบายตา)"] = "UITheme",
	["Animation Effect Style (รูปแบบเอฟเฟกต์)"] = "UIAnimationStyle",
	["Smooth Animated Effects (เปิดเอฟเฟกต์เคลื่อนไหว)"] = "UIBackgroundAnimation",
	["Animation Speed (ความเร็วการเคลื่อนไหว)"] = "UIAnimationSpeed",
}
local function wrapConfigControls(tab)
	return setmetatable({}, {
		__index = function(value193, value194)
			local value89 = tab[value194]
			if type(value89) ~= "function" then
				return value89
			end
			if value194 == "Toggle" or value194 == "Dropdown" or value194 == "Slider" or value194 == "Input" then
				return function(value195, uiControl)
					local value90 = uiControl and uiControl.Title and settingKeyByControlTitle[uiControl.Title]
					local value91 = uiControl and uiControl.Callback
					if value90 and config[value90] ~= nil then
						if value194 == "Toggle" or value194 == "Dropdown" then
							uiControl.Default = config[value90]
							uiControl.Value = config[value90]
						elseif value194 == "Slider" and type(uiControl.Value) == "table" then
							uiControl.Value.Default = config[value90]
						elseif value194 == "Input" then
							uiControl.Value = tostring(config[value90])
						end
					end
					if value90 and value91 then
						uiControl.Callback = function(value196)
							if value194 ~= "Input" then
								config[value90] = value196
							end
							value91(value196)
							profileManager.scheduleAutoSave()
						end
					end
					local value89Result = value89(tab, uiControl)
					if value90 then
						profileManager.RegisteredControls[value90] =
							{ elem = value89Result, kind = value194, callback = value91 }
					end
					return value89Result
				end
			end
			return function(value197, ...)
				return value89(tab, ...)
			end
		end,
	})
end
local wrapConfigControlsResult = wrapConfigControls(uiLibrary:Tab({ Title = "⚔️ Combat & Hunt", Icon = "swords" }))
local wrapConfigControlsResult2 = wrapConfigControls(uiLibrary:Tab({ Title = "💎 Auto Farm Gems", Icon = "gem" }))
local wrapConfigControlsResult3 =
	wrapConfigControls(uiLibrary:Tab({ Title = "🏰 Modes & Dungeon", Icon = "sparkles" }))
local wrapConfigControlsResult4 = wrapConfigControls(uiLibrary:Tab({ Title = "🔁 Auto Loop", Icon = "repeat" }))
local wrapConfigControlsResult5 = wrapConfigControls(uiLibrary:Tab({ Title = "🌟 Summon & Units", Icon = "star" }))
local wrapConfigControlsResult6 = wrapConfigControls(uiLibrary:Tab({ Title = "🛡️ Gear & Pets", Icon = "shield" }))
local wrapConfigControlsResult7 = wrapConfigControls(uiLibrary:Tab({ Title = "🍜 Town & Quests", Icon = "gift" }))
local wrapConfigControlsResult8 = wrapConfigControls(uiLibrary:Tab({ Title = "⚙️ Settings", Icon = "settings" }))
local value92 = nil
do
	wrapConfigControlsResult:Section({ Title = "📊 Live Account & Battle Status" })
	value92 = wrapConfigControlsResult:Paragraph({ Title = "Status Monitor", Desc = "Loading live data..." })
	wrapConfigControlsResult:Section({ Title = "⚡ Speed, Targeting & Gear Cast" })
	wrapConfigControlsResult:Toggle({
		Title = "Auto Max Legal Speed (2x ฟรี / 3x ถ้ามีพาส)",
		Default = config.AutoMaxLegalSpeed,
		Callback = function(value198)
			if value198 then
				local playerData13 = getPlayerData()
				local defs7 = (modules.Defs and type(modules.Defs.MaxSpeed) == "function")
						and modules.Defs.MaxSpeed(playerData13)
					or 2
				fireRemote("Setting", "speed", defs7)
				setActionStatus("Battle Speed -> " .. defs7 .. "x")
			end
		end,
	})
	wrapConfigControlsResult:Toggle({
		Title = "Auto Cast Specials Sync (เปิดใช้ท่าไม้ตายอัตโนมัติ)",
		Default = config.AutoSpecialSync,
		Callback = function(value199)
			if value199 then
				fireRemote("Setting", "auto", true)
			end
		end,
	})
	wrapConfigControlsResult:Toggle({
		Title = "Instant Auto Gear Abilities (กดสกิลเกียร์ทันทีเมื่อพร้อม)",
		Default = config.AutoGearAbility,
		Callback = function(value200)
			if value200 then
				automation.castReadyGearAbilities()
			end
		end,
	})
	wrapConfigControlsResult:Toggle({
		Title = "Smart Target Enemy (ล็อคเป้าศัตรูอัจฉริยะ)",
		Default = config.SmartTarget,
		Callback = function(value201)
			if not value201 then
				runtime.lastTargetId = nil
				fireRemote("Target", nil)
			end
		end,
	})
	wrapConfigControlsResult:Dropdown({
		Title = "Target Priority (ลำดับความสำคัญเป้าหมาย)",
		Values = { "Boss -> Healer -> Lowest HP", "Lowest HP", "Highest HP", "Boss Only", "Healers First" },
		Value = config.TargetPriority,
		Callback = function(value202)
			config.TargetPriority = value202
		end,
	})
	wrapConfigControlsResult:Section({ Title = "♾️ Infinite Wave & Performance" })
	wrapConfigControlsResult:Slider({
		Title = "Infinite Reset Wave At (รีเซ็ตเมื่อถึง Wave)",
		Step = 10,
		Value = { Min = 0, Max = 5000, Default = config.InfiniteWaveResetAt },
		Callback = function(value203)
			config.InfiniteWaveResetAt = math.floor(tonumber(value203) or 0)
			if config.AutoWaveResetSync then
				fireRemote("Setting", "opt", { "waveReset", config.InfiniteWaveResetAt })
			end
		end,
	})
	wrapConfigControlsResult:Toggle({
		Title = "Auto Reset Infinite Wave (ตั้งค่ารีเซ็ตด่าน Infinite)",
		Default = config.AutoWaveResetSync,
		Callback = function(value204)
			if value204 then
				fireRemote("Setting", "opt", { "waveReset", config.InfiniteWaveResetAt })
			else
				fireRemote("Setting", "opt", { "waveReset", 0 })
			end
		end,
	})
	wrapConfigControlsResult:Toggle({
		Title = "🛡️ Immortal Anti-Wipe Shield (กันแพ้รีเวฟ/ฮีลเต็มทันที)",
		Desc = "ใช้ได้ใน Infinite และ Story: ถ้าตัวละครตายหรือเลือดต่ำกว่าเกณฑ์ จะรีเวฟเดิมให้เลือดเต็มทันที ไม่ตกด่าน!",
		Default = config.ImmortalAntiWipe,
		Callback = function(value205)
			if value205 then
				setActionStatus(
					"🛡️ Immortal Anti-Wipe ON (<= " .. (tonumber(config.AntiWipeHpPct) or 25) .. "% HP)"
				)
			end
		end,
	})
	wrapConfigControlsResult:Slider({
		Title = "Anti-Wipe Trigger HP % (เกณฑ์เลือดต่ำสุดก่อนรีเวฟ)",
		Step = 5,
		Value = { Min = 5, Max = 80, Default = config.AntiWipeHpPct },
		Callback = function(value206)
			config.AntiWipeHpPct = math.clamp(math.floor(tonumber(value206) or 25), 5, 80)
		end,
	})
	wrapConfigControlsResult:Toggle({
		Title = "Auto Revive With Token (ใช้โทเคนฟื้นคืนชีพอัตโนมัติ)",
		Default = config.AutoReviveToken,
		Callback = function() end,
	})
	wrapConfigControlsResult:Toggle({
		Title = "Disable Heavy Battle FX (ปิดเอฟเฟกต์ลดแลค)",
		Default = config.DisableHeavyFX,
		Callback = function(value207)
			local playerData14 = getPlayerData()
			do
				playerData14.opts = type(playerData14.opts) == "table" and playerData14.opts or {}
				if value207 then
					playerData14.opts.fx = 1
					playerData14.opts.shake = false
					playerData14.opts.flash = false
					fireRemote("Setting", "opt", { "fx", 1 })
					fireRemote("Setting", "opt", { "shake", false })
					fireRemote("Setting", "opt", { "flash", false })
				else
					playerData14.opts.fx = 2
					fireRemote("Setting", "opt", { "fx", 2 })
				end
				if modules.FX and type(modules.FX.SetOpts) == "function" then
					pcall(modules.FX.SetOpts, playerData14.opts)
				end
			end
		end,
	})
	wrapConfigControlsResult:Button({
		Title = "🔄 Resync Battle State (รีซิงค์สถานะสนามรบ)",
		Callback = function()
			fireRemote("Resync")
			setActionStatus("Resynced battle state")
		end,
	})
end
local value93 = nil
do
	wrapConfigControlsResult2:Section({ Title = "💎 Auto Farm Gems & Wave Loop Engine" })
	value93 = wrapConfigControlsResult2:Paragraph({
		Title = "💎 Live Gem Farm & Loop Status",
		Desc = "Loading gem farm status...",
	})
	wrapConfigControlsResult2:Toggle({
		Title = "♾️ Boss Wave Kill-Loop (ฆ่าบอสแล้วรีเวฟเดิมซ้ำไม่หยุด)",
		Desc = "เลือกโหมด Full Wave Clear เพื่อรับ WaveGems x2 + Crest + Bond + Ore ทุกรอบ หรือ Fast Boss Kill เพื่อฟาร์ม Crest/Bond ไวสุด",
		Default = config.BossWaveKillLoop,
		Callback = function(value208)
			do
				runtime.bossWaveResetPending = false
				runtime.bossWaveTargetId = nil
				if value208 then
					local wave4 = tonumber(getPlayerData().wave) or 0
					local defs8 = (modules.Defs and tonumber(modules.Defs.BossEvery)) or 5
					local number52 = math.max(1, tonumber(config.BossWaveLoopMinWave) or 1)
					if not automation.isInSpecialMode() and wave4 >= number52 and (wave4 % defs8 == 0) then
						local findFieldBossIdResult = automation.findFieldBossId()
						if findFieldBossIdResult then
							runtime.bossWaveNum = wave4
							runtime.bossWaveTargetId = findFieldBossIdResult
							runtime.lastTargetId = findFieldBossIdResult
							fireRemote("Target", findFieldBossIdResult)
						end
					end
					setActionStatus("♾️ Boss Wave Loop ON (Min Wave " .. number52 .. ")")
				end
			end
		end,
	})
	wrapConfigControlsResult2:Dropdown({
		Title = "Boss Loop Mode (โหมดการรีเวฟบอส)",
		Values = {
			"🎯 Auto Optimal Gems/sec (ล็อคเวฟเพชร/วิสูงสุดอัตโนมัติ)",
			"💎 Full Wave Clear (Gem x2 + Crest + Bond + Ore)",
			"⚡ Fast Boss Kill (Crest + Bond ไวสุด)",
			"🔥 Every Wave Clear Loop (รีเวฟปัจจุบันทุกเวฟ)",
		},
		Value = config.BossWaveLoopMode,
		Callback = function(value209)
			config.BossWaveLoopMode = value209
			runtime.bossWaveResetPending = false
		end,
	})
	wrapConfigControlsResult2:Section({
		Title = "🔢 Loop Wave Number Settings (ตั้งเลขเวฟวนลูป)",
	})
	local value94, value95 = nil, nil
	local enabled5 = false
	local enabled6 = false
	local function setMinimumLoopWave(inputValue, inputSource)
		local value210
		if type(inputValue) == "number" then
			value210 = math.floor(inputValue)
		elseif type(inputValue) == "string" then
			local text21 = inputValue:match("%d+")
			value210 = text21 and tonumber(text21) or nil
		end
		if not value210 or value210 ~= value210 then
			return
		end
		local number53 = math.max(1, math.floor(value210))
		local value96 = (config.BossWaveLoopMinWave ~= number53)
		config.BossWaveLoopMinWave = number53
		if enabled5 then
			return
		end
		enabled5 = true
		do
			if inputSource ~= "input" and value94 and value94.Set then
				pcall(value94.Set, value94, tostring(number53))
			end
			if inputSource ~= "slider" and value95 and value95.Set then
				pcall(value95.Set, value95, math.clamp(number53, 1, 1000))
				config.BossWaveLoopMinWave = number53
			end
			enabled5 = false
			if value96 and config.BossWaveKillLoop then
				setActionStatus("♾️ Boss Wave Loop (Min Wave " .. number53 .. ")")
			end
		end
	end
	value94 = wrapConfigControlsResult2:Input({
		Title = "Type Loop Wave (พิมพ์เลขเวฟที่ต้องการลูป)",
		Desc = "พิมพ์ตัวเลขเวฟขั้นต่ำที่ต้องการเริ่มวนลูปได้เลย (เช่น 1, 25, 55, 150, 1500) กด Enter หรือออกนอกช่องเพื่อบันทึก",
		Placeholder = "พิมพ์เลขเวฟ เช่น 55",
		Value = tostring(math.max(1, tonumber(config.BossWaveLoopMinWave) or 1)),
		Callback = function(value211)
			setMinimumLoopWave(value211, "input")
		end,
	})
	enabled6 = true
	value95 = wrapConfigControlsResult2:Slider({
		Title = "Boss Loop Min Wave (สไลด์เลือกเวฟบอสขั้นต่ำ 1-1000)",
		Step = 1,
		Value = {
			Min = 1,
			Max = 1000,
			Default = math.clamp(math.floor(tonumber(config.BossWaveLoopMinWave) or 1), 1, 1000),
		},
		Callback = function(value212)
			if enabled5 or enabled6 then
				return
			end
			setMinimumLoopWave(value212, "slider")
			profileManager.scheduleAutoSave()
		end,
	})
	enabled6 = false
	wrapConfigControlsResult2:Slider({
		Title = "Optimal Max Clear Time (วินาที/เวฟสูงสุดก่อนล็อค)",
		Step = 0.5,
		Value = { Min = 1.0, Max = 12, Default = config.BossOptMaxClearSec },
		Callback = function(value213)
			config.BossOptMaxClearSec = math.clamp(tonumber(value213) or 2.0, 1.0, 12)
		end,
	})
	wrapConfigControlsResult2:Section({ Title = "🚀 One-Click Gem Engine & Rescout" })
	wrapConfigControlsResult2:Button({
		Title = "🔥 ONE-CLICK: MAX GEM/SEC ENGINE (เปิดเซ็ตปั๊มเพชรไวสุดในโลก)",
		Desc = "เปิดครบทุกตัวคูณ: 0s Wave Loop + Optimal Lock (ดรอปเวฟ 1 หาจุดไวสุดอัตโนมัติ) + Gem Ramen + Extra Pets + 45K Bond + Auto Claim/Bags",
		Callback = function()
			profileManager.isBatchApplying = true
			local entries69 = {
				AutoMaxLegalSpeed = true,
				AutoSpecialSync = true,
				AutoGearAbility = true,
				SmartTarget = true,
				BossWaveKillLoop = true,
				BossWaveLoopMode = "🎯 Auto Optimal Gems/sec (ล็อคเวฟเพชร/วิสูงสุดอัตโนมัติ)",
				BossWaveLoopMinWave = 1,
				ImmortalAntiWipe = true,
				AutoBondRotate = true,
				AutoClaimAll = true,
				AutoOpenBags = true,
				AutoGemRamen = true,
				AutoSellExtras = true,
			}
			for index71, entries69Entry in pairs(entries69) do
				profileManager.setKeyAndUI(index71, entries69Entry)
			end
			profileManager.isBatchApplying = false
			profileManager.scheduleAutoSave()
			automation.requestOptRescout()
			uiLibrary._Notify(
				"🔥 Max Gem/Sec Engine",
				"เปิดครบทุกโหมดปั๊มเพชรแล้ว (สแกนหาเวฟที่ไวและคุ้มสุดให้อัตโนมัติ)!",
				3.5
			)
		end,
	})
	wrapConfigControlsResult2:Button({
		Title = "🔄 Reset Optimal Wave Lock (สแกนหาเวฟเพชร/วิสูงสุดใหม่)",
		Callback = function()
			automation.requestOptRescout()
			uiLibrary._Notify(
				"Optimal Wave Reset",
				"รีเซ็ตการล็อคเวฟแล้ว จะสแกนหาเวฟที่ Gems/sec สูงที่สุดใหม่",
				2.5
			)
		end,
	})
end
do
	wrapConfigControlsResult3:Section({ Title = "📖 Auto Story" })
	wrapConfigControlsResult3:Toggle({
		Title = "Auto Story Farm (ลงด่านเนื้อเรื่องอัตโนมัติ)",
		Default = config.AutoStory,
		Callback = function() end,
	})
	wrapConfigControlsResult3:Dropdown({
		Title = "Story Mode Strategy (โหมดการเลือกด่าน Story)",
		Values = { "Push Highest Unlocked", "Repeat Selected Stage" },
		Value = config.StoryMode,
		Callback = function(value214)
			config.StoryMode = value214
		end,
	})
	wrapConfigControlsResult3:Dropdown({
		Title = "Story Chapter (เลือก Chapter)",
		Values = options.storyChapters,
		Value = config.StoryChapter,
		Callback = function(value215)
			config.StoryChapter = value215
		end,
	})
	wrapConfigControlsResult3:Slider({
		Title = "Story Stage (เลือก Stage 1-5)",
		Step = 1,
		Value = { Min = 1, Max = 5, Default = config.StoryStage },
		Callback = function(value216)
			config.StoryStage = math.floor(tonumber(value216) or 1)
		end,
	})
	wrapConfigControlsResult3:Dropdown({
		Title = "Story Difficulty (ความยาก Story)",
		Values = options.storyDiffs,
		Value = config.StoryDifficulty,
		Callback = function(value217)
			config.StoryDifficulty = value217
		end,
	})
	wrapConfigControlsResult3:Toggle({
		Title = "Auto Story Server Auto-Push (ซิงค์ Auto-Story ของเกม)",
		Default = config.AutoStoryServerAuto,
		Callback = function(value218)
			fireRemote("Setting", "storyAuto", value218)
		end,
	})
	wrapConfigControlsResult3:Button({
		Title = "▶️ Enter Infinite Mode (สลับกลับโหมด Infinite)",
		Callback = function()
			invokeRemote("Story", "leave")
			setActionStatus("Left Story -> Infinite Mode")
		end,
	})
	wrapConfigControlsResult3:Button({
		Title = "⚡ Speed Run Selected Chapter (ลง Speed Run ด่านที่เลือก)",
		Callback = function()
			local value97 = options.storyChapterByLabel[config.StoryChapter] or 1
			local value98 = options.storyDiffByName[config.StoryDifficulty] or 1
			local story3 = (modules.Story and modules.Story.PerChapter) or 5
			local invokeRemoteResult30, record50 = invokeRemote("Story", "run", (value97 - 1) * story3 + 1, value98)
			local invokeRemoteResult302 = (
				invokeRemoteResult30
				and type(record50) == "table"
				and (record50.ok and "เริ่ม Speed Run แล้ว!" or record50.msg)
			) or "ไม่สามารถเริ่มได้"
			uiLibrary._Notify("Speed Run", tostring(invokeRemoteResult302), 2.5)
		end,
	})
	wrapConfigControlsResult3:Section({ Title = "🏯 Auto Dungeon & Perfect Solver" })
	wrapConfigControlsResult3:Toggle({
		Title = "Auto Enter Dungeon Loop (เข้าดันเจี้ยนอัตโนมัติ)",
		Default = config.AutoDungeonLoop,
		Callback = function() end,
	})
	wrapConfigControlsResult3:Dropdown({
		Title = "Dungeon Enter Mode (วิธีเข้าดันเจี้ยน)",
		Values = { "Play Solo", "Join Open Party -> Else Solo" },
		Value = config.DungeonEnterMode,
		Callback = function(value219)
			config.DungeonEnterMode = value219
		end,
	})
	wrapConfigControlsResult3:Toggle({
		Title = "Dungeon Perfect Combat Solver (ออโต้สกิล + Perfect Hit & Dodge 100%)",
		Default = config.AutoDungeonPerfectCombat,
		Callback = function() end,
	})
	wrapConfigControlsResult3:Toggle({
		Title = "Dungeon Auto-Pick Best Blessing (เลือกการ์ดบัพ/พาสซีฟอัตโนมัติ)",
		Default = config.AutoDungeonPickChoice,
		Callback = function() end,
	})
	wrapConfigControlsResult3:Dropdown({
		Title = "Blessing Priority (ลำดับเลือกบัพในดัน)",
		Values = { "Heal Low HP -> Revive -> Power Surge -> Attack", "Aggressive Cursed Pact First" },
		Value = config.DungeonChoicePriority,
		Callback = function(value220)
			config.DungeonChoicePriority = value220
		end,
	})
	wrapConfigControlsResult3:Button({
		Title = "🗡️ Start Solo Dungeon Now (เข้าดันคนเดียวทันที)",
		Callback = function()
			invokeRemote("Dungeon", "solo")
			setActionStatus("Started Solo Dungeon")
		end,
	})
	wrapConfigControlsResult3:Section({ Title = "👹 Raid, Boss Rush, Elem Rush, World Boss & Arena" })
	wrapConfigControlsResult3:Toggle({
		Title = "Auto Boss Rush (ลง Boss Rush อัตโนมัติเมื่อคูลดาวน์พร้อม)",
		Default = config.AutoBossRush,
		Callback = function() end,
	})
	wrapConfigControlsResult3:Toggle({
		Title = "Auto Continue Boss Rush (ซิงค์เล่นต่อ Boss Rush)",
		Default = config.AutoBossRushContinue,
		Callback = function(value221)
			fireRemote("Setting", "opt", { "rushAuto", value221 })
		end,
	})
	wrapConfigControlsResult3:Toggle({
		Title = "Auto Elemental Rush (ลงบอสธาตุอัตโนมัติ)",
		Default = config.AutoElemRush,
		Callback = function() end,
	})
	wrapConfigControlsResult3:Dropdown({
		Title = "Elemental Rush Boss (เลือกบอสธาตุ)",
		Values = options.elemBosses,
		Value = config.ElemRushBoss,
		Callback = function(value222)
			config.ElemRushBoss = value222
		end,
	})
	wrapConfigControlsResult3:Button({
		Title = "⚡ Auto Build Elemental Team (จัดทีมธาตุชนะทางอัตโนมัติ)",
		Callback = function()
			local value99 = options.elemBossByLabel[config.ElemRushBoss] or "er_puck"
			local elemRush = modules.ElemRush and modules.ElemRush.Bosses and modules.ElemRush.Bosses[value99]
			local elemRush2 = elemRush and elemRush.weak or nil
			if not elemRush2 then
				uiLibrary._Notify("Elem Team", "ไม่พบธาตุที่ต้องใช้", 2.5)
				return
			end
			local playerData15 = getPlayerData()
			local entries70 = {}
			for index72 in pairs(playerData15.owned or {}) do
				if
					modules.Elements
					and type(modules.Elements.Of) == "function"
					and modules.Elements.Of(index72) == elemRush2
				then
					table.insert(entries70, { key = index72, power = automation.getUnitPower(playerData15, index72) })
				end
			end
			table.sort(entries70, function(record51, record52)
				return record51.power > record52.power
			end)
			local defs9 = (modules.Defs and modules.Defs.TeamSize) or 4
			local entries71 = {}
			for index73 = 1, math.min(defs9, #entries70) do
				table.insert(entries71, entries70[index73].key)
			end
			if #entries71 > 0 then
				fireRemote("SetTeam", entries71)
				setActionStatus("Equipped " .. #entries71 .. "x " .. tostring(elemRush2) .. " units")
				uiLibrary._Notify(
					"Elem Team",
					"จัดทีมธาตุ "
						.. tostring(elemRush2):upper()
						.. " จำนวน "
						.. #entries71
						.. " ตัวแล้ว!",
					2.5
				)
			else
				uiLibrary._Notify(
					"Elem Team",
					"คุณไม่มีตัวละครธาตุ " .. tostring(elemRush2):upper(),
					2.5
				)
			end
		end,
	})
	wrapConfigControlsResult3:Toggle({
		Title = "Auto Raid Boss (ลง Raid อัตโนมัติ)",
		Default = config.AutoRaid,
		Callback = function() end,
	})
	wrapConfigControlsResult3:Dropdown({
		Title = "Raid Boss (เลือกบอส Raid)",
		Values = options.raidBosses,
		Value = config.RaidBoss,
		Callback = function(value223)
			config.RaidBoss = value223
		end,
	})
	wrapConfigControlsResult3:Dropdown({
		Title = "Raid Difficulty (ความยาก Raid)",
		Values = options.raidDiffs,
		Value = config.RaidDifficulty,
		Callback = function(value224)
			config.RaidDifficulty = value224
		end,
	})
	wrapConfigControlsResult3:Dropdown({
		Title = "Raid Enter Mode (วิธีเข้า Raid)",
		Values = { "Play Solo", "Join Open Party -> Else Solo" },
		Value = config.RaidEnterMode,
		Callback = function(value225)
			config.RaidEnterMode = value225
		end,
	})
	wrapConfigControlsResult3:Toggle({
		Title = "Auto Join World Boss When Live (ตี World Boss ทันทีที่เกิด)",
		Default = config.AutoWorldBoss,
		Callback = function() end,
	})
	wrapConfigControlsResult3:Toggle({
		Title = "Auto Accept Secret Boss Offer (รับท้าบอสลับทันทีเมื่อโผล่)",
		Default = config.AutoSecretAccept,
		Callback = function() end,
	})
	wrapConfigControlsResult3:Toggle({
		Title = "Auto Arena PvP (ลง Arena หาคู่ต่อสู้อัตโนมัติ)",
		Default = config.AutoArena,
		Callback = function() end,
	})
	wrapConfigControlsResult3:Toggle({
		Title = "Auto Guild Boss Start & Claim (เริ่มตีและรับรางวัลบอสกิลด์)",
		Default = config.AutoGuildBoss,
		Callback = function() end,
	})
	wrapConfigControlsResult3:Button({
		Title = "🎯 Fight Training Dummy (ตีหุ่นซ้อมทดสอบดาเมจ)",
		Callback = function()
			invokeRemote("Social", "dummy")
			setActionStatus("Started Training Dummy")
		end,
	})
end
local value100 = nil
do
	do
		wrapConfigControlsResult4:Section({
			Title = "📊 Auto Loop Status & Main Control (แยกอิสระจากโหมดปกติ)",
		})
		value100 = wrapConfigControlsResult4:Paragraph({
			Title = "Auto Loop Queue Monitor",
			Desc = autoLoop.formatStatusText(),
		})
		autoLoop.rt.onStatusChanged = function()
			if value100 and value100.SetDesc then
				pcall(value100.SetDesc, value100, autoLoop.formatStatusText())
			end
		end
		wrapConfigControlsResult4:Toggle({
			Title = "Enable Auto Loop (เปิดระบบ Auto Loop แยกอิสระ)",
			Default = config.AutoLoopEnabled,
			Callback = function(value226)
				autoLoop.rt.emptyNotified = false
				autoLoop.rt.inFlight = nil
				autoLoop.rt.storyOwnedStep = nil
				do
					autoLoop.rt.leavingUntil = 0
					autoLoop.rt.storyTransitioningUntil = 0
					if not value226 then
						autoLoop.restoreElemTeamIfSaved()
						autoLoop.rt.statusText = "Idle (Stopped)"
						setActionStatus("Auto Loop Stopped")
					else
						local normalizeQueueResult5 = autoLoop.normalizeQueue()
						autoLoop.rt.statusText = (#normalizeQueueResult5 > 0)
								and string.format("Starting Step %d/%d...", autoLoop.rt.stepIdx, #normalizeQueueResult5)
							or "Queue Empty — Add modes below!"
						setActionStatus("Auto Loop Enabled (" .. #normalizeQueueResult5 .. " steps)")
					end
					autoLoop.notifyUI()
				end
			end,
		})
		wrapConfigControlsResult4:Toggle({
			Title = "Repeat Cycle Forever (วนลูปซ้ำเรื่อยๆ เมื่อครบคิว)",
			Default = config.AutoLoopRepeatCycle,
			Callback = function() end,
		})
		wrapConfigControlsResult4:Toggle({
			Title = "Skip Unavailable / Cooldown Mode (ข้ามโหมดที่ติดคูลดาวน์อัตโนมัติ)",
			Default = config.AutoLoopSkipUnavailable,
			Callback = function() end,
		})
		wrapConfigControlsResult4:Toggle({
			Title = "Auto Leave Story When Rounds Finish (ออกจาก Story อัตโนมัติเมื่อครบรอบ)",
			Default = config.AutoLoopAutoLeaveStory,
			Callback = function() end,
		})
		wrapConfigControlsResult4:Section({
			Title = "➕ Build Loop Queue (เลือกโหมด + จำนวนรอบที่ต้องการ)",
		})
		wrapConfigControlsResult4:Dropdown({
			Title = "Loop Mode To Add (เลือกโหมดที่จะเพิ่มเข้าคิว)",
			Values = autoLoop.MODE_OPTIONS,
			Value = config.LoopDraftMode,
			Callback = function(value227)
				config.LoopDraftMode = value227
			end,
		})
		wrapConfigControlsResult4:Slider({
			Title = "Rounds Per Step (จำนวนรอบที่ลงต่อชุด)",
			Step = 1,
			Value = { Min = 1, Max = 50, Default = config.LoopDraftRounds },
			Callback = function(value228)
				config.LoopDraftRounds = math.max(1, math.floor(tonumber(value228) or 1))
			end,
		})
		wrapConfigControlsResult4:Button({
			Title = "➕ Add Mode To Loop Queue (เพิ่มเข้าคิวตามจำนวนรอบ)",
			Callback = function()
				local addStepResult = autoLoop.addStep(config.LoopDraftMode, config.LoopDraftRounds)
				if value100 and value100.SetDesc then
					pcall(value100.SetDesc, value100, autoLoop.formatStatusText())
				end
				uiLibrary._Notify(
					"🔁 Added Loop Step #" .. addStepResult,
					tostring(config.LoopDraftMode) .. " x" .. tostring(config.LoopDraftRounds) .. " รอบ",
					2.5
				)
			end,
		})
		wrapConfigControlsResult4:Button({
			Title = "↩️ Remove Last Step (ลบชุดล่าสุดออกจากคิว)",
			Callback = function()
				autoLoop.removeLast()
				if value100 and value100.SetDesc then
					pcall(value100.SetDesc, value100, autoLoop.formatStatusText())
				end
			end,
		})
		wrapConfigControlsResult4:Button({
			Title = "⏭️ Skip To Next Step Now (ข้ามไปชุดถัดไปทันที)",
			Callback = function()
				autoLoop.advanceStep("Manual Loop Skip")
				if value100 and value100.SetDesc then
					pcall(value100.SetDesc, value100, autoLoop.formatStatusText())
				end
			end,
		})
		wrapConfigControlsResult4:Button({
			Title = "🔄 Reset Round Progress Counter (รีเซ็ตตัวนับรอบเป็น Step 1)",
			Callback = function()
				autoLoop.resetCounters()
				if value100 and value100.SetDesc then
					pcall(value100.SetDesc, value100, autoLoop.formatStatusText())
				end
			end,
		})
		wrapConfigControlsResult4:Button({
			Title = "🗑️ Clear All Loop Queue (ล้างคิวทั้งหมด)",
			Callback = function()
				autoLoop.clearQueue()
				if value100 and value100.SetDesc then
					pcall(value100.SetDesc, value100, autoLoop.formatStatusText())
				end
			end,
		})
		wrapConfigControlsResult4:Section({
			Title = "⚡ Quick Loop Presets (จัดคิวสำเร็จรูป 1 คลิก)",
		})
		wrapConfigControlsResult4:Button({
			Title = "🔥 Preset: Grind Cycle (Dungeon 3x -> Raid 3x -> Story 5x)",
			Callback = function()
				do
					autoLoop.clearQueue()
					autoLoop.addStep("🏯 Dungeon (ดันเจี้ยน)", 3)
					autoLoop.addStep("👹 Raid Boss (เรดบอส)", 3)
					autoLoop.addStep("📖 Story (เนื้อเรื่อง)", 5)
					if value100 and value100.SetDesc then
						pcall(value100.SetDesc, value100, autoLoop.formatStatusText())
					end
					uiLibrary._Notify(
						"🔁 Preset Loaded",
						"โหลดคิว Grind Cycle (Dungeon x3 -> Raid x3 -> Story x5) แล้ว!",
						3
					)
				end
			end,
		})
		wrapConfigControlsResult4:Button({
			Title = "⚡ Preset: Daily Clear (BossRush 1x -> ElemRush 2x -> Guild 1x -> Arena 5x -> Dungeon 3x)",
			Callback = function()
				autoLoop.clearQueue()
				autoLoop.addStep("🌀 Boss Rush (บอสรัช)", 1)
				autoLoop.addStep("⚡ Elemental Rush (บอสธาตุ)", 2)
				autoLoop.addStep("🏰 Guild Boss (บอสกิลด์)", 1)
				do
					autoLoop.addStep("⚔️ Arena PvP (อารีน่า)", 5)
					autoLoop.addStep("🏯 Dungeon (ดันเจี้ยน)", 3)
					if value100 and value100.SetDesc then
						pcall(value100.SetDesc, value100, autoLoop.formatStatusText())
					end
					uiLibrary._Notify(
						"🔁 Preset Loaded",
						"โหลดคิว Daily Clear ครบทุกโหมดแล้ว!",
						3
					)
				end
			end,
		})
		wrapConfigControlsResult4:Section({
			Title = "🎯 Loop Step Target Settings (ตั้งค่าด่าน/บอสเฉพาะของ Auto Loop)",
		})
		wrapConfigControlsResult4:Dropdown({
			Title = "Loop Dungeon Enter Mode (วิธีเข้าดันเจี้ยนเฉพาะของ Loop)",
			Values = { "Play Solo", "Join Open Party -> Else Solo" },
			Value = config.LoopDungeonEnterMode,
			Callback = function(value229)
				config.LoopDungeonEnterMode = value229
			end,
		})
		wrapConfigControlsResult4:Dropdown({
			Title = "Loop Story Strategy (กลยุทธ์ Story เฉพาะของ Loop)",
			Values = { "Push Highest Unlocked", "Repeat Selected Stage" },
			Value = config.LoopStoryMode,
			Callback = function(value230)
				config.LoopStoryMode = value230
			end,
		})
		wrapConfigControlsResult4:Dropdown({
			Title = "Loop Story Chapter (เลือก Chapter เฉพาะของ Loop)",
			Values = options.storyChapters,
			Value = config.LoopStoryChapter,
			Callback = function(value231)
				config.LoopStoryChapter = value231
			end,
		})
		wrapConfigControlsResult4:Slider({
			Title = "Loop Story Stage (เลือก Stage 1-5 เฉพาะของ Loop)",
			Step = 1,
			Value = { Min = 1, Max = 5, Default = config.LoopStoryStage },
			Callback = function(value234)
				config.LoopStoryStage = math.floor(tonumber(value234) or 1)
			end,
		})
		wrapConfigControlsResult4:Dropdown({
			Title = "Loop Story Difficulty (ความยาก Story เฉพาะของ Loop)",
			Values = options.storyDiffs,
			Value = config.LoopStoryDifficulty,
			Callback = function(value235)
				config.LoopStoryDifficulty = value235
			end,
		})
		wrapConfigControlsResult4:Dropdown({
			Title = "Loop Raid Boss (เลือกบอส Raid เฉพาะของ Loop)",
			Values = options.raidBosses,
			Value = config.LoopRaidBoss,
			Callback = function(value236)
				config.LoopRaidBoss = value236
			end,
		})
		wrapConfigControlsResult4:Dropdown({
			Title = "Loop Raid Difficulty (ความยาก Raid เฉพาะของ Loop)",
			Values = options.raidDiffs,
			Value = config.LoopRaidDifficulty,
			Callback = function(value237)
				config.LoopRaidDifficulty = value237
			end,
		})
		wrapConfigControlsResult4:Dropdown({
			Title = "Loop Raid Enter Mode (วิธีเข้า Raid เฉพาะของ Loop)",
			Values = { "Play Solo", "Join Open Party -> Else Solo" },
			Value = config.LoopRaidEnterMode,
			Callback = function(value238)
				config.LoopRaidEnterMode = value238
			end,
		})
		wrapConfigControlsResult4:Dropdown({
			Title = "Loop Elem Rush Boss (เลือกบอสธาตุเฉพาะของ Loop)",
			Values = options.elemBosses,
			Value = config.LoopElemRushBoss,
			Callback = function(value239)
				config.LoopElemRushBoss = value239
			end,
		})
		wrapConfigControlsResult4:Toggle({
			Title = "Loop Auto Elemental Counter Team (จัดทีมธาตุชนะทางอัตโนมัติตอนลงบอสธาตุ)",
			Default = config.AutoLoopElemTeam,
			Callback = function() end,
		})
	end
	do
		wrapConfigControlsResult5:Section({ Title = "🎰 Auto Summon / Banners" })
		wrapConfigControlsResult5:Toggle({
			Title = "Auto Summon / Roll (สุ่มตัวละครอัตโนมัติ)",
			Default = config.AutoSummon,
			Callback = function() end,
		})
		wrapConfigControlsResult5:Dropdown({
			Title = "Banner (เลือกตู้กาชา)",
			Values = options.banners,
			Value = config.SummonBanner,
			Callback = function(value252)
				config.SummonBanner = value252
			end,
		})
		wrapConfigControlsResult5:Dropdown({
			Title = "Roll Amount (จำนวนครั้งต่อรอบ)",
			Values = { "1x", "10x", "50x" },
			Value = config.SummonCount,
			Callback = function(value253)
				config.SummonCount = value253
			end,
		})
		wrapConfigControlsResult5:Toggle({
			Title = "Fast Skip Reveal Animation (ข้ามแอนิเมชันเปิดตู้)",
			Default = config.SkipSummonAnim,
			Callback = function(value254)
				fireRemote("Setting", "opt", { "skipSummon", value254 })
			end,
		})
		wrapConfigControlsResult5:Slider({
			Title = "Min Gems Reserve (เก็บเพชรสำรองขั้นต่ำ)",
			Step = 500,
			Value = { Min = 0, Max = 50000, Default = config.MinGemsReserve },
			Callback = function(value255)
				config.MinGemsReserve = math.floor(tonumber(value255) or 0)
			end,
		})
		wrapConfigControlsResult5:Toggle({
			Title = "Auto Claim Free 10x Pull (กดสุ่มฟรี 10 โรลเมื่อครบเวลา)",
			Default = config.AutoClaimFreePull,
			Callback = function() end,
		})
		wrapConfigControlsResult5:Section({ Title = "👥 Team Power & Upgrades" })
		wrapConfigControlsResult5:Button({
			Title = "🏆 Equip Best Team (ใส่ตัวละครพลังสูงสุด 4 ตัว)",
			Callback = function()
				local equipBestTeamResult = automation.equipBestTeam()
				uiLibrary._Notify(
					"Best Team",
					"จัดทีมพลังสูงสุด "
						.. equipBestTeamResult
						.. " ตัวเรียบร้อย!",
					2.5
				)
			end,
		})
		wrapConfigControlsResult5:Button({
			Title = "🔥 Feed All Eligible Dupes Now (กินตัวซ้ำอัพเกรด)",
			Callback = function()
				local playerData17 = getPlayerData()
				local count14 = 0
				for index77, dupe in pairs(playerData17.dupes or {}) do
					if (tonumber(dupe) or 0) > 0 then
						local invokeRemoteResult34, record56 = invokeRemote("Level", "dupe", index77)
						if invokeRemoteResult34 and type(record56) == "table" and record56.ok then
							count14 = count14 + 1
						end
						task.wait(0.06)
					end
				end
				uiLibrary._Notify("Dupes", "Feed Dupes สำเร็จ " .. count14 .. " ตัว!", 2.5)
			end,
		})
		wrapConfigControlsResult5:Toggle({
			Title = "Auto Feed Duplicate Units (กินตัวซ้ำอัพเกรดอัตโนมัติ)",
			Default = config.AutoFeedDupes,
			Callback = function() end,
		})
		wrapConfigControlsResult5:Toggle({
			Title = "Auto Feed XP Scrolls To Team (ใช้ใบ EXP อัพเวลทีม)",
			Default = config.AutoFeedScrolls,
			Callback = function() end,
		})
		wrapConfigControlsResult5:Dropdown({
			Title = "Scroll Feed Target (เป้าหมายใบ EXP)",
			Values = { "Weakest Active Team Member", "Team Leader (Slot 1)", "All Active Team" },
			Value = config.ScrollTargetMode,
			Callback = function(value256)
				config.ScrollTargetMode = value256
			end,
		})
		wrapConfigControlsResult5:Toggle({
			Title = "Auto Evolve Eligible Team Units (ปลุกพลังตัวละครทีมที่พร้อม)",
			Default = config.AutoEvolveTeam,
			Callback = function() end,
		})
		wrapConfigControlsResult5:Section({ Title = "📋 Team Slots, Bond & Medals" })
		local number59 = 1
		wrapConfigControlsResult5:Dropdown({
			Title = "Team Slot (เลือกสล็อตทีม 1-5)",
			Values = { "Slot 1", "Slot 2", "Slot 3", "Slot 4", "Slot 5" },
			Value = "Slot 1",
			Callback = function(value257)
				number59 = tonumber(tostring(value257):match("%d+")) or 1
			end,
		})
		wrapConfigControlsResult5:Button({
			Title = "🔄 Switch To Selected Team Slot",
			Callback = function()
				if modules.UI and type(modules.UI.UseTeamSlot) == "function" then
					pcall(modules.UI.UseTeamSlot, number59)
				else
					fireRemote("TeamSlot", number59)
				end
				uiLibrary._Notify("Team Slot", "สลับไปยัง Team Slot " .. number59, 2)
			end,
		})
		wrapConfigControlsResult5:Button({
			Title = "💾 Save Current Team To Selected Slot",
			Callback = function()
				local playerData18 = getPlayerData()
				if type(playerData18.team) == "table" and #playerData18.team > 0 then
					fireRemote("TeamSave", number59, table.clone(playerData18.team))
					uiLibrary._Notify(
						"Team Save",
						"บันทึกทีมปัจจุบันลง Slot "
							.. number59
							.. " แล้ว!",
						2.5
					)
				end
			end,
		})
		wrapConfigControlsResult5:Button({
			Title = "💖 Set Bond Focus On Team Slot 1 Leader",
			Callback = function()
				local playerData19 = getPlayerData()
				local team2 = playerData19.team and playerData19.team[1]
				if team2 then
					local invokeRemoteResult35, record57 = invokeRemote("Bond", "focus", team2)
					local invokeRemoteResult352 = (
						invokeRemoteResult35
						and type(record57) == "table"
						and (
							record57.ok
								and ("ตั้งค่า Bond กับ " .. tostring(team2) .. " สำเร็จ!")
							or record57.msg
						)
					) or "ล้มเหลว"
					uiLibrary._Notify("Bond Focus", tostring(invokeRemoteResult352), 2.5)
				end
			end,
		})
		wrapConfigControlsResult5:Toggle({
			Title = "💖 Auto Bond 45K-Gem Rotator (สลับตัวอัป Bond 1500 อัตโนมัติ)",
			Desc = "เมื่อตัวที่โฟกัสถึง Bond 1500 (Lv.10) จะสลับไปตัวต่อไปที่ยังไม่ครบให้อัตโนมัติ (เก็บ 45,000 เพชร/ตัว)",
			Default = config.AutoBondRotate,
			Callback = function(value258)
				if value258 then
					task.spawn(automation.stepAutoBondRotate)
				end
			end,
		})
		wrapConfigControlsResult5:Button({
			Title = "🏅 Craft Evolution Medal For Team Units (คราฟท์เหรียญปลุกพลัง)",
			Callback = function()
				local playerData20 = getPlayerData()
				local count15 = 0
				for index78, teamEntry3 in ipairs(playerData20.team or {}) do
					if not (playerData20.evo and playerData20.evo[teamEntry3]) then
						local invokeRemoteResult36, record58 = invokeRemote("Evolve", teamEntry3, "craftmedal")
						if invokeRemoteResult36 and type(record58) == "table" and record58.ok then
							count15 = count15 + 1
						end
						task.wait(0.15)
					end
				end
				uiLibrary._Notify(
					"Craft Medals",
					"คราฟท์เหรียญสำเร็จ " .. count15 .. " ตัว",
					2.5
				)
			end,
		})
	end
	do
		wrapConfigControlsResult6:Section({ Title = "⚔️ Equipment & Blacksmith" })
		wrapConfigControlsResult6:Button({
			Title = "🛡️ Equip Best Gear Now (ใส่เกียร์ดีสุดให้ทีมตอนนี้)",
			Callback = function()
				local equipBestGearOnTeamResult = automation.equipBestGearOnTeam()
				uiLibrary._Notify(
					"Best Gear",
					"อัปเดตเกียร์ดีสุด "
						.. equipBestGearOnTeamResult
						.. " ชิ้น!",
					2.5
				)
			end,
		})
		wrapConfigControlsResult6:Toggle({
			Title = "Auto Equip Best Gear On Team (สวมใส่เกียร์ดีสุดให้ทีม)",
			Default = config.AutoEquipBestGear,
			Callback = function(value244)
				if value244 then
					automation.equipBestGearOnTeam()
				end
			end,
		})
		wrapConfigControlsResult6:Toggle({
			Title = "Auto Upgrade Equipped Gear (ตีบวกเกียร์ที่สวมใส่อยู่)",
			Default = config.AutoUpgradeTeamGear,
			Callback = function() end,
		})
		wrapConfigControlsResult6:Toggle({
			Title = "Auto Salvage Weak Gear (ย่อยเกียร์กากรับ Ore อัตโนมัติ)",
			Default = config.AutoSalvageGear,
			Callback = function() end,
		})
		wrapConfigControlsResult6:Dropdown({
			Title = "Salvage Max Rarity (ย่อยระดับไม่เกิน)",
			Values = { "Common (<= 1)", "Epic (<= 3)", "Legendary (<= 4)" },
			Value = config.SalvageMaxRarity,
			Callback = function(value245)
				config.SalvageMaxRarity = value245
			end,
		})
		wrapConfigControlsResult6:Button({
			Title = "✨ Auto Reforge Equipped Gear (รีฟอร์จหาออฟ S+ ให้ทีม)",
			Callback = function()
				task.spawn(function()
					local playerData16 = getPlayerData()
					local count13 = 0
					for index75, equipEntry2 in pairs(playerData16.equip or {}) do
						if type(equipEntry2) == "table" then
							for index76, equipEntry2Entry in pairs(equipEntry2) do
								local invokeRemoteResult33, record55 =
									invokeRemote("Gear", "autoreforge", { equipEntry2Entry, "S" })
								if invokeRemoteResult33 and type(record55) == "table" and record55.ok then
									count13 = count13 + 1
									invokeRemote("Gear", "take")
								end
								task.wait(0.25)
							end
						end
					end
					uiLibrary._Notify(
						"Reforge",
						"รีฟอร์จเกียร์ในทีมแล้ว "
							.. count13
							.. " ครั้ง",
						2.5
					)
				end)
			end,
		})
		wrapConfigControlsResult6:Section({ Title = "💠 Crests (Auto Reroll & Keep Best)" })
		wrapConfigControlsResult6:Toggle({
			Title = "Auto Replace Lower Rarity Crest (แทนที่ Crest ทันทีถ้าดีกว่า)",
			Desc = "กดเลือก Keep Old / Equip New ให้อัตโนมัติทันทีเวลามีหน้าต่างเปรียบเทียบ Crest เด้งขึ้น กันหน้าต่างเด้งซ้ำไม่หยุด",
			Default = config.AutoCrestKeepBetter,
			Callback = function(value246)
				if value246 then
					task.spawn(automation.stepCrestPopupResolver)
				end
			end,
		})
		wrapConfigControlsResult6:Dropdown({
			Title = "Crest Keep / Equip Rule (เกณฑ์เลือก Keep Old / Equip New)",
			Values = {
				"Higher Rarity or Better Stats (สูงกว่า/สเตตัสดีกว่า -> Equip)",
				"Higher Rarity Only (รับเฉพาะระดับสูงกว่า -> ต่ำ/เท่ากัน Keep Old)",
				"Always Keep Old (กด KEEP OLD ตลอด)",
				"Always Equip New (กด EQUIP NEW ตลอด)",
			},
			Value = config.CrestPopupMode,
			Callback = function(value247)
				config.CrestPopupMode = value247
			end,
		})
		wrapConfigControlsResult6:Toggle({
			Title = "Auto Roll Crest (หมุน Crest หาออฟสูงอัตโนมัติ)",
			Default = config.AutoCrestRoll,
			Callback = function() end,
		})
		wrapConfigControlsResult6:Dropdown({
			Title = "Crest Target Team Slot (เลือกช่องทีมใส่ Crest)",
			Values = { "Team Slot 1", "Team Slot 2", "Team Slot 3", "Team Slot 4" },
			Value = config.CrestTargetSlot,
			Callback = function(value248)
				config.CrestTargetSlot = value248
			end,
		})
		wrapConfigControlsResult6:Dropdown({
			Title = "Crest Min Rarity (ระดับ Crest ขั้นต่ำ)",
			Values = { "Rare (>= 2)", "Epic (>= 3)", "Mythic (>= 4)", "Secret (>= 5)" },
			Value = config.CrestMinRarity,
			Callback = function(value249)
				config.CrestMinRarity = value249
			end,
		})
		wrapConfigControlsResult6:Section({ Title = "🐾 Pets (Hatch, Equip, Fuse, Sell)" })
		wrapConfigControlsResult6:Button({
			Title = "👑 Equip Best Pet Now (ใส่สัตว์เลี้ยงดีสุดตอนนี้)",
			Callback = function()
				local equipBestPetResult = automation.equipBestPet()
				uiLibrary._Notify(
					"Best Pet",
					equipBestPetResult
							and "สวมใส่สัตว์เลี้ยงตัวที่ดีที่สุดแล้ว!"
						or "คุณใส่สัตว์เลี้ยงที่ดีที่สุดอยู่แล้ว",
					2.5
				)
			end,
		})
		wrapConfigControlsResult6:Toggle({
			Title = "Auto Hatch Eggs (ฟักไข่สัตว์เลี้ยงอัตโนมัติ)",
			Default = config.AutoHatchPets,
			Callback = function() end,
		})
		wrapConfigControlsResult6:Dropdown({
			Title = "Egg Type (ประเภทไข่)",
			Values = { "Pet Egg (petEggs)", "Beast Egg (beastEggs)" },
			Value = config.PetEggType,
			Callback = function(value250)
				config.PetEggType = value250
			end,
		})
		wrapConfigControlsResult6:Toggle({
			Title = "Auto Fuse Duplicate Pets (รวมดาวสัตว์เลี้ยงซ้ำอัตโนมัติ)",
			Default = config.AutoFusePets,
			Callback = function() end,
		})
		wrapConfigControlsResult6:Toggle({
			Title = "Auto Sell Weak Pets (ขายสัตว์เลี้ยงกากอัตโนมัติ)",
			Default = config.AutoSellPets,
			Callback = function() end,
		})
		wrapConfigControlsResult6:Dropdown({
			Title = "Sell Pets Max Rarity (ขายระดับไม่เกิน)",
			Values = { "Common (<= 1)", "Rare (<= 2)", "Epic (<= 3)" },
			Value = config.SellPetsMaxRarity,
			Callback = function(value251)
				config.SellPetsMaxRarity = value251
			end,
		})
		wrapConfigControlsResult6:Toggle({
			Title = "Auto Sell Extra Pets Only (ขายเฉพาะตัวซ้ำ เก็บตัวดีสุด/ไชนี่ไว้)",
			Default = config.AutoSellExtras,
			Callback = function() end,
		})
	end
	do
		wrapConfigControlsResult7:Section({ Title = "🎁 Claims, Bags & Codes" })
		wrapConfigControlsResult7:Button({
			Title = "⚡ Claim All Quests, Daily & Achievements Now",
			Callback = function()
				automation.claimEverything()
				uiLibrary._Notify(
					"Claims",
					"รับรางวัลทั้งหมดที่ทำสำเร็จแล้ว!",
					2.5
				)
			end,
		})
		wrapConfigControlsResult7:Toggle({
			Title = "Auto Claim Quests / Daily / Milestones (เคลมเควสและรางวัลทั้งหมด)",
			Default = config.AutoClaimAll,
			Callback = function() end,
		})
		wrapConfigControlsResult7:Toggle({
			Title = "Auto Open Guild & WB Loot Bags (เปิดถุงรางวัลอัตโนมัติ)",
			Default = config.AutoOpenBags,
			Callback = function() end,
		})
		wrapConfigControlsResult7:Input({
			Title = "Promo Code Input (กรอกโค้ด)",
			Placeholder = "พิมพ์โค้ดที่นี่...",
			Value = "",
			Callback = function(value240)
				runtime.customCodeInput = tostring(value240 or "")
			end,
		})
		wrapConfigControlsResult7:Button({
			Title = "🎟️ Redeem Input Code (กดใช้โค้ดที่กรอก)",
			Callback = function()
				local text22 = tostring(runtime.customCodeInput):gsub("^%s+", ""):gsub("%s+$", "")
				if text22 == "" then
					uiLibrary._Notify("Codes", "กรุณากรอกโค้ดก่อน!", 2)
					return
				end
				local invokeRemoteResult31, record53 = invokeRemote("Code", text22)
				local invokeRemoteResult312 = (
					invokeRemoteResult31
					and type(record53) == "table"
					and (record53.ok and ("Redeem สำเร็จ: " .. text22) or record53.msg)
				) or "ล้มเหลว"
				uiLibrary._Notify("Code Redeem", tostring(invokeRemoteResult312), 3)
			end,
		})
		wrapConfigControlsResult7:Button({
			Title = "🎲 Try Common Codes Batch (ลองโค้ดมาตรฐานทั้งหมด)",
			Callback = function()
				task.spawn(function()
					local count12 = 0
					for index74, knownCode in ipairs(options.knownCodes) do
						local invokeRemoteResult32, record54 = invokeRemote("Code", knownCode)
						if invokeRemoteResult32 and type(record54) == "table" and record54.ok then
							count12 = count12 + 1
						end
						task.wait(0.25)
					end
					uiLibrary._Notify(
						"Codes Batch",
						"ลองโค้ดแล้ว (ผ่าน " .. count12 .. " โค้ด)",
						3
					)
				end)
			end,
		})
		wrapConfigControlsResult7:Section({ Title = "🍜 Ramen Kitchen & Buffs" })
		wrapConfigControlsResult7:Dropdown({
			Title = "Ramen Meal (เลือกราเมง)",
			Values = options.ramenMeals,
			Value = config.RamenMealChoice,
			Callback = function(value241)
				config.RamenMealChoice = value241
			end,
		})
		wrapConfigControlsResult7:Toggle({
			Title = "Auto Cook Selected Ramen (ทำราเมงอัตโนมัติเมื่อวัตถุดิบพอ)",
			Default = config.AutoCookRamen,
			Callback = function() end,
		})
		wrapConfigControlsResult7:Toggle({
			Title = "Auto Eat Ramen Buff (กินราเมงรักษาบัพตลอดเวลา)",
			Default = config.AutoEatRamen,
			Callback = function() end,
		})
		wrapConfigControlsResult7:Toggle({
			Title = "🔥 Auto Gem Ramen Smart Stack (+25% Parfait -> +10% Taiyaki)",
			Default = config.AutoGemRamen,
			Callback = function() end,
		})
		wrapConfigControlsResult7:Section({ Title = "🍺 Tavern Expeditions & Token Shops" })
		wrapConfigControlsResult7:Toggle({
			Title = "Auto Tavern Expeditions (ส่งทีมเควส Tavern & รับรางวัลอัตโนมัติ)",
			Default = config.AutoTavern,
			Callback = function() end,
		})
		wrapConfigControlsResult7:Toggle({
			Title = "Auto Buy Guild Token Shop (ซื้อของร้านกิลด์อัตโนมัติ)",
			Default = config.AutoTokenShopGuild,
			Callback = function() end,
		})
		wrapConfigControlsResult7:Toggle({
			Title = "Auto Buy Arena Token Shop (ซื้อของร้านอารีน่าอัตโนมัติ)",
			Default = config.AutoTokenShopArena,
			Callback = function() end,
		})
		wrapConfigControlsResult7:Section({ Title = "🗺️ 2D World Teleports & Quick UIs" })
		local value101 = options.worldZones[1] or "[VILLAGE] Spawn"
		wrapConfigControlsResult7:Dropdown({
			Title = "World 2D Map / NPC Teleport",
			Values = options.worldZones,
			Value = value101,
			Callback = function(value242)
				value101 = value242
			end,
		})
		wrapConfigControlsResult7:Button({
			Title = "🚀 Teleport To Selected 2D Location (วาร์ปไปจุดที่เลือก)",
			Callback = function()
				local value102 = options.worldZoneByLabel[value101]
				if value102 then
					automation.worldTeleportTo(value102.map, value102.x, value102.y)
					uiLibrary._Notify("World Teleport", "วาร์ปไปยัง " .. value101, 2)
				end
			end,
		})
		local text23 = "Story"
		wrapConfigControlsResult7:Dropdown({
			Title = "Select Native Game Menu (เลือกเปิดหน้าต่างเกมจากที่ไหนก็ได้)",
			Values = {
				"Story",
				"Dungeon",
				"Raid",
				"Boss Rush",
				"Elem Rush",
				"Arena",
				"World Boss",
				"Blacksmith",
				"Crests",
				"Pets",
				"Ramen",
				"Tavern",
				"Bond",
				"Token Shop",
				"Auction",
				"Guild",
				"Quests",
				"Daily",
				"Achievements",
				"Auto Sell Gear",
				"Settings",
			},
			Value = text23,
			Callback = function(value243)
				text23 = value243
			end,
		})
		wrapConfigControlsResult7:Button({
			Title = "🪟 Open Selected Native Menu (เปิดหน้าต่างเกมที่เลือก)",
			Callback = function()
				local entries75 = {
					Story = function()
						if modules.StoryUI and modules.StoryUI.Open then
							modules.StoryUI.Open()
						end
					end,
					Dungeon = function()
						if modules.DungeonUI and modules.DungeonUI.Open then
							modules.DungeonUI.Open()
						end
					end,
					Raid = function()
						if modules.RaidUI and modules.RaidUI.Open then
							modules.RaidUI.Open()
						end
					end,
					["Boss Rush"] = function()
						if modules.BossRushUI and modules.BossRushUI.Open then
							modules.BossRushUI.Open()
						end
					end,
					["Elem Rush"] = function()
						if modules.ElemRushUI and modules.ElemRushUI.Open then
							modules.ElemRushUI.Open()
						end
					end,
					Arena = function()
						if modules.ArenaUI and modules.ArenaUI.Open then
							modules.ArenaUI.Open()
						end
					end,
					["World Boss"] = function()
						if modules.WorldBossUI and modules.WorldBossUI.Open then
							modules.WorldBossUI.Open()
						end
					end,
					Blacksmith = function()
						if modules.BlacksmithUI and modules.BlacksmithUI.Open then
							modules.BlacksmithUI.Open()
						end
					end,
					Crests = function()
						if modules.CrestsUI and modules.CrestsUI.Open then
							modules.CrestsUI.Open()
						end
					end,
					Pets = function()
						if modules.PetsUI and modules.PetsUI.Open then
							modules.PetsUI.Open()
						end
					end,
					Ramen = function()
						if modules.RamenUI and modules.RamenUI.Open then
							modules.RamenUI.Open()
						end
					end,
					Tavern = function()
						if modules.TavernUI and modules.TavernUI.Open then
							modules.TavernUI.Open()
						end
					end,
					Bond = function()
						if modules.BondUI and modules.BondUI.Open then
							modules.BondUI.Open()
						end
					end,
					["Token Shop"] = function()
						if modules.TokenShopUI and modules.TokenShopUI.Open then
							modules.TokenShopUI.Open()
						end
					end,
					Auction = function()
						if modules.AuctionUI and modules.AuctionUI.Open then
							modules.AuctionUI.Open()
						end
					end,
					Guild = function()
						if modules.GuildUI and modules.GuildUI.Open then
							modules.GuildUI.Open()
						end
					end,
					Quests = function()
						if modules.Menus and modules.Menus.OpenQuests then
							modules.Menus.OpenQuests()
						end
					end,
					Daily = function()
						if modules.Menus and modules.Menus.OpenDaily then
							modules.Menus.OpenDaily()
						end
					end,
					Achievements = function()
						if modules.Menus and modules.Menus.OpenAchievements then
							modules.Menus.OpenAchievements()
						end
					end,
					["Auto Sell Gear"] = function()
						if modules.Menus and modules.Menus.OpenAutoSell then
							modules.Menus.OpenAutoSell()
						end
					end,
					Settings = function()
						if modules.MoreUI and modules.MoreUI.OpenSettings then
							modules.MoreUI.OpenSettings()
						end
					end,
				}
				if entries75[text23] then
					pcall(entries75[text23])
				end
			end,
		})
	end
end
do
	wrapConfigControlsResult8:Section({ Title = "🛡️ Protection & QoL" })
	wrapConfigControlsResult8:Toggle({
		Title = "Anti-AFK (กันหลุดเกมอัตโนมัติ 24/7)",
		Default = config.AntiAfk,
		Callback = function() end,
	})
	task.spawn(function()
		trackConnection(localPlayer.Idled:Connect(function()
			if isRunning() and config.AntiAfk then
				pcall(function()
					VirtualUser:CaptureController()
					VirtualUser:ClickButton2(Vector2.new())
				end)
			end
		end))
	end)
	wrapConfigControlsResult8:Section({ Title = "🎨 Song Hub Aurora Themes & UI" })
	wrapConfigControlsResult8:Dropdown({
		Title = "UI Color Theme (โทนสีสบายตา)",
		Values = entries52,
		Value = config.UITheme,
		Callback = function(value259)
			if uiLibrary._ThemeEngine then
				uiLibrary._ThemeEngine.ApplyTheme(value259, true)
			end
		end,
	})
	wrapConfigControlsResult8:Dropdown({
		Title = "Animation Effect Style (รูปแบบเอฟเฟกต์)",
		Values = entries53,
		Value = config.UIAnimationStyle,
		Callback = function(value260)
			config.UIAnimationStyle = value260
			if uiLibrary._ThemeEngine then
				uiLibrary._ThemeEngine.UpdateParticles()
			end
		end,
	})
	wrapConfigControlsResult8:Toggle({
		Title = "Smooth Animated Effects (เปิดเอฟเฟกต์เคลื่อนไหว)",
		Default = config.UIBackgroundAnimation,
		Callback = function(value261)
			if uiLibrary._ThemeEngine then
				uiLibrary._ThemeEngine.SetAnimEnabled(value261)
			end
		end,
	})
	wrapConfigControlsResult8:Slider({
		Title = "Animation Speed (ความเร็วการเคลื่อนไหว)",
		Step = 1,
		Value = { Min = 2, Max = 20, Default = config.UIAnimationSpeed },
		Callback = function(value262)
			config.UIAnimationSpeed = tonumber(value262) or 8
		end,
	})
	wrapConfigControlsResult8:Input({
		Title = "UI Toggle Keybind (เช่น RightControl, Insert)",
		Placeholder = config.UIToggleKey,
		Value = config.UIToggleKey,
		Callback = function(value263)
			local resolveKeyCodeResult, value264 = profileManager.resolveKeyCode(value263)
			config.UIToggleKey = value264
			if typeof(uiLibrary.SetToggleKey) == "function" then
				pcall(uiLibrary.SetToggleKey, uiLibrary, resolveKeyCodeResult)
			end
			profileManager.scheduleAutoSave()
		end,
	})
	wrapConfigControlsResult8:Section({ Title = "💾 Config Profiles (Auto-Save)" })
	local paragraphResult = wrapConfigControlsResult8:Paragraph({
		Title = "Profile Status",
		Desc = "Active: " .. tostring(profileManager.selectedProfile) .. " | Auto-Load: " .. tostring(
			profileManager.getAutoLoadProfile()
		),
	})
	local function applyProfileToUi()
		profileManager.isBatchApplying = true
		for index79, registeredControl in pairs(profileManager.RegisteredControls) do
			local value103 = config[index79]
			if value103 ~= nil and registeredControl and registeredControl.elem then
				pcall(function()
					if registeredControl.kind == "Toggle" and registeredControl.elem.Set then
						registeredControl.elem:Set(value103)
					elseif registeredControl.kind == "Slider" and registeredControl.elem.Set then
						registeredControl.elem:Set(value103)
					elseif registeredControl.kind == "Input" and registeredControl.elem.Set then
						registeredControl.elem:Set(tostring(value103))
					elseif registeredControl.kind == "Dropdown" and registeredControl.elem.Select then
						registeredControl.elem:Select(value103)
					end
				end)
				if type(registeredControl.callback) == "function" then
					pcall(
						registeredControl.callback,
						registeredControl.kind == "Input" and tostring(value103) or value103
					)
				end
			end
		end
		do
			profileManager.isBatchApplying = false
			if autoLoop and type(autoLoop.resetCounters) == "function" then
				autoLoop.normalizeQueue()
				autoLoop.resetCounters()
			end
			if paragraphResult and paragraphResult.SetDesc then
				pcall(
					paragraphResult.SetDesc,
					paragraphResult,
					"Active: "
						.. tostring(profileManager.selectedProfile)
						.. " | Auto-Load: "
						.. tostring(profileManager.getAutoLoadProfile())
				)
			end
		end
	end
	local savedProfilesList = profileManager.getSavedProfilesList()
	local dropdownResult = wrapConfigControlsResult8:Dropdown({
		Title = "Select Config Profile",
		Values = savedProfilesList,
		Value = profileManager.selectedProfile,
		Callback = function(value265)
			profileManager.selectedProfile = profileManager.sanitizeProfileName(value265)
			profileManager.inputProfile = profileManager.selectedProfile
		end,
	})
	wrapConfigControlsResult8:Input({
		Title = "Profile Name",
		Placeholder = "default",
		Value = profileManager.inputProfile,
		Callback = function(value266)
			local sanitizeProfileNameResult3 = profileManager.sanitizeProfileName(value266)
			profileManager.inputProfile = sanitizeProfileNameResult3
			profileManager.selectedProfile = sanitizeProfileNameResult3
		end,
	})
	wrapConfigControlsResult8:Button({
		Title = "💾 Save Config Profile",
		Callback = function()
			local sanitizeProfileNameResult4 = profileManager.sanitizeProfileName(
				(profileManager.inputProfile ~= "" and profileManager.inputProfile) or profileManager.selectedProfile
			)
			local saveProfileToDiskResult, value267 = profileManager.saveProfileToDisk(sanitizeProfileNameResult4)
			if saveProfileToDiskResult then
				pcall(function()
					if dropdownResult and dropdownResult.Refresh then
						dropdownResult:Refresh(profileManager.getSavedProfilesList())
					end
				end)
				uiLibrary._Notify(
					"Config",
					"บันทึกโปรไฟล์ '" .. value267 .. "' สำเร็จ!",
					2.5
				)
			end
		end,
	})
	wrapConfigControlsResult8:Button({
		Title = "📂 Load Config Profile",
		Callback = function()
			if profileManager.loadProfileFromDisk(profileManager.selectedProfile) then
				applyProfileToUi()
				uiLibrary._Notify(
					"Config",
					"โหลดโปรไฟล์ '"
						.. profileManager.selectedProfile
						.. "' เรียบร้อย!",
					2.5
				)
			else
				uiLibrary._Notify(
					"Config",
					"ไม่พบโปรไฟล์ '" .. profileManager.selectedProfile .. "'",
					2.5
				)
			end
		end,
	})
	wrapConfigControlsResult8:Toggle({
		Title = "Auto-Load Profile On Startup",
		Default = (profileManager.getAutoLoadProfile() ~= "none"),
		Callback = function(value268)
			if value268 then
				local sanitizeProfileNameResult5 = profileManager.sanitizeProfileName(profileManager.selectedProfile)
				profileManager.setAutoLoadProfile(sanitizeProfileNameResult5)
				profileManager.saveProfileToDisk(sanitizeProfileNameResult5)
			else
				profileManager.setAutoLoadProfile("none")
			end
		end,
	})
	wrapConfigControlsResult8:Section({ Title = "🌐 Server & Script Control" })
	wrapConfigControlsResult8:Button({
		Title = "🔄 Rejoin Current Server",
		Callback = function()
			pcall(function()
				profileManager.saveProfileToDisk(profileManager.selectedProfile)
			end)
			TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, localPlayer)
		end,
	})
	local function cleanup()
		if not runtime.alive then
			return
		end
		runtime.alive = false
		for index80, configEntry2 in pairs(config) do
			if type(configEntry2) == "boolean" then
				config[index80] = false
			end
		end
		fireRemote("Target", nil)
		do
			if modules.Defs and type(runtime.origAfkDue) == "function" then
				modules.Defs.AfkDue = runtime.origAfkDue
			end
			if globalEnv._AnimePixelLegendsRunning == runGeneration then
				globalEnv._AnimePixelLegendsRunning = false
			end
			if _G._AnimePixelLegendsRunning == runGeneration then
				_G._AnimePixelLegendsRunning = false
			end
			for index81, conn in ipairs(runtime.conns) do
				pcall(function()
					conn:Disconnect()
				end)
			end
			runtime.conns = {}
		end
		do
			pcall(function()
				uiLibrary:Destroy()
			end)
			for index82, windGui in ipairs(runtime.windGuis) do
				pcall(function()
					if windGui and windGui.Parent then
						windGui:Destroy()
					end
				end)
			end
			runtime.windGuis = {}
		end
	end
	do
		globalEnv._AplCleanup = cleanup
		_G._AplCleanup = cleanup
	end
	wrapConfigControlsResult8:Button({
		Title = "🛑 Unload Script (ปิดสคริปต์ทั้งหมดสะอาด)",
		Callback = cleanup,
	})
	if profileManager.wasAutoLoaded then
		task.defer(function()
			applyProfileToUi()
			uiLibrary._Notify(
				"📂 Auto-Loaded Config!",
				"โหลดโปรไฟล์ '"
					.. tostring(profileManager.loadedProfile)
					.. "' อัตโนมัติแล้ว",
				3
			)
		end)
	else
		task.defer(function()
			profileManager.saveProfileToDisk(profileManager.selectedProfile)
		end)
	end
end
task.spawn(function()
	local count16 = 0
	while isRunning() do
		local playerData21 = getPlayerData()
		local startedAt10 = os.clock()
		automation.checkImmortalAntiWipe()
		local enabled7 = false
		if config.BossWaveKillLoop and not runtime.bossWaveResetPending and not automation.isInSpecialMode() then
			local wave5 = tonumber(playerData21.wave) or 0
			local defs10 = (modules.Defs and tonumber(modules.Defs.BossEvery)) or 5
			local number63 = math.max(1, tonumber(config.BossWaveLoopMinWave) or 1)
			if wave5 >= number63 and (wave5 % defs10 == 0) then
				if not runtime.bossWaveTargetId or not automation.isFieldUnitAlive(runtime.bossWaveTargetId) then
					runtime.bossWaveTargetId = automation.findFieldBossId()
					runtime.bossWaveNum = wave5
				end
				if runtime.bossWaveTargetId then
					enabled7 = true
					if runtime.lastTargetId ~= runtime.bossWaveTargetId then
						runtime.lastTargetId = runtime.bossWaveTargetId
						fireRemote("Target", runtime.bossWaveTargetId)
					end
				end
			end
		end
		if config.SmartTarget and not enabled7 then
			local pickBestTargetIdResult = automation.pickBestTargetId()
			if pickBestTargetIdResult and pickBestTargetIdResult ~= runtime.lastTargetId then
				runtime.lastTargetId = pickBestTargetIdResult
				fireRemote("Target", pickBestTargetIdResult)
			end
		end
		if config.AutoGearAbility then
			automation.castReadyGearAbilities()
		end
		if
			config.AutoBondRotate
			and not runtime.bondRotatePending
			and (startedAt10 - (runtime.lastBondCheckAt or 0)) >= 2.0
		then
			runtime.lastBondCheckAt = startedAt10
			runtime.bondRotatePending = true
			task.spawn(function()
				pcall(automation.stepAutoBondRotate, getPlayerData())
				runtime.bondRotatePending = false
			end)
		end
		if
			(config.AutoCrestKeepBetter or config.AutoCrestRoll)
			and not runtime.crestResolveBusy
			and (startedAt10 - (runtime.crestLastResolveAt or 0)) >= 0.25
		then
			local value104 = type(playerData21.crestPending) == "table"
			if not value104 then
				local localPlayer3 = localPlayer and localPlayer:FindFirstChild("PlayerGui")
				value104 = localPlayer3 and localPlayer3:FindFirstChild("CrestRoll", true) ~= nil or false
			end
			if value104 then
				task.spawn(automation.stepCrestPopupResolver, playerData21)
			end
		end
		if (startedAt10 - count16) >= 1.5 then
			count16 = startedAt10
			if config.AutoMaxLegalSpeed then
				local defs11 = (modules.Defs and type(modules.Defs.MaxSpeed) == "function")
						and modules.Defs.MaxSpeed(playerData21)
					or 2
				local clock = (modules.Clock and modules.Clock.speed) or playerData21.speed or 1
				if clock ~= defs11 then
					fireRemote("Setting", "speed", defs11)
				end
			end
			if config.AutoSpecialSync and playerData21.auto ~= true then
				fireRemote("Setting", "auto", true)
			end
			if config.AutoWaveResetSync and not runtime.optDropToWave1Pending then
				local opts = (playerData21.opts and tonumber(playerData21.opts.waveReset)) or 0
				if opts ~= config.InfiniteWaveResetAt then
					fireRemote("Setting", "opt", { "waveReset", config.InfiniteWaveResetAt })
				end
			end
		end
		task.wait(0.18)
	end
end)
task.spawn(function()
	while isRunning() do
		local playerData22 = getPlayerData()
		local isInSpecialModeResult3, value269 = automation.isInSpecialMode()
		runtime.modeText = isInSpecialModeResult3 and value269 or "Infinite Wave"
		local startedAt11 = os.clock()
		if modules.Defs and type(modules.Defs.AfkDue) == "function" and not runtime.origAfkDue then
			runtime.origAfkDue = modules.Defs.AfkDue
			modules.Defs.AfkDue = function(value270, value271)
				if isRunning() and config.AntiAfk then
					return false
				end
				return runtime.origAfkDue(value270, value271)
			end
		end
		if not runtime.idledHooked then
			runtime.idledHooked = true
			trackConnection(localPlayer.Idled:Connect(function()
				if isRunning() and config.AntiAfk then
					pcall(function()
						VirtualUser:CaptureController()
						VirtualUser:ClickButton2(Vector2.new())
					end)
				end
			end))
		end
		if config.AntiAfk and (startedAt11 - (runtime.lastAfkPing or 0)) >= 60 then
			runtime.lastAfkPing = startedAt11
			pcall(function()
				VirtualUser:CaptureController()
				VirtualUser:ClickButton2(Vector2.new())
			end)
		end
		if config.AutoLoopEnabled then
			pcall(autoLoop.tick, playerData22, isInSpecialModeResult3, value269)
		elseif not isInSpecialModeResult3 then
			if config.AutoWorldBoss and (startedAt11 - runtime.lastWbViewAt) >= 4 then
				runtime.lastWbViewAt = startedAt11
				local invokeRemoteResult37, record59 = invokeRemote("WorldBoss", "view")
				if invokeRemoteResult37 and type(record59) == "table" and record59.ok then
					runtime.wbCached = record59
					if record59.up and not record59.dead then
						local invokeRemoteResult38, record60 = invokeRemote("WorldBoss", "fight")
						if invokeRemoteResult38 and type(record60) == "table" and record60.ok then
							setActionStatus("Joined World Boss!")
							task.wait(2)
						end
					end
				end
			end
			if config.AutoBossRush and modules.BossRush and type(modules.BossRush.RestLeft) == "function" then
				local restLeftResult2 =
					modules.BossRush.RestLeft(playerData22.rushClearAt, playerData22.now or os.time())
				if restLeftResult2 <= 0 then
					local invokeRemoteResult39, record61 = invokeRemote("Rush", "start", "bijuu")
					if invokeRemoteResult39 and type(record61) == "table" and record61.ok then
						setActionStatus("Started Boss Rush!")
						task.wait(2)
					end
				end
			end
			if config.AutoDungeonLoop then
				local enabled8 = false
				if config.DungeonEnterMode == "Join Open Party -> Else Solo" then
					local invokeRemoteResult40, record62 = invokeRemote("Dungeon", "open")
					if
						invokeRemoteResult40
						and type(record62) == "table"
						and type(record62.list) == "table"
						and record62.list[1]
						and record62.list[1].id
					then
						local invokeRemoteResult41, record63 = invokeRemote("Dungeon", "join", record62.list[1].id)
						if invokeRemoteResult41 and type(record63) == "table" and record63.ok then
							enabled8 = true
						end
					end
				end
				if not enabled8 then
					local invokeRemoteResult42, record64 = invokeRemote("Dungeon", "solo")
					if invokeRemoteResult42 and type(record64) == "table" and record64.ok then
						enabled8 = true
					end
				end
				if enabled8 then
					setActionStatus("Entered Dungeon!")
					task.wait(2)
				end
			end
			if config.AutoElemRush and modules.ElemRush then
				local value105 = options.elemBossByLabel[config.ElemRushBoss] or "er_puck"
				local value106 = (type(modules.ElemRush.WinsLeft) == "function")
						and modules.ElemRush.WinsLeft(playerData22, value105, playerData22.day)
					or 0
				local pets6 = (modules.Pets and type(modules.Pets.Eggs) == "function")
						and modules.Pets.Eggs(playerData22, "ekey")
					or (tonumber(playerData22.elemKeys) or 0)
				if value106 > 0 or pets6 > 0 then
					local invokeRemoteResult43, record65 = invokeRemote("Elem", "start", value105)
					if invokeRemoteResult43 and type(record65) == "table" and record65.ok then
						setActionStatus("Started Elem Rush: " .. tostring(value105))
						task.wait(2)
					end
				end
			end
			if config.AutoRaid then
				local enabled9 = false
				if config.RaidEnterMode == "Join Open Party -> Else Solo" then
					local invokeRemoteResult44, record66 = invokeRemote("Raid", "list")
					local invokeRemoteResult442 = invokeRemoteResult44
							and type(record66) == "table"
							and (record66.parties or record66.list)
						or nil
					if
						type(invokeRemoteResult442) == "table"
						and invokeRemoteResult442[1]
						and invokeRemoteResult442[1].id
					then
						local invokeRemoteResult45, record67 = invokeRemote("Raid", "join", invokeRemoteResult442[1].id)
						if invokeRemoteResult45 and type(record67) == "table" and record67.ok then
							enabled9 = true
							setActionStatus("Joined Raid Party!")
							task.wait(2)
						end
					end
				end
				if not enabled9 then
					local value107 = options.raidBossByLabel[config.RaidBoss] or "raid_gun"
					local value108 = options.raidDiffIdByName[config.RaidDifficulty] or 1
					local invokeRemoteResult46, record68 = invokeRemote("Raid", "create", value108, value107)
					if invokeRemoteResult46 and type(record68) == "table" and record68.ok then
						invokeRemote("Raid", "start")
						setActionStatus("Started Raid: " .. tostring(value107))
						task.wait(2)
					end
				end
			end
			if config.AutoStory and modules.Story then
				local value109 = options.storyDiffByName[config.StoryDifficulty] or 1
				local number64 = 1
				if config.StoryMode == "Push Highest Unlocked" then
					if
						type(modules.Story.DiffUnlocked) == "function"
						and not modules.Story.DiffUnlocked(playerData22, value109)
					then
						value109 = 1
					end
					local value110 = type(modules.Story.Prog) == "function"
							and modules.Story.Prog(playerData22, value109)
						or {}
					for index83 = 1, (modules.Story.Count or 65) do
						if type(modules.Story.Unlocked) == "function" and modules.Story.Unlocked(value110, index83) then
							number64 = index83
						end
					end
				else
					local value111 = options.storyChapterByLabel[config.StoryChapter] or 1
					number64 = (value111 - 1) * (modules.Story.PerChapter or 5)
						+ math.clamp(config.StoryStage or 1, 1, 5)
				end
				local invokeRemoteResult47, record69 = invokeRemote("Story", "start", number64, value109)
				if invokeRemoteResult47 and type(record69) == "table" and record69.ok then
					setActionStatus("Entered Story Stage " .. number64 .. " (Diff " .. value109 .. ")")
					task.wait(2)
				end
			end
			if config.AutoArena then
				local invokeRemoteResult48, record70 = invokeRemote("Arena", "find")
				if
					invokeRemoteResult48
					and type(record70) == "table"
					and record70.ok
					and (tonumber(record70.left) or 0) > 0
					and type(record70.list) == "table"
					and #record70.list > 0
				then
					local value112 = record70.list[1]
					for index84, listEntry3 in ipairs(record70.list) do
						if (tonumber(listEntry3.power) or 9e15) < (tonumber(value112.power) or 9e15) then
							value112 = listEntry3
						end
					end
					if value112 and value112.userId then
						local invokeRemoteResult49, record71 = invokeRemote("Arena", "fight", value112.userId)
						if invokeRemoteResult49 and type(record71) == "table" and record71.ok then
							setActionStatus("Started Arena Match vs " .. tostring(value112.name or value112.userId))
							task.wait(2)
						end
					end
				end
			end
			if config.AutoGuildBoss and type(playerData22.guild) == "string" and playerData22.guild ~= "" then
				invokeRemote("Guild", "bossclaim")
				local invokeRemoteResult50, record72 = invokeRemote("Guild", "bossstart")
				if invokeRemoteResult50 and type(record72) == "table" and record72.ok then
					setActionStatus("Started Guild Boss!")
					task.wait(2)
				end
			end
		end
		task.wait(1.2)
	end
end)
task.spawn(function()
	while isRunning() do
		local playerData23 = getPlayerData()
		local startedAt12 = os.clock()
		if
			config.AutoClaimFreePull
			and (startedAt12 - runtime.lastFreeCheckAt) >= 8
			and modules.Defs
			and type(modules.Defs.FreeLeft) == "function"
		then
			runtime.lastFreeCheckAt = startedAt12
			local bannerUI = (modules.BannerUI and type(modules.BannerUI.Now) == "function" and modules.BannerUI.Now())
				or playerData23.now
				or os.time()
			local freeLeftResult = modules.Defs.FreeLeft(playerData23, bannerUI)
			if type(freeLeftResult) == "number" and freeLeftResult <= 0 then
				local value113 = options.bannerIdByLabel[config.SummonBanner]
				local value114 = (
					not value113
					and modules.BannerUI
					and type(modules.BannerUI.FeaturedNow) == "function"
				)
						and modules.BannerUI.FeaturedNow()
					or nil
				local invokeRemoteResult51, record73 = invokeRemote("Roll", 10, value113, "free", value114, nil)
				if invokeRemoteResult51 and type(record73) == "table" and record73.ok then
					setActionStatus("Claimed Free 10x Summon!")
				end
			end
		end
		if config.AutoSummon then
			local number65 = 10
			if config.SummonCount == "1x" then
				number65 = 1
			elseif config.SummonCount == "50x" then
				number65 = 50
			end
			local defs12 = (modules.Defs and type(modules.Defs.SummonCost) == "function")
					and modules.Defs.SummonCost(playerData23, number65)
				or (number65 * 100)
			local gems = tonumber(playerData23.gems) or 0
			if gems >= (config.MinGemsReserve + defs12) then
				local value115 = options.bannerIdByLabel[config.SummonBanner]
				local value116 = (
					not value115
					and modules.BannerUI
					and type(modules.BannerUI.FeaturedNow) == "function"
				)
						and modules.BannerUI.FeaturedNow()
					or nil
				local bannerUI2 = (modules.BannerUI and type(modules.BannerUI.TierId) == "function")
						and modules.BannerUI.TierId()
					or nil
				local invokeRemoteResult52, record74 =
					invokeRemote("Roll", number65, value115, nil, value116, bannerUI2)
				if invokeRemoteResult52 and type(record74) == "table" and record74.ok then
					setActionStatus("Rolled " .. number65 .. "x (" .. tostring(config.SummonBanner) .. ")")
				end
				local defs13 = (modules.Defs and type(modules.Defs.SummonWait) == "function")
						and modules.Defs.SummonWait(number65)
					or 1.2
				task.wait(math.max(0.6, defs13))
			end
		end
		if config.AutoFeedDupes then
			for index85, dupe2 in pairs(playerData23.dupes or {}) do
				if (tonumber(dupe2) or 0) > 0 then
					invokeRemote("Level", "dupe", index85)
					task.wait(0.08)
				end
			end
		end
		if
			config.AutoFeedScrolls
			and type(playerData23.scrolls) == "table"
			and type(playerData23.team) == "table"
			and #playerData23.team > 0
		then
			for index86, entry5 in ipairs({ "l", "m", "s" }) do
				local value117 = tonumber(playerData23.scrolls[entry5]) or 0
				if value117 > 0 then
					local value118 = playerData23.team[1]
					if config.ScrollTargetMode == "Weakest Active Team Member" then
						local number66 = 999999
						for index87, teamEntry4 in ipairs(playerData23.team) do
							local lv = (playerData23.lv and tonumber(playerData23.lv[teamEntry4])) or 1
							if lv < number66 then
								number66 = lv
								value118 = teamEntry4
							end
						end
					end
					local invokeRemoteResult53, record75 =
						invokeRemote("Level", "scroll", value118, entry5, math.min(value117, 25))
					if invokeRemoteResult53 and type(record75) == "table" and record75.ok then
						setActionStatus("Used " .. entry5:upper() .. " Scrolls on " .. tostring(value118))
					end
					task.wait(0.15)
					break
				end
			end
		end
		if config.AutoEvolveTeam then
			for index88, teamEntry5 in ipairs(playerData23.team or {}) do
				if not (playerData23.evo and playerData23.evo[teamEntry5]) then
					local invokeRemoteResult54, record76 = invokeRemote("Evolve", teamEntry5)
					if invokeRemoteResult54 and type(record76) == "table" and record76.ok then
						setActionStatus("Evolved " .. tostring(teamEntry5) .. "!")
						task.wait(0.3)
					end
				end
			end
		end
		if config.AutoUpgradeTeamGear then
			local meta2 = (modules.Meta and modules.Meta.GearMaxLevel) or 5
			for index89, equipEntry3 in pairs(playerData23.equip or {}) do
				if type(equipEntry3) == "table" then
					for index90, equipEntry3Entry in pairs(equipEntry3) do
						local gear4 = playerData23.gear and playerData23.gear[equipEntry3Entry]
						if gear4 and (tonumber(gear4.l) or 0) < meta2 then
							invokeRemote("Gear", "upgrade", equipEntry3Entry)
							task.wait(0.15)
						end
					end
				end
			end
		end
		if config.AutoSalvageGear then
			local number67 = 1
			if config.SalvageMaxRarity == "Epic (<= 3)" then
				number67 = 3
			elseif config.SalvageMaxRarity == "Legendary (<= 4)" then
				number67 = 4
			end
			automation.salvageWeakGear(number67)
		end
		if config.AutoCrestKeepBetter and type(playerData23.crestPending) == "table" then
			automation.stepCrestPopupResolver(playerData23)
			playerData23 = getPlayerData()
		end
		if
			config.AutoCrestRoll
			and (tonumber(playerData23.crestTokens) or 0) >= 1
			and type(playerData23.team) == "table"
		then
			if type(playerData23.crestPending) == "table" then
				automation.stepCrestPopupResolver(playerData23)
				playerData23 = getPlayerData()
			end
			local number68 = 1
			if config.CrestTargetSlot == "Team Slot 2" then
				number68 = 2
			elseif config.CrestTargetSlot == "Team Slot 3" then
				number68 = 3
			elseif config.CrestTargetSlot == "Team Slot 4" then
				number68 = 4
			end
			local value119 = playerData23.team[number68]
			if value119 and type(playerData23.crestPending) ~= "table" then
				local number69 = 4
				if config.CrestMinRarity == "Rare (>= 2)" then
					number69 = 2
				elseif config.CrestMinRarity == "Epic (>= 3)" then
					number69 = 3
				elseif config.CrestMinRarity == "Secret (>= 5)" then
					number69 = 5
				end
				local crests2 = playerData23.crests and playerData23.crests[value119]
				local crests22 = (
					crests2
					and modules.Crests
					and modules.Crests.Defs
					and modules.Crests.Defs[crests2]
					and tonumber(modules.Crests.Defs[crests2].r)
				) or 0
				if crests22 < number69 then
					local invokeRemoteResult55, record77 = invokeRemote("Crest", "roll", value119)
					local invokeRemoteResult552 = (
						invokeRemoteResult55
						and type(record77) == "table"
						and ((type(record77.res) == "table" and record77.res) or record77)
					) or nil
					if invokeRemoteResult552 and invokeRemoteResult552.crest then
						local crest2 = invokeRemoteResult552.crest
						local old = invokeRemoteResult552.old or crests2
						if invokeRemoteResult552.pending then
							local shouldEquipNewCrestResult4 = automation.shouldEquipNewCrest(old, crest2)
							local invokeRemoteResult56, record78 =
								invokeRemote("Crest", shouldEquipNewCrestResult4 and "replace" or "keep")
							if invokeRemoteResult56 and type(record78) == "table" and record78.ok then
								playerData23.crestPending = nil
								if shouldEquipNewCrestResult4 then
									playerData23.crests = type(playerData23.crests) == "table" and playerData23.crests
										or {}
									playerData23.crests[value119] = crest2
								end
							end
							local shouldEquipNewCrestResult42 = shouldEquipNewCrestResult4 and "Crest Equip -> "
								or "Crest Keep (" .. tostring(old) .. ") skipped -> "
							setActionStatus(shouldEquipNewCrestResult42 .. tostring(crest2) .. " on " .. value119)
						else
							setActionStatus("Crest Rolled -> " .. tostring(crest2) .. " on " .. value119)
						end
					end
				end
			end
		end
		if config.AutoHatchPets then
			local value120 = config.PetEggType == "Beast Egg (beastEggs)"
			local value1202 = value120 and "beastEggs" or "petEggs"
			local value121 = tonumber(playerData23[value1202]) or 0
			local pets7 = (modules.Pets and type(modules.Pets.Room) == "function") and modules.Pets.Room(playerData23)
				or 10
			if value121 > 0 and pets7 > 0 then
				local value1212 = math.min(value121, pets7, 10)
				local invokeRemoteResult57, record79 = invokeRemote("Pet", value120 and "beast" or "hatch", value1212)
				if invokeRemoteResult57 and type(record79) == "table" and record79.results then
					setActionStatus("Hatched " .. value1212 .. "x " .. (value120 and "Beast Egg" or "Pet Egg"))
					if config.AutoFusePets then
						automation.fuseDuplicatePets()
					end
				end
			end
		end
		if config.AutoFusePets then
			automation.fuseDuplicatePets()
		end
		if config.AutoSellPets then
			local number70 = 1
			if config.SellPetsMaxRarity == "Rare (<= 2)" then
				number70 = 2
			elseif config.SellPetsMaxRarity == "Epic (<= 3)" then
				number70 = 3
			end
			automation.sellWeakPets(number70)
		end
		if config.AutoSellExtras and (startedAt12 - (runtime.lastExtraPetsAt or 0)) >= 6 then
			runtime.lastExtraPetsAt = startedAt12
			automation.sellExtraPets(playerData23)
		end
		if config.AutoClaimAll and (startedAt12 - runtime.lastClaimAt) >= 12 then
			runtime.lastClaimAt = startedAt12
			automation.claimEverything()
		end
		if config.AutoOpenBags and (startedAt12 - runtime.lastBagsAt) >= 4 then
			runtime.lastBagsAt = startedAt12
			if (tonumber(playerData23.lootBags) or 0) > 0 then
				invokeRemote("Guild", "openbag")
			end
			if (tonumber(playerData23.wbBags) or 0) > 0 then
				invokeRemote("WorldBoss", "openbag")
			end
		end
		if config.AutoGemRamen and (startedAt12 - (runtime.lastRamenGemAt or 0)) >= 10 then
			runtime.lastRamenGemAt = startedAt12
			automation.stepAutoGemRamen(playerData23, startedAt12)
		end
		if config.AutoCookRamen or config.AutoEatRamen then
			local value122 = options.ramenIdByLabel[config.RamenMealChoice] or "parfait"
			if config.AutoCookRamen and modules.Ramen and type(modules.Ramen.MaxCook) == "function" then
				local maxCookResult3 = modules.Ramen.MaxCook(playerData23, value122)
				if (tonumber(maxCookResult3) or 0) > 0 then
					local invokeRemoteResult58, record80 =
						invokeRemote("Ramen", "cook", value122, math.min(maxCookResult3, 5))
					if invokeRemoteResult58 and type(record80) == "table" and record80.ok then
						setActionStatus("Cooked " .. value122)
					end
				end
			end
			if
				config.AutoEatRamen
				and (startedAt12 - runtime.lastRamenEatAt) >= 30
				and modules.Ramen
				and type(modules.Ramen.Food) == "function"
			then
				if (tonumber(modules.Ramen.Food(playerData23, value122)) or 0) > 0 then
					local invokeRemoteResult59, record81 = invokeRemote("Ramen", "eat", value122, true)
					if invokeRemoteResult59 and type(record81) == "table" and record81.ok then
						runtime.lastRamenEatAt = startedAt12
						setActionStatus("Ate Ramen Buff: " .. value122)
					end
				end
			end
		end
		if config.AutoTavern and (startedAt12 - runtime.lastTavernAt) >= 15 then
			runtime.lastTavernAt = startedAt12
			pcall(automation.autoTavernStep)
		end
		if (config.AutoTokenShopGuild or config.AutoTokenShopArena) and modules.TokenShop then
			local entries78 = {}
			if config.AutoTokenShopGuild then
				table.insert(entries78, "guild")
			end
			if config.AutoTokenShopArena then
				table.insert(entries78, "arena")
			end
			for index91, entries78Entry in ipairs(entries78) do
				local shops = modules.TokenShop.Shops and modules.TokenShop.Shops[entries78Entry]
				local shops2 = shops and (shops.items or shops.list) or {}
				for index92, shops2Entry in ipairs(shops2) do
					if
						type(shops2Entry) == "table"
						and shops2Entry.id
						and type(modules.TokenShop.Left) == "function"
						and type(modules.TokenShop.Coins) == "function"
					then
						local leftResult = modules.TokenShop.Left(playerData23, entries78Entry, shops2Entry.id)
						local coinsResult = modules.TokenShop.Coins(playerData23, entries78Entry)
						if
							(tonumber(leftResult) or 0) > 0
							and (tonumber(coinsResult) or 0) >= (tonumber(shops2Entry.price) or 999999)
						then
							local invokeRemoteResult60, record82 =
								invokeRemote("TokenShop", "buy", entries78Entry, shops2Entry.id)
							if invokeRemoteResult60 and type(record82) == "table" and record82.ok then
								setActionStatus(
									"Bought "
										.. tostring(shops2Entry.name or shops2Entry.id)
										.. " ("
										.. entries78Entry
										.. ")"
								)
								task.wait(0.2)
							end
						end
					end
				end
			end
		end
		task.wait(1.0)
	end
end)
do
	task.spawn(function()
		while isRunning() do
			local success28, result27 = pcall(function()
				local playerData24 = getPlayerData()
				local meta3 = (modules.Meta and type(modules.Meta.TeamPower) == "function")
						and modules.Meta.TeamPower(playerData24)
					or 0
				local clock2 = (modules.Clock and modules.Clock.speed) or playerData24.speed or 1
				local defs14 = (modules.Defs and type(modules.Defs.GemRate) == "function")
						and modules.Defs.GemRate(playerData24)
					or 1
				local value123 = (runtime.lastGemsPerHour or 0) > 0
						and (automation.fmtNum(math.floor(runtime.lastGemsPerHour)) .. "/hr")
					or "รอจบเวฟ..."
				local value124 = (runtime.lastClearSec or 0) > 0 and string.format("%.2fs", runtime.lastClearSec) or "-"
				local value125 = (runtime.optLockedWave or 0) > 0 and ("Lock W" .. tostring(runtime.optLockedWave))
					or "Scouting"
				local defs15 = (modules.Defs and type(modules.Defs.FreeLeft) == "function")
						and modules.Defs.FreeLeft(playerData24, playerData24.now or os.time())
					or 0
				local text24 = "Unknown"
				if type(runtime.wbCached) == "table" then
					if runtime.wbCached.up and not runtime.wbCached.dead then
						text24 = "LIVE! (" .. automation.fmtNum(runtime.wbCached.hp) .. " HP)"
					else
						text24 = "Next in " .. math.max(0, math.floor(tonumber(runtime.wbCached.nextIn) or 0)) .. "s"
					end
				end
				local text25 = string.format(
					"🌊 Wave: %d (Best: %d)  |  ⚡ Speed: %dx  |  🎮 Mode: %s\n💎 Gems: %s (x%.2f Rate)  |  📈 %s (%s / %s)\n⛏️ Ore: %s  |  💠 Crests: %d  |  💪 Power: %s\n🐉 World Boss: %s  |  🎟️ Free Pull: %ds\n📌 Last: %s",
					tonumber(playerData24.wave) or 0,
					tonumber(playerData24.best) or 0,
					tonumber(clock2) or 1,
					tostring(runtime.modeText),
					automation.fmtNum(playerData24.gems or 0),
					defs14,
					value123,
					value124,
					value125,
					automation.fmtNum(playerData24.ore or 0),
					tonumber(playerData24.crestTokens) or 0,
					automation.fmtNum(meta3),
					text24,
					math.max(0, math.floor(tonumber(defs15) or 0)),
					tostring(runtime.lastActionText)
				)
				elevateThreadIdentity()
				if value92 and value92.SetDesc then
					value92:SetDesc(text25)
				end
				if value93 and value93.SetDesc then
					local bossWaveKillLoop = config.BossWaveKillLoop and "ON 🟢" or "OFF 🔴"
					local number72 = math.max(1, tonumber(config.BossWaveLoopMinWave) or 1)
					value93:SetDesc(
						string.format(
							"สถานะลูป: %s  |  เวฟปัจจุบัน: %d  |  ตั้งลูปขั้นต่ำ: Wave %d\nโหมด: %s\nGems: %s (x%.2f)  |  %s (%s / %s)  |  รีเวฟไปแล้ว: %d รอบ",
							bossWaveKillLoop,
							tonumber(playerData24.wave) or 0,
							number72,
							tostring(config.BossWaveLoopMode or "-"),
							automation.fmtNum(playerData24.gems or 0),
							defs14,
							value123,
							value124,
							value125,
							tonumber(runtime.bossWaveLoopCount) or 0
						)
					)
				end
				if value100 and value100.SetDesc then
					value100:SetDesc(autoLoop.formatStatusText())
				end
			end)
			if not success28 then
				warn("[Song Hub] Monitor error: " .. tostring(result27))
			end
			task.wait(1.0)
		end
	end)
	pcall(function()
		uiLibrary:SelectTab(1)
	end)
	uiLibrary._Notify(
		"⚔️ Song Hub | Anime Pixel Legends",
		"โหลดสคริปต์ตัวเต็มสำเร็จ! ครบทุกฟังก์ชันพร้อม Auto-Save",
		4
	)
end
task.spawn(function()
	local findRemoteEventResult2 = findRemoteEvent("Battle")
	if findRemoteEventResult2 then
		trackConnection(findRemoteEventResult2.OnClientEvent:Connect(function(value272, record83)
			if not isRunning() then
				return
			end
			pcall(autoLoop.onBattleEvent, value272, record83)
			if value272 == "wave" or value272 == "state" then
				runtime.bossWaveResetPending = false
				runtime.bossWaveTargetId = nil
				local value126 = (type(record83) == "table" and (tonumber(record83.wave) or tonumber(record83.w)))
					or tonumber(getPlayerData().wave)
					or 0
				runtime.bossWaveNum = value126
				if
					runtime.awaitingWaveSpawn
					or value126 ~= runtime.waveTrackedNum
					or (runtime.waveStartedAt or 0) <= 0
				then
					runtime.waveStartedAt = os.clock()
					runtime.waveTrackedNum = value126
					runtime.awaitingWaveSpawn = false
					runtime.waveAntiWipeHit = false
				end
				if runtime.optDropToWave1Pending and value126 >= 1 and value126 <= 4 then
					runtime.optDropToWave1Pending = false
					local autoWaveResetSync = config.AutoWaveResetSync and config.InfiniteWaveResetAt or 0
					fireRemote("Setting", "opt", { "waveReset", autoWaveResetSync })
					setActionStatus("🔍 Dropped to W" .. value126 .. " — Scouting Peak Gems/sec...")
				end
				if config.BossWaveKillLoop and not automation.isInSpecialMode() then
					local defs16 = (modules.Defs and tonumber(modules.Defs.BossEvery)) or 5
					local number73 = math.max(1, tonumber(config.BossWaveLoopMinWave) or 1)
					if
						value126 >= number73
						and (value126 % defs16 == 0)
						and type(record83) == "table"
						and type(record83.foes) == "table"
					then
						for index93, foe in ipairs(record83.foes) do
							if type(foe) == "table" and foe.boss == true and foe.id ~= nil then
								runtime.bossWaveTargetId = foe.id
								runtime.lastTargetId = foe.id
								fireRemote("Target", foe.id)
								break
							end
						end
					end
				end
			elseif value272 == "die" and type(record83) == "table" then
				if
					config.BossWaveKillLoop
					and config.BossWaveLoopMode == "⚡ Fast Boss Kill (Crest + Bond ไวสุด)"
					and not runtime.bossWaveResetPending
					and runtime.bossWaveTargetId ~= nil
					and record83.id == runtime.bossWaveTargetId
				then
					if not automation.isInSpecialMode() then
						runtime.bossWaveResetPending = true
						local bossWaveNum = tonumber(runtime.bossWaveNum) or tonumber(getPlayerData().wave) or 0
						task.delay(0.11, function()
							if not isRunning() or not config.BossWaveKillLoop then
								runtime.bossWaveResetPending = false
								return
							end
							local trySetTeamWaveResetResult2 = automation.trySetTeamWaveReset("", false, 0.25)
							runtime.bossWaveResetPending = false
							if trySetTeamWaveResetResult2 then
								runtime.bossWaveLoopCount = (runtime.bossWaveLoopCount or 0) + 1
								setActionStatus(
									string.format(
										"♾️ Boss Wave %d Looped (#%d)",
										bossWaveNum,
										runtime.bossWaveLoopCount
									)
								)
							end
						end)
					end
				end
			elseif value272 == "cleared" then
				local startedAt13 = os.clock()
				local value127 = (type(record83) == "table" and (tonumber(record83.wave) or tonumber(record83.w)))
					or tonumber(runtime.bossWaveNum)
					or tonumber(getPlayerData().wave)
					or 0
				local number74 = math.max(
					0.15,
					startedAt13
						- (
							(runtime.waveStartedAt and runtime.waveStartedAt > 0) and runtime.waveStartedAt
							or startedAt13
						)
				)
				local playerData25 = getPlayerData()
				local defs17 = (modules.Defs and type(modules.Defs.GemRate) == "function")
						and modules.Defs.GemRate(playerData25)
					or 1
				local defs18 = (modules.Defs and type(modules.Defs.WaveGems) == "function")
						and modules.Defs.WaveGems(value127)
					or 0
				local value128 = math.floor(defs18 * defs17 + 0.5 + 1e-9)
				local value129 = (
					(runtime.lastClearedWallAt or 0) > 0
					and (startedAt13 - runtime.lastClearedWallAt) < 45
					and runtime.lastClearWave == value127
				)
						and math.max(0.20, startedAt13 - runtime.lastClearedWallAt)
					or (number74 + 0.07)
				runtime.lastClearedWallAt = startedAt13
				runtime.lastClearWave = value127
				runtime.lastClearSec = number74
				runtime.lastClearGems = value128
				runtime.lastGemsPerSec = value128 / value129
				runtime.lastGemsPerHour = runtime.lastGemsPerSec * 3600
				runtime.awaitingWaveSpawn = true
				if
					config.BossWaveKillLoop
					and config.BossWaveLoopMode ~= "⚡ Fast Boss Kill (Crest + Bond ไวสุด)"
					and not runtime.bossWaveResetPending
					and not runtime.optDropToWave1Pending
				then
					if not automation.isInSpecialMode() then
						local defs19 = (modules.Defs and tonumber(modules.Defs.BossEvery)) or 5
						local number75 = math.max(1, tonumber(config.BossWaveLoopMinWave) or 1)
						local value130 = (
							config.BossWaveLoopMode
							== "🎯 Auto Optimal Gems/sec (ล็อคเวฟเพชร/วิสูงสุดอัตโนมัติ)"
						)
						local value131 = (
							config.BossWaveLoopMode
							== "🔥 Every Wave Clear Loop (รีเวฟปัจจุบันทุกเวฟ)"
						)
						local enabled10 = false
						if value130 then
							if value127 >= number75 and (value127 % defs19 == 0) then
								local value132 = value128 / number74
								runtime.optWaveGps[value127] = value132
								if value132 > (runtime.bestOptGps or 0) then
									runtime.bestOptGps = value132
									runtime.bestOptWave = value127
								end
								local bossOptMaxClearSec2 = tonumber(config.BossOptMaxClearSec) or 2.0
								if (runtime.optLockedWave or 0) <= 0 then
									if
										number74 >= bossOptMaxClearSec2
										or runtime.waveAntiWipeHit
										or (
											runtime.bestOptWave > 0
											and value127 > runtime.bestOptWave
											and value132 < runtime.bestOptGps * 0.90
										)
									then
										runtime.optLockedWave = value127
									end
								end
								enabled10 = ((runtime.optLockedWave or 0) > 0 and value127 >= runtime.optLockedWave)
							end
						elseif value127 >= number75 and (value131 or (value127 % defs19 == 0)) then
							enabled10 = true
						end
						if enabled10 then
							runtime.bossWaveResetPending = true
							task.spawn(function()
								if not isRunning() or not config.BossWaveKillLoop then
									runtime.bossWaveResetPending = false
									return
								end
								local trySetTeamWaveResetResult3 = automation.trySetTeamWaveReset("", false, 0.25)
								runtime.bossWaveResetPending = false
								if trySetTeamWaveResetResult3 then
									runtime.bossWaveLoopCount = (runtime.bossWaveLoopCount or 0) + 1
									setActionStatus(
										string.format(
											"💎 W%d 0s-Loop (%.2fs | %s/h) #%d",
											value127,
											number74,
											automation.fmtNum(math.floor(runtime.lastGemsPerHour)),
											runtime.bossWaveLoopCount
										)
									)
								end
							end)
						end
					end
				end
			end
			if value272 == "dgturn" and type(record83) == "table" then
				pcall(automation.handleDungeonTurn, record83)
			elseif value272 == "dgchoice" and type(record83) == "table" then
				pcall(automation.handleDungeonChoice, record83)
			elseif value272 == "secret" and config.AutoSecretAccept then
				task.spawn(function()
					task.wait(0.2)
					if isRunning() and config.AutoSecretAccept then
						local invokeRemoteResult61, record84 = invokeRemote("Secret", "fight")
						if invokeRemoteResult61 and type(record84) == "table" and record84.ok then
							setActionStatus("Accepted Secret Boss!")
						end
					end
				end)
			elseif value272 == "gearready" and config.AutoGearAbility and type(record83) == "table" then
				if record83.on and record83.id and record83.item then
					task.spawn(function()
						if isRunning() and config.AutoGearAbility then
							fireRemote("GearAbility", record83.id, record83.item)
							runtime.lastGearTap[tostring(record83.id) .. ":" .. tostring(record83.item)] = os.clock()
						end
					end)
				end
			elseif value272 == "defeat" and runtime.optDropToWave1Pending then
				runtime.optDropToWave1Pending = false
				local autoWaveResetSync2 = config.AutoWaveResetSync and config.InfiniteWaveResetAt or 0
				fireRemote("Setting", "opt", { "waveReset", autoWaveResetSync2 })
				setActionStatus("🔍 Dropped via defeat -> Scouting Peak Gems/sec...")
			elseif
				(value272 == "defeat" or value272 == "rushend" or value272 == "storyend")
				and config.AutoReviveToken
				and not runtime.optDropToWave1Pending
			then
				local playerData26 = getPlayerData()
				if (tonumber(playerData26.reviveTokens) or 0) > 0 then
					task.spawn(function()
						task.wait(0.4)
						if isRunning() and config.AutoReviveToken then
							invokeRemote("Revive", "token")
							setActionStatus("Used Revive Token!")
						end
					end)
				end
			end
		end))
	end
end)
print("[Song Hub] ✅ Anime Pixel Legends script loaded cleanly.")
