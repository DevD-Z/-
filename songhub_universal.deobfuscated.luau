-- Statically decoded Song Hub Universal Loader.
-- Original control flow and authorization checks retained; remote payloads not fetched or executed.
return (function()
	if not game or not pcall(function()
		return game.PlaceId
	end) then
		return
	end
	local compileSource = loadstring
	if getgenv then
		local OI11_1l = os["clock"]()
		if getgenv()["_SongHubLoading"] == true and (OI11_1l - (getgenv()["_SongHubLastLoad"] or 0)) < 12 then
			print("[Song Hub] \240\159\155\161\239\184\143 Loader is already running, skipping duplicate execution.")
			return
		end
		getgenv()["_SongHubLoading"] = true
		getgenv()["_SongHubLastLoad"] = OI11_1l
		getgenv()["_SongHubRevokeCallbacks"] = getgenv()["_SongHubRevokeCallbacks"] or {}
		getgenv()["_SongHubSessionGeneration"] = tonumber(getgenv()["_SongHubSessionGeneration"]) or 0
	end
	if not game["IsLoaded"](game) then
		pcall(function()
			game["Loaded"]:Wait()
		end)
		local OO_OO_l = tick()
		while not game["IsLoaded"](game) and (tick() - OO_OO_l) < 20 do
			task["wait"](0.25)
		end
	end
	local Players = game["GetService"](game, "Players")
	local localPlayer = Players["LocalPlayer"]
	if not localPlayer then
		local Il00IOO = tick()
		while not Players["LocalPlayer"] and (tick() - Il00IOO) < 15 do
			task["wait"](0.25)
		end
		localPlayer = Players["LocalPlayer"]
	end
	local function detectGame()
		local placeId = game["PlaceId"]
		local universeId = game["GameId"]
		local I_OOlII = tick()
		while (universeId == 0 or placeId == 0) and (tick() - I_OOlII < 3) do
			task["wait"](0.2)
			placeId = game["PlaceId"]
			universeId = game["GameId"]
		end
		if
			universeId == 10774464152
			or placeId == 88452215181406
			or (
				game["GetService"](game, "ReplicatedStorage"):FindFirstChild("Shared")
				and game["GetService"](game, "ReplicatedStorage")["Shared"]:FindFirstChild("Net")
				and game["GetService"](game, "ReplicatedStorage"):FindFirstChild("Remotes")
				and game["GetService"](game, "ReplicatedStorage")["Remotes"]:FindFirstChild("SetTarget")
				and game["GetService"](game, "ReplicatedStorage")["Remotes"]:FindFirstChild("Dungeon")
			)
		then
			return "Pet Hunt Party \240\159\144\190", "pet_hunt_party.luau"
		end
		if
			universeId == 10701622575
			or placeId == 133151378618377
			or (
				game["GetService"](game, "ReplicatedStorage"):FindFirstChild("Shared")
				and game["GetService"](game, "ReplicatedStorage")["Shared"]:FindFirstChild("Utilities")
				and game["GetService"](game, "ReplicatedStorage")["Shared"]["Utilities"]:FindFirstChild("TreadmillUtil")
				and game["GetService"](game, "ReplicatedStorage"):FindFirstChild("Remotes")
				and game["GetService"](game, "ReplicatedStorage")["Remotes"]:FindFirstChild("Treadmill")
			)
		then
			return "Robar un paquete de anime \240\159\147\166", "robar_un_paquete_de_anime.luau"
		end
		if
			universeId == 10774784939
			or placeId == 128749725449995
			or (
				game["GetService"](game, "ReplicatedStorage"):FindFirstChild("Shared")
				and game["GetService"](game, "ReplicatedStorage")["Shared"]:FindFirstChild("MeterMath")
				and game["GetService"](game, "ReplicatedStorage"):FindFirstChild("Remotes")
				and game["GetService"](game, "ReplicatedStorage")["Remotes"]:FindFirstChild("Shot")
			)
		then
			return "Shoot Arrows For Animals! \240\159\143\185", "shoot_arrows_for_animals.luau"
		end
		if
			universeId == 10778033190
			or placeId == 78266264678775
			or placeId == 79755351995296
			or (
				game["GetService"](game, "ReplicatedStorage"):FindFirstChild("Config")
				and game["GetService"](game, "ReplicatedStorage")["Config"]:FindFirstChild("BannerConfig")
				and game["GetService"](game, "ReplicatedStorage")["Config"]:FindFirstChild("OverworldMode")
			)
		then
			return "Anime Champions X \226\154\148\239\184\143", "anime_champions_x.luau"
		end
		if
			universeId == 10772133952
			or placeId == 89695026030574
			or (
				game["GetService"](game, "ReplicatedStorage"):FindFirstChild("Shared")
				and game["GetService"](game, "ReplicatedStorage")["Shared"]:FindFirstChild("ArmyRules")
				and game["GetService"](game, "ReplicatedStorage"):FindFirstChild("Remotes")
				and game["GetService"](game, "ReplicatedStorage")["Remotes"]:FindFirstChild("Arise")
			)
		then
			return "Summon a Pet Army \240\159\144\178", "summon_a_pet_army.luau"
		end
		if
			universeId == 10775182046
			or placeId == 129081220403721
			or (
				game["GetService"](game, "ReplicatedStorage"):FindFirstChild("Remotes")
				and game["GetService"](game, "ReplicatedStorage")["Remotes"]:FindFirstChild("Throw")
				and game["GetService"](game, "ReplicatedStorage")["Remotes"]:FindFirstChild("Aim")
			)
		then
			return "Throw a Seed \240\159\140\177", "throw_a_seed.luau"
		end
		if
			universeId == 10767621216
			or placeId == 93545804988403
			or (
				game["GetService"](game, "ReplicatedStorage"):FindFirstChild("CasesConfig")
				and game["GetService"](game, "ReplicatedStorage"):FindFirstChild("Remotes")
				and game["GetService"](game, "ReplicatedStorage")["Remotes"]:FindFirstChild("RequestKick")
			)
		then
			return "Jump for Cases\240\159\142\178", "jump_for_cases.luau"
		end
		if
			universeId == 10774764208
			or placeId == 127888232241302
			or (
				game["GetService"](game, "ReplicatedStorage"):FindFirstChild("Shared")
				and game["GetService"](game, "ReplicatedStorage")["Shared"]:FindFirstChild("Net")
				and game["GetService"](game, "ReplicatedStorage"):FindFirstChild("Remotes")
				and game["GetService"](game, "ReplicatedStorage")["Remotes"]:FindFirstChild("GearAbility")
			)
		then
			return "Anime Pixel Legends \226\154\148\239\184\143", "anime_pixel_legends.luau"
		end
		if
			universeId == 10771053183
			or placeId == 93898234979111
			or (
				game["GetService"](game, "ReplicatedStorage"):FindFirstChild("Remotes")
				and game["GetService"](game, "ReplicatedStorage")["Remotes"]:FindFirstChild("ThrowNet")
			)
		then
			return "Net a Fish! \240\159\144\159", "net_a_fish.luau"
		end
		if
			universeId == 10770749098
			or placeId == 120299741604934
			or (game["GetService"](game, "ReplicatedStorage"):FindFirstChild("Rep_Core") and game["GetService"](
				game,
				"ReplicatedStorage"
			)["Rep_Core"]
				:FindFirstChild("Magics"))
			or (
				game["GetService"](game, "ReplicatedStorage"):FindFirstChild("Rep_Core")
				and game["GetService"](game, "ReplicatedStorage")["Rep_Core"]:FindFirstChild("Events")
				and game["GetService"](game, "ReplicatedStorage")["Rep_Core"]["Events"]
					:FindFirstChild("GrimoireSpinsV2")
			)
		then
			return "Era dos Grim\195\179rios \240\159\147\150", "era_dos_grimorios.luau"
		end
		if
			universeId == 10768652372
			or placeId == 137629355240872
			or (game["GetService"](game, "ReplicatedStorage"):FindFirstChild("Remotes") and (game["GetService"](
				game,
				"ReplicatedStorage"
			)["Remotes"]
				:FindFirstChild("TrainRep") or game["GetService"](game, "ReplicatedStorage")["Remotes"]
				:FindFirstChild("TrainStop")))
			or (workspace["FindFirstChild"](workspace, "Lobby") and workspace["Lobby"]:FindFirstChild("Gym"))
			or (
				workspace["FindFirstChild"](workspace, "Lobby")
				and workspace["Lobby"]:FindFirstChild("Stations")
				and workspace["Lobby"]["Stations"]:FindFirstChild("RebirthShrine")
			)
		then
			return "GloryBound \226\154\148\239\184\143", "glorybound.luau"
		end
		if
			universeId == 10770748262
			or placeId == 83869074416117
			or placeId == 85423571424083
			or (
				game["GetService"](game, "ReplicatedStorage"):FindFirstChild("Remotes")
				and game["GetService"](game, "ReplicatedStorage")["Remotes"]:FindFirstChild("TowerDefense")
			)
		then
			return "Anime Galaxies \226\156\168", "anime_galaxies.luau"
		end
		if
			universeId == 10769401924
			or placeId == 117483759937632
			or game["GetService"](game, "ReplicatedStorage"):FindFirstChild("HalloweenRemotes")
			or workspace["FindFirstChild"](workspace, "Pumpkins")
		then
			return "Hunting Together \240\159\142\131", "hunting_together.luau"
		end
		if
			universeId == 10700618962
			or placeId == 132767904294856
			or game["GetService"](game, "ReplicatedStorage"):FindFirstChild("FootballRemotes")
			or workspace["FindFirstChild"](workspace, "Goals")
		then
			return "Blue Lock Farm \226\154\189", "blue_lock_farm.luau"
		end
		if
			universeId == 10766972131
			or placeId == 120219252362013
			or game["GetService"](game, "ReplicatedStorage"):FindFirstChild("AnimalRemotes")
			or workspace["FindFirstChild"](workspace, "FeederStands")
		then
			return "Throw Food For Animals \240\159\165\170", "throw_food.luau"
		end
		if
			universeId == 10772794231
			or placeId == 117419079466193
			or game["GetService"](game, "ReplicatedStorage"):FindFirstChild("RCDrive")
			or workspace["FindFirstChild"](workspace, "MyCar")
		then
			return "Raycity RB \240\159\143\142\239\184\143", "raycity_rb.luau"
		end
		local ll_IOlI, I__00OI = pcall(function()
			return game["GetService"](game, "MarketplaceService"):GetProductInfo(placeId)
		end)
		if ll_IOlI and I__00OI and I__00OI["Name"] then
			local I111_0I = I__00OI["Name"]:lower()
			if I111_0I["find"](I111_0I, "pet hunt party") or I111_0I["find"](I111_0I, "pet hunt") then
				return "Pet Hunt Party \240\159\144\190", "pet_hunt_party.luau"
			end
			if
				I111_0I["find"](I111_0I, "paquete de anime")
				or I111_0I["find"](I111_0I, "robar un paquete")
				or I111_0I["find"](I111_0I, "steal an anime pack")
			then
				return "Robar un paquete de anime \240\159\147\166", "robar_un_paquete_de_anime.luau"
			end
			if I111_0I["find"](I111_0I, "shoot arrows") or I111_0I["find"](I111_0I, "arrows for animals") then
				return "Shoot Arrows For Animals! \240\159\143\185", "shoot_arrows_for_animals.luau"
			end
			if I111_0I["find"](I111_0I, "summon a pet army") or I111_0I["find"](I111_0I, "pet army") then
				return "Summon a Pet Army \240\159\144\178", "summon_a_pet_army.luau"
			end
			if I111_0I["find"](I111_0I, "throw a seed") or I111_0I["find"](I111_0I, "throw a seeds") then
				return "Throw a Seed \240\159\140\177", "throw_a_seed.luau"
			end
			if I111_0I["find"](I111_0I, "jump for cases") or I111_0I["find"](I111_0I, "jump for case") then
				return "Jump for Cases\240\159\142\178", "jump_for_cases.luau"
			end
			if I111_0I["find"](I111_0I, "net a fish") or I111_0I["find"](I111_0I, "fishing") then
				return "Net a Fish! \240\159\144\159", "net_a_fish.luau"
			end
			if
				I111_0I["find"](I111_0I, "grimorio")
				or I111_0I["find"](I111_0I, "grimoire")
				or I111_0I["find"](I111_0I, "clover")
			then
				return "Era dos Grim\195\179rios \240\159\147\150", "era_dos_grimorios.luau"
			end
			if
				I111_0I["find"](I111_0I, "glorybound")
				or I111_0I["find"](I111_0I, "gladiator")
				or I111_0I["find"](I111_0I, "trials")
			then
				return "GloryBound \226\154\148\239\184\143", "glorybound.luau"
			end
			if I111_0I["find"](I111_0I, "anime galaxies") then
				return "Anime Galaxies \226\156\168", "anime_galaxies.luau"
			end
			if I111_0I["find"](I111_0I, "hunting together") then
				return "Hunting Together \240\159\142\131", "hunting_together.luau"
			end
			if I111_0I["find"](I111_0I, "blue lock") then
				return "Blue Lock Farm \226\154\189", "blue_lock_farm.luau"
			end
			if I111_0I["find"](I111_0I, "throw food") then
				return "Throw Food For Animals \240\159\165\170", "throw_food.luau"
			end
			if I111_0I["find"](I111_0I, "raycity") then
				return "Raycity RB \240\159\143\142\239\184\143", "raycity_rb.luau"
			end
			if I111_0I["find"](I111_0I, "anime pixel") or I111_0I["find"](I111_0I, "pixel legends") then
				return "Anime Pixel Legends \226\154\148\239\184\143", "anime_pixel_legends.luau"
			end
		end
		return nil, nil
	end
	local l010O1l, II_OI_l = detectGame()
	if not II_OI_l then
		if getgenv then
			getgenv()["_SongHubLoading"] = false
		end
		warn("[Song Hub] \226\157\140 Current game (PlaceId: " .. tostring(game["PlaceId"]) .. ") is not supported!")
		return
	end
	local l__1_Il = II_OI_l["gsub"](II_OI_l, "^games/", ""):gsub("^/", "")
	if
		getgenv
		and getgenv()["_GloryBoundRunning"]
		and getgenv()["_GB_Window"]
		and l__1_Il == "glorybound.luau"
		and not getgenv()["_GB_ForceReload"]
	then
		print(
			"[Song Hub] \240\159\155\161\239\184\143 GloryBound is already running with active UI. Skipping duplicate execution."
		)
		if getgenv then
			getgenv()["_SongHubLoading"] = false
		end
		return
	end
	local HttpService = game["GetService"](game, "HttpService")
	local authBaseUrl = "https://song-hub-whitelist.song-hub-edge.workers.dev"
	local OO_010O = authBaseUrl .. "/api/verify-key"
	local l_I011O = authBaseUrl .. "/getkey"
	local lO000_O = "https://discord.gg/8q64JfjxKC"
	local keyFilePath = "SongHub/saved_license_key.txt"
	local fallbackKeyFilePath = "SongHub_saved_license_key.txt"
	local function normalizeLicenseKey(OI_0I0I)
		if type(OI_0I0I) ~= "string" then
			return ""
		end
		local Oll_I1l = OI_0I0I["gsub"](OI_0I0I, "\226\128[\139\140\141]", "")
			:gsub("\239\187\191", "")
			:gsub("\194\160", " ")
			:gsub("\226\128[\144\145\146\147\148\149]", "-")
			:gsub("\226\136\146", "-")
			:gsub("\239\188\141", "-")
			:gsub("\224\184\159\224\184\163\224\184\181", "FREE")
			:upper()
			:gsub("%s*%-%s*", "-")
		local O1010_l = Oll_I1l["match"](Oll_I1l, "FREE%-%w+%-%w+%-%w+")
			or Oll_I1l["match"](Oll_I1l, "GALAXY%-%w+%-%w+%-%w+")
			or Oll_I1l["match"](Oll_I1l, "PREMIUM%-%w+%-%w+%-%w+")
			or Oll_I1l["match"](Oll_I1l, "SONGHUB%-%w+%-%w+%-%w+")
			or Oll_I1l["match"](Oll_I1l, "VIP%-%w+%-%w+%-%w+")
			or Oll_I1l["match"](Oll_I1l, "%w%w+%-%w%w+%-%w%w+%-%w%w+%-%w%w+")
			or Oll_I1l["match"](Oll_I1l, "%w%w+%-%w%w+%-%w%w+%-%w%w+")
			or Oll_I1l["match"](Oll_I1l, "%w%w+%-%w%w+%-%w%w+")
		if O1010_l then
			return O1010_l
		end
		return Oll_I1l["gsub"](Oll_I1l, "[^%w%-_]+", "")
	end
	local function getHardwareId()
		local function I1000ll(O_O_lOO)
			if type(O_O_lOO) ~= "function" then
				return nil
			end
			local II1I_0O, l_0_O1O = pcall(O_O_lOO)
			if II1I_0O and l_0_O1O ~= nil then
				local Il__I_O = tostring(l_0_O1O):gsub("[%c]", ""):gsub("^%s+", ""):gsub("%s+$", "")
				if #Il__I_O > 0 and Il__I_O ~= "nil" then
					return Il__I_O
				end
			end
			return nil
		end
		local l10I1lIII = I1000ll(gethwid) or I1000ll(get_hwid)
		if l10I1lIII then
			return l10I1lIII
		end
		local lIIOOlIlI, l0_0_lIOI = pcall(function()
			return game["GetService"](game, "RbxAnalyticsService"):GetClientId()
		end)
		if lIIOOlIlI and l0_0_lIOI and #tostring(l0_0_lIOI) > 0 then
			return "RBX_" .. tostring(l0_0_lIOI):gsub("[%c]", "")
		end
		local OlI01lI0I = localPlayer and localPlayer["UserId"] or 0
		if identifyexecutor then
			local I0l1OlI1l, I1_00lI_l = pcall(identifyexecutor)
			if I0l1OlI1l and I1_00lI_l and #tostring(I1_00lI_l) > 0 then
				return tostring(I1_00lI_l):gsub("[%c]", "") .. "_" .. tostring(OlI01lI0I)
			end
		end
		return "DEVICE_" .. tostring(OlI01lI0I)
	end
	local function OI_l_lIIl()
		local OOl1OlIll = {}
		local O1OlllIOO = {}
		local function I1Il1lI0O(lIIlOlI1O, I0l1IlI_O)
			if type(I0l1IlI_O) == "function" and not O1OlllIOO[I0l1IlI_O] then
				O1OlllIOO[I0l1IlI_O] = true
				table["insert"](OOl1OlIll, { ["name"] = lIIlOlI1O, ["fn"] = I0l1IlI_O })
			end
		end
		I1Il1lI0O("request", request)
		I1Il1lI0O("http.request", type(http) == "table" and http["request"] or nil)
		I1Il1lI0O("http_request", http_request)
		I1Il1lI0O("syn.request", type(syn) == "table" and syn["request"] or nil)
		I1Il1lI0O("fluxus.request", type(fluxus) == "table" and fluxus["request"] or nil)
		I1Il1lI0O("krnl.request", type(krnl) == "table" and krnl["request"] or nil)
		return OOl1OlIll
	end
	local function I1I11lIII(l_l_llIlI)
		if type(l_l_llIlI) == "string" then
			return 200, l_l_llIlI
		end
		if type(l_l_llIlI) == "table" then
			local l_lIOlIOI = tonumber(
				l_l_llIlI["StatusCode"] or l_l_llIlI["status_code"] or l_l_llIlI["Status"] or l_l_llIlI["status"]
			)
			local l0__0lI0I = l_l_llIlI["Body"]
				or l_l_llIlI["body"]
				or l_l_llIlI["Content"]
				or l_l_llIlI["content"]
				or l_l_llIlI["Data"]
				or l_l_llIlI["data"]
				or l_l_llIlI["responseText"]
			return l_lIOlIOI, l0__0lI0I
		end
		return nil, nil
	end
	local function I_0OOlI1l(Oll_1lI_l, I0__0lIIl)
		local O_0_IlIll =
			{ "softStatus=1", "_ts=" .. tostring(os["time"]()) .. "_" .. tostring(math["random"](1000, 9999)) }
		if type(I0__0lIIl) == "table" then
			for l11l0lIOO, I_OIOlI0O in pairs(I0__0lIIl) do
				if I_OIOlI0O ~= nil then
					local O1_1OlI1O = tostring(I_OIOlI0O):gsub("[%c]", "")
					local II_0llI_O, OI0O_lIII = pcall(function()
						return HttpService["UrlEncode"](HttpService, O1_1OlI1O)
					end)
					table["insert"](O_0_IlIll, tostring(l11l0lIOO) .. "=" .. (II_0llI_O and OI0O_lIII or O1_1OlI1O))
				end
			end
		end
		return authBaseUrl .. Oll_1lI_l .. "?" .. table["concat"](O_0_IlIll, "&")
	end
	local function OOOIIlIlI(l1___lIOI)
		if type(l1___lIOI) ~= "string" then
			return nil
		end
		local O_I01lI0I = l1___lIOI["gsub"](l1___lIOI, "^%s+", ""):gsub("%s+$", "")
		if #O_I01lI0I == 0 or O_I01lI0I["sub"](O_I01lI0I, 1, 1) ~= "{" then
			return nil
		end
		local IOIl_lI1l = nil
		pcall(function()
			IOIl_lI1l = HttpService["JSONDecode"](HttpService, O_I01lI0I)
		end)
		if
			type(IOIl_lI1l) == "table"
			and (
				IOIl_lI1l["success"] ~= nil
				or IOIl_lI1l["active"] ~= nil
				or IOIl_lI1l["code"] ~= nil
				or IOIl_lI1l["message"] ~= nil
			)
		then
			return IOIl_lI1l
		end
		return nil
	end
	local function authRequest(lIOO0lIIl, lll1llIll, OOI0IlIOO, O_1I_lI0O)
		local O_1OIlI1O = OI_l_lIIl()
		local O_1lOlI_O = authBaseUrl .. lIOO0lIIl
		local IIO0_OIII = I_0OOlI1l(lIOO0lIIl, O_1I_lI0O)
		local IIIIOOIlI = (lll1llIll == "POST" and type(OOI0IlIOO) == "table")
				and HttpService["JSONEncode"](HttpService, OOI0IlIOO)
			or nil
		local l11l1OIOI = {}
		local IlOOOOI0I = false
		local O0l__OI1l = false
		local function l_II0OI_l(l0OO0OIIl, l_0IOOIll)
			if tonumber(l0OO0OIIl) == 429 then
				return true
			end
			if type(l_0IOOIll) == "string" then
				if
					l_0IOOIll["find"](l_0IOOIll, "error code: 1027", 1, true)
					or l_0IOOIll["find"](l_0IOOIll, "temporarily rate limited", 1, true)
				then
					return true
				end
			end
			return false
		end
		local function l0_01OIOO(l_0IOOI0O)
			for I1OlIOI1O, l_00OOI_O in ipairs(O_1OIlI1O) do
				local lI_1IOIII = (l_0IOOI0O == "POST" and IIIIOOIlI)
						and {
							["Url"] = O_1lOlI_O,
							["Method"] = "POST",
							["Headers"] = { ["Content-Type"] = "application/json", ["Accept"] = "application/json" },
							["Body"] = IIIIOOIlI,
						}
					or { ["Url"] = IIO0_OIII, ["Method"] = "GET" }
				local I1_OIOIlI, O01_0OIOI = pcall(l_00OOI_O["fn"], lI_1IOIII)
				if I1_OIOIlI and O01_0OIOI ~= nil then
					local O1l0lOI0I, l1_l0OI1l = I1I11lIII(O01_0OIOI)
					if l_II0OI_l(O1l0lOI0I, l1_l0OI1l) then
						IlOOOOI0I = true
						table["insert"](l11l1OIOI, l_00OOI_O["name"] .. ":" .. l_0IOOI0O .. "=429(rate-limit)")
						return false, nil, 429
					end
					local llIllOI_l = OOOIIlIlI(l1_l0OI1l)
					if llIllOI_l then
						if getgenv then
							getgenv()["_SongHubPreferredTransport"] = "request"
						end
						return true, llIllOI_l, O1l0lOI0I or 200
					end
					if O1l0lOI0I and O1l0lOI0I >= 500 and O1l0lOI0I < 600 then
						O0l__OI1l = true
						table["insert"](l11l1OIOI, l_00OOI_O["name"] .. ":" .. l_0IOOI0O .. "=s" .. tostring(O1l0lOI0I))
						return false, nil, O1l0lOI0I
					end
					local ll11_OIIl = (type(l1_l0OI1l) == "string" and #l1_l0OI1l > 0)
							and (l1_l0OI1l["sub"](l1_l0OI1l, 1, 32):gsub("[\r\n]+", " "))
						or "empty"
					table["insert"](
						l11l1OIOI,
						l_00OOI_O["name"] .. ":" .. l_0IOOI0O .. "=s" .. tostring(O1l0lOI0I) .. "(" .. ll11_OIIl .. ")"
					)
				else
					table["insert"](l11l1OIOI, l_00OOI_O["name"] .. ":" .. l_0IOOI0O .. "=err")
				end
			end
			return false, nil, nil
		end
		local function lIOIOOIll()
			if IlOOOOI0I or O0l__OI1l then
				return false, nil, IlOOOOI0I and 429 or 503
			end
			local IO_00OIOO = {
				{
					["name"] = "game:HttpGet",
					["fn"] = function(I_1lIOI0O)
						return game:HttpGet(I_1lIOI0O)
					end,
				},
			}
			if type(HttpGet) == "function" then
				table["insert"](IO_00OIOO, {
					["name"] = "HttpGet",
					["fn"] = function(l0101OI1O)
						return HttpGet(l0101OI1O)
					end,
				})
			end
			table["insert"](IO_00OIOO, {
				["name"] = "HttpGetAsync",
				["fn"] = function(OlII0OI_O)
					return game:HttpGetAsync(OlII0OI_O)
				end,
			})
			for Il01IOIII, I_0l0OIlI in ipairs(IO_00OIOO) do
				local I1IO_OIOI, I101_OI0I = pcall(I_0l0OIlI["fn"], IIO0_OIII)
				if I1IO_OIOI and type(I101_OI0I) == "string" then
					if l_II0OI_l(nil, I101_OI0I) then
						IlOOOOI0I = true
						table["insert"](l11l1OIOI, I_0l0OIlI["name"] .. "=429(rate-limit)")
						return false, nil, 429
					end
					local I10O0OI1l = OOOIIlIlI(I101_OI0I)
					if I10O0OI1l then
						if getgenv then
							getgenv()["_SongHubPreferredTransport"] = "httpget"
						end
						return true, I10O0OI1l, 200
					end
					local O00IIOI_l = #I101_OI0I > 0 and (I101_OI0I["sub"](I101_OI0I, 1, 32):gsub("[\r\n]+", " "))
						or "empty"
					table["insert"](l11l1OIOI, I_0l0OIlI["name"] .. "=bad(" .. O00IIOI_l .. ")")
				else
					local OIOO1OIIl = tostring(I101_OI0I):gsub("[\r\n]+", " "):sub(1, 44)
					if OIOO1OIIl["find"](OIOO1OIIl, "429", 1, true) then
						IlOOOOI0I = true
						table["insert"](l11l1OIOI, I_0l0OIlI["name"] .. "=429(rate-limit)")
						return false, nil, 429
					end
					if
						OIOO1OIIl["find"](OIOO1OIIl, "502", 1, true)
						or OIOO1OIIl["find"](OIOO1OIIl, "503", 1, true)
						or OIOO1OIIl["find"](OIOO1OIIl, "504", 1, true)
					then
						O0l__OI1l = true
						table["insert"](l11l1OIOI, I_0l0OIlI["name"] .. "=5xx(" .. OIOO1OIIl .. ")")
						return false, nil, 503
					end
					table["insert"](l11l1OIOI, I_0l0OIlI["name"] .. "=err(" .. OIOO1OIIl .. ")")
				end
			end
			return false, nil, nil
		end
		local OO0l0OIll = getgenv and getgenv()["_SongHubPreferredTransport"] == "httpget"
		if OO0l0OIll then
			local O_O1_OIOO, l_lO1OI0O, lO_0IOI1O = lIOIOOIll()
			if O_O1_OIOO then
				return true, l_lO1OI0O, lO_0IOI1O
			end
			if not IlOOOOI0I and not O0l__OI1l and lll1llIll == "POST" and IIIIOOIlI then
				local O__O_OI_O, O0l000III, lI11_0IlI = l0_01OIOO("POST")
				if O__O_OI_O then
					return true, O0l000III, lI11_0IlI
				end
			end
			if not IlOOOOI0I and not O0l__OI1l then
				local O0Il_0IOI, O01110I0I, l10I00I1l = l0_01OIOO("GET")
				if O0Il_0IOI then
					return true, O01110I0I, l10I00I1l
				end
			end
		else
			if lll1llIll == "POST" and IIIIOOIlI then
				local IlIOI0I_l, lOI0l0IIl, O0lOI0Ill = l0_01OIOO("POST")
				if IlIOI0I_l then
					return true, lOI0l0IIl, O0lOI0Ill
				end
			end
			if not IlOOOOI0I and not O0l__OI1l then
				local lI_I_0IOO, IO0OI0I0O, II00I0I1O = lIOIOOIll()
				if lI_I_0IOO then
					return true, IO0OI0I0O, II00I0I1O
				end
			end
			if not IlOOOOI0I and not O0l__OI1l then
				local IlO_10I_O, O0O0_0III, IO01_0IlI = l0_01OIOO("GET")
				if IlO_10I_O then
					return true, O0O0_0III, IO01_0IlI
				end
			end
		end
		if IlOOOOI0I then
			return false, nil, 429
		end
		local Il1II0IOI = #l11l1OIOI > 0 and (" [" .. table["concat"](l11l1OIOI, "; "):sub(1, 140) .. "]")
			or " [No HTTP transport]"
		return false, nil, Il1II0IOI
	end
	local function closeSession(O0II00I1l)
		if type(O0II00I1l) ~= "string" or #O0II00I1l == 0 then
			return
		end
		if O0II00I1l["sub"](O0II00I1l, 1, 3) == "wl." then
			return
		end
		pcall(function()
			authRequest(
				"/api/v1/session/close",
				"POST",
				{ ["sessionToken"] = O0II00I1l },
				{ ["sessionToken"] = O0II00I1l }
			)
		end)
	end
	local function multiply32(I1Ol10IIl, OlIII0Ill)
		local O1IO00IOO = bit32["band"](I1Ol10IIl, 65535) * OlIII0Ill
		local llI0_0I0O = bit32["band"](bit32["rshift"](I1Ol10IIl, 16) * OlIII0Ill, 65535) * 65536
		return (O1IO00IOO + llI0_0I0O) % 4294967296
	end
	local function fnv1a32(OO00l0I_O)
		local llI0I0III = 2166136261
		for lI10_0IlI = 1, #OO00l0I_O do
			llI0I0III = multiply32(bit32["bxor"](llI0I0III, string["byte"](OO00l0I_O, lI10_0IlI)), 16777619)
		end
		return llI0I0III
	end
	local function makeClientProof(l__O00I0I, O_I1O0I1l, l1_1_0I_l, IOI_10IIl, I_1_l0Ill, O111l0IOO)
		local ll00O0I0O = tostring(l__O00I0I or "")
			.. "|"
			.. tostring(O_I1O0I1l or "")
			.. "|"
			.. tostring(l1_1_0I_l or 0)
			.. "|"
			.. tostring(IOI_10IIl or "")
			.. "|"
			.. tostring(I_1_l0Ill or "")
			.. "|"
			.. tostring(O111l0IOO or 0)
			.. "|SH_CLIENT_PROOF_V4_91A7"
		return string["format"]("%08x", fnv1a32(ll00O0I0O))
	end
	local lI0II0I1O = 0
	local function syncServerClock(lO1011lII)
		local OllIO1llI = tonumber(lO1011lII)
		if OllIO1llI and OllIO1llI > 1700000000 then
			lI0II0I1O = math["floor"](OllIO1llI - os["time"]())
		end
	end
	local function serverTime()
		return os["time"]() + lI0II0I1O
	end
	local function verifyKey(I0l_O1l1l)
		local IIOll1l_l = normalizeLicenseKey(I0l_O1l1l)
		local I10_11lIl = getHardwareId()
		local OIOlO1lll = localPlayer and localPlayer["UserId"] or 0
		local O0_1I1lOO = localPlayer and localPlayer["Name"] or ""
		local O1_1l1l0O = game["JobId"] or ""
		local lllIl1l1O = tostring(game["PlaceId"] or "")
		local ll0lI1l_O = tostring(game["GameId"] or "")
		local I0OII1lII = serverTime()
		local Ol00l1llI = makeClientProof(IIOll1l_l, I10_11lIl, OIOlO1lll, lllIl1l1O, O1_1l1l0O, I0OII1lII)
		local I1lO11lOI = {
			["key"] = IIOll1l_l,
			["hwid"] = I10_11lIl,
			["userId"] = OIOlO1lll,
			["username"] = O0_1I1lOO,
			["jobId"] = O1_1l1l0O,
			["placeId"] = lllIl1l1O,
			["gameId"] = ll0lI1l_O,
			["ts"] = I0OII1lII,
			["clientSig"] = Ol00l1llI,
		}
		local I1ll11l0I, OlOIO1l1l, l_1101l_l = authRequest("/api/verify-key", "POST", I1lO11lOI, I1lO11lOI)
		if not I1ll11l0I or type(OlOIO1l1l) ~= "table" then
			local O100l1lIl = (l_1101l_l == 429)
			return false,
				{
					["networkError"] = true,
					["rateLimited"] = O100l1lIl,
					["code"] = O100l1lIl and "RATE_LIMITED" or "NETWORK_ERROR",
					["message"] = O100l1lIl
							and "Cloudflare Edge temporarily rate limited (HTTP 429). Please retry shortly."
						or (
							"Could not connect to Cloudflare Auth Edge!"
							.. (type(l_1101l_l) == "string" and l_1101l_l or "")
						),
				}
		end
		syncServerClock(OlOIO1l1l["serverTime"])
		return OlOIO1l1l["success"] == true, OlOIO1l1l
	end
	local function requestScriptTicket(OO_I01lOO)
		if type(OO_I01lOO) ~= "string" or #OO_I01lOO == 0 then
			return nil, "MISSING_TOKEN"
		end
		local I0I011l0O = getHardwareId()
		local I1OlO1l1O = localPlayer and localPlayer["UserId"] or 0
		local lI1IO1l_O = tostring(game["PlaceId"] or "")
		local OOlI_1lII = tostring(game["GameId"] or "")
		local I00I01llI = game["JobId"] or ""
		local O1O0_1lOI = serverTime()
		local llOl01l0I = makeClientProof(OO_I01lOO, I0I011l0O, I1OlO1l1O, lI1IO1l_O, I00I01llI, O1O0_1lOI)
		local lI10I1l1l = {
			["sessionToken"] = OO_I01lOO,
			["hwid"] = I0I011l0O,
			["userId"] = I1OlO1l1O,
			["placeId"] = lI1IO1l_O,
			["gameId"] = OOlI_1lII,
			["jobId"] = I00I01llI,
			["ts"] = O1O0_1lOI,
			["clientSig"] = llOl01l0I,
		}
		local I1l001l_l, l1OlO1lIl = authRequest("/api/v1/script-ticket", "POST", lI10I1l1l, lI10I1l1l)
		if I1l001l_l and type(l1OlO1lIl) == "table" then
			syncServerClock(l1OlO1lIl["serverTime"])
			if
				l1OlO1lIl["success"] == true
				and type(l1OlO1lIl["scriptTicket"]) == "string"
				and #l1OlO1lIl["scriptTicket"] > 16
			then
				return l1OlO1lIl["scriptTicket"], nil
			end
		end
		local OOIIO1lll = (type(l1OlO1lIl) == "table" and (l1OlO1lIl["code"] or l1OlO1lIl["message"]))
			or "TICKET_FAILED"
		return nil, OOIIO1lll
	end
	local showKeyPrompt
	local function isInvalidKeyCode(O000_1l1O)
		return O000_1l1O == "KEY_EXPIRED"
			or O000_1l1O == "KEY_REVOKED"
			or O000_1l1O == "KEY_DELETED"
			or O000_1l1O == "INVALID_KEY"
	end
	local function saveLicenseKey(lOIOI_lII)
		local I0_O1_llI = normalizeLicenseKey(lOIOI_lII)
		if #I0_O1_llI <= 3 then
			return false
		end
		if getgenv then
			getgenv()["_SongHubSavedKey"] = I0_O1_llI
		end
		local lI1lO_lOI = false
		if writefile then
			local I__O0_l0I = pcall(writefile, fallbackKeyFilePath, I0_O1_llI)
			if I__O0_l0I then
				lI1lO_lOI = true
			end
			if makefolder then
				pcall(makefolder, "SongHub")
			end
			local I0lIO_l1l = pcall(writefile, keyFilePath, I0_O1_llI)
			if I0lIO_l1l then
				lI1lO_lOI = true
			end
		end
		return lI1lO_lOI
	end
	local function loadSavedLicenseKey()
		local III01_lIl = ""
		local l1I_O_lll = false
		local O0001_lOO = false
		if isfile and readfile then
			local ll111_l0O, O0OIl_l1O = pcall(isfile, keyFilePath)
			if ll111_l0O and O0OIl_l1O then
				local O_0_0_l_O, I_l_O_lII = pcall(readfile, keyFilePath)
				if O_0_0_l_O and type(I_l_O_lII) == "string" then
					local l0_0O_llI = normalizeLicenseKey(I_l_O_lII)
					if #l0_0O_llI > 3 then
						III01_lIl = l0_0O_llI
						l1I_O_lll = true
					end
				end
			end
			local lll_I_lOI, O1II0_l0I = pcall(isfile, fallbackKeyFilePath)
			if lll_I_lOI and O1II0_l0I then
				local O0_01_l1l, l0_OO_l_l = pcall(readfile, fallbackKeyFilePath)
				if O0_01_l1l and type(l0_OO_l_l) == "string" then
					local l0I1__lIl = normalizeLicenseKey(l0_OO_l_l)
					if #l0I1__lIl > 3 then
						if #III01_lIl == 0 then
							III01_lIl = l0I1__lIl
						end
						O0001_lOO = true
					end
				end
			end
		end
		if #III01_lIl == 0 and getgenv and type(getgenv()["_SongHubSavedKey"]) == "string" then
			local OI_I1_lll = normalizeLicenseKey(getgenv()["_SongHubSavedKey"])
			if #OI_I1_lll > 3 then
				III01_lIl = OI_I1_lll
			end
		end
		if #III01_lIl > 3 then
			if getgenv then
				getgenv()["_SongHubSavedKey"] = III01_lIl
			end
			if writefile then
				if not O0001_lOO then
					pcall(writefile, fallbackKeyFilePath, III01_lIl)
				end
				if not l1I_O_lll then
					if makefolder then
						pcall(makefolder, "SongHub")
					end
					pcall(writefile, keyFilePath, III01_lIl)
				end
			end
		end
		return III01_lIl
	end
	local function clearSavedLicenseKey()
		if getgenv then
			getgenv()["_SongHubSavedKey"] = nil
		end
		pcall(function()
			if delfile and isfile then
				if isfile(keyFilePath) then
					pcall(delfile, keyFilePath)
				end
				if isfile(fallbackKeyFilePath) then
					pcall(delfile, fallbackKeyFilePath)
				end
			elseif writefile then
				pcall(writefile, fallbackKeyFilePath, "")
				pcall(writefile, keyFilePath, "")
			end
		end)
	end
	local function IO00__l0O()
		if getgenv then
			local IOII__l1O = getgenv()["_SongHubRevokeCallbacks"]
			if type(IOII__l1O) == "table" then
				getgenv()["_SongHubRevokeCallbacks"] = {}
				for O01I__l_O, ll__1_lII in pairs(IOII__l1O) do
					if type(ll__1_lII) == "function" then
						pcall(ll__1_lII)
					end
				end
			end
			if getgenv()["AnimeGalaxiesHubShutdown"] then
				pcall(getgenv()["AnimeGalaxiesHubShutdown"])
			end
			local lIlO__llI = {
				"_SongHubKeyPromptWindow",
				"_HT_CurrentWindow",
				"__BlueLockFarmWindow",
				"__ThrowFoodWindow",
				"_JFC_Window",
				"_NetAFish_Window",
				"_Grimorio_Window",
				"_GB_Window",
				"__RaycityHubWindow",
				"_AG_Window",
			}
			getgenv()["_SongHubKeyPromptOpen"] = false
			for I0_l__lOI, IIIlO_l0I in ipairs(lIlO__llI) do
				local O00l1_l1l = getgenv()[IIIlO_l0I]
				if O00l1_l1l and type(O00l1_l1l) == "table" and O00l1_l1l["Destroy"] then
					pcall(function()
						O00l1_l1l["Destroy"](O00l1_l1l)
					end)
				end
				getgenv()[IIIlO_l0I] = nil
			end
			if getgenv()["_HT_WindUI"] and type(getgenv()["_HT_WindUI"]) == "table" then
				pcall(function()
					local III_I_l_l = getgenv()["_HT_WindUI"]
					if III_I_l_l["ScreenGui"] then
						III_I_l_l["ScreenGui"]:Destroy()
					end
					if III_I_l_l["NotificationGui"] then
						III_I_l_l["NotificationGui"]:Destroy()
					end
					if III_I_l_l["DropdownGui"] then
						III_I_l_l["DropdownGui"]:Destroy()
					end
					if III_I_l_l["TooltipGui"] then
						III_I_l_l["TooltipGui"]:Destroy()
					end
				end)
				getgenv()["_HT_WindUI"] = nil
			end
			getgenv()["_HT_ScriptRunId"] = -1
			getgenv()["_HuntingTogetherRunning"] = false
			getgenv()["_AG_RUNNING"] = nil
			getgenv()["__BlueLockFarmRunId"] = -1
			getgenv()["_GrimorioRunId"] = -1
			getgenv()["_GloryBoundRunId"] = -1
			getgenv()["_JumpForCasesRunning"] = -1
			getgenv()["_NetAFishRunId"] = -1
			getgenv()["__RaycityHubRunId"] = -1
			getgenv()["__ThrowFoodRunId"] = -1
		end
		pcall(function()
			local l0_lI_lIl = {}
			pcall(function()
				if gethui then
					table["insert"](l0_lI_lIl, gethui())
				end
			end)
			pcall(function()
				local IOOII_lll = game["GetService"](game, "CoreGui")
				table["insert"](l0_lI_lIl, IOOII_lll)
				local Ol10l_lOO = IOOII_lll["FindFirstChild"](IOOII_lll, "RobloxGui")
				if Ol10l_lOO then
					table["insert"](l0_lI_lIl, Ol10l_lOO)
				end
			end)
			pcall(function()
				if localPlayer then
					local lIOll_l0O = localPlayer["FindFirstChildOfClass"](localPlayer, "PlayerGui")
					if lIOll_l0O then
						table["insert"](l0_lI_lIl, lIOll_l0O)
					end
				end
			end)
			for IOI0I_l1O, O10_1_l_O in ipairs(l0_lI_lIl) do
				if O10_1_l_O then
					for l_00IIlII, l1110IllI in ipairs(O10_1_l_O["GetChildren"](O10_1_l_O)) do
						if l1110IllI["IsA"](l1110IllI, "ScreenGui") then
							local OOlOIIlOI = l1110IllI["Name"]
							if
								OOlOIIlOI["find"](OOlOIIlOI, "WindUI", 1, true)
								or OOlOIIlOI["find"](OOlOIIlOI, "SongHub", 1, true)
								or OOlOIIlOI["find"](OOlOIIlOI, "Raycity", 1, true)
								or OOlOIIlOI["find"](OOlOIIlOI, "Hunting", 1, true)
								or OOlOIIlOI["find"](OOlOIIlOI, "BlueLock", 1, true)
								or OOlOIIlOI["find"](OOlOIIlOI, "AnimeGalaxies", 1, true)
								or OOlOIIlOI["find"](OOlOIIlOI, "Grimorio", 1, true)
								or OOlOIIlOI["find"](OOlOIIlOI, "GloryBound", 1, true)
								or OOlOIIlOI["find"](OOlOIIlOI, "NetAFish", 1, true)
								or OOlOIIlOI["find"](OOlOIIlOI, "ThrowFood", 1, true)
								or OOlOIIlOI["find"](OOlOIIlOI, "JumpForCases", 1, true)
								or OOlOIIlOI["find"](OOlOIIlOI, "JFC", 1, true)
							then
								pcall(function()
									l1110IllI["Destroy"](l1110IllI)
								end)
							end
						end
					end
				end
			end
		end)
	end
	local function O1Ol0Il0I(lIOI1Il1l, Ol_1IIl_l, lI_IIIlIl)
		local l_l10Illl = (type(lIOI1Il1l) == "string" and #lIOI1Il1l > 0) and lIOI1Il1l
			or "Your license key has expired or session was terminated."
		warn("[Song Hub] \240\159\148\146 Session Ended: " .. l_l10Illl)
		if getgenv then
			if getgenv()["_SongHubShuttingDown"] then
				return
			end
			getgenv()["_SongHubShuttingDown"] = true
			local OO0_OIlOO = getgenv()["_SongHubAuth"] and getgenv()["_SongHubAuth"]["sessionToken"]
			getgenv()["_SongHubSessionExpired"] = true
			getgenv()["_SongHubSessionGeneration"] = (tonumber(getgenv()["_SongHubSessionGeneration"]) or 0) + 1
			getgenv()["_SongHubHeartbeatRunning"] = false
			getgenv()["_SongHubLoading"] = false
			getgenv()["_SongHubAuth"] =
				{ ["valid"] = false, ["revoked"] = true, ["reason"] = l_l10Illl, ["endedClock"] = os["clock"]() }
			if type(OO0_OIlOO) == "string" and #OO0_OIlOO > 0 then
				task["spawn"](closeSession, OO0_OIlOO)
			end
			local O0l11Il0O = getgenv()["_SongHubActiveGameThread"]
			getgenv()["_SongHubActiveGameThread"] = nil
			if O0l11Il0O then
				pcall(task["cancel"], O0l11Il0O)
			end
		end
		if lI_IIIlIl == true then
			clearSavedLicenseKey()
		end
		IO00__l0O()
		if getgenv then
			getgenv()["_SongHubShuttingDown"] = false
		end
		if Ol_1IIl_l ~= false and type(showKeyPrompt) == "function" then
			task["spawn"](function()
				task["wait"](0.2)
				showKeyPrompt(l_l10Illl)
			end)
		end
	end
	local function l_0lIIl1O(O1IllIl_O, lIl00IlII)
		local IO1I_IllI = tostring(O1IllIl_O or "") .. "|" .. tostring(lIl00IlII or 0) .. "|SH_AUTH_2026_V3"
		local lIIIlIlOI = 2166136261
		for Il1llIl0I = 1, #IO1I_IllI do
			lIIIlIlOI = (bit32["bxor"](lIIIlIlOI, string["byte"](IO1I_IllI, Il1llIl0I)) * 16777619) % 4294967296
		end
		return string["format"]("%08x", lIIIlIlOI)
	end
	local function O___0Il1l(ll0_0Il_l, lO_0IIlIl)
		local I010_Illl = tonumber(ll0_0Il_l and ll0_0Il_l["serverTime"])
		local l_1lIIlOO = tonumber(ll0_0Il_l and ll0_0Il_l["expiresAt"])
		local Il_l1Il0O = (ll0_0Il_l and ll0_0Il_l["whitelisted"] == true) or false
		local ll1O1Il1O = nil
		if l_1lIIlOO and l_1lIIlOO > 0 then
			local l_O11Il_O = (I010_Illl and I010_Illl > 0) and I010_Illl or os["time"]()
			local Ol10lIlII = l_1lIIlOO - l_O11Il_O
			if Ol10lIlII <= 0 then
				return false, "Your license key has expired."
			end
			ll1O1Il1O = os["clock"]() + Ol10lIlII
		end
		if getgenv then
			local O1IO0IllI = (ll0_0Il_l and ll0_0Il_l["sessionToken"]) or ""
			local ll0I1IlOI = localPlayer and localPlayer["UserId"] or 0
			local Ol__1Il0I = os["clock"]()
			getgenv()["_SongHubSessionGeneration"] = (tonumber(getgenv()["_SongHubSessionGeneration"]) or 0) + 1
			getgenv()["_SongHubSessionExpired"] = false
			getgenv()["_SongHubShuttingDown"] = false
			getgenv()["_SongHubKeyPromptOpen"] = false
			getgenv()["_SongHubAuth"] = {
				["valid"] = true,
				["revoked"] = false,
				["whitelisted"] = Il_l1Il0O,
				["key"] = lO_0IIlIl or "",
				["sessionToken"] = O1IO0IllI,
				["userId"] = ll0I1IlOI,
				["sig"] = l_0lIIl1O(O1IO0IllI, ll0I1IlOI),
				["expiresAt"] = l_1lIIlOO,
				["serverTime"] = I010_Illl,
				["expiresAtClock"] = ll1O1Il1O,
				["verifiedClock"] = Ol__1Il0I,
				["lastHeartbeatClock"] = Ol__1Il0I,
				["leaseUntil"] = Ol__1Il0I + 900,
			}
		end
		return true, nil
	end
	local function I__1lIl1l(I1l0lIl_l, l0_1_IlIl, l0_1OIlll)
		if not I1l0lIl_l or #I1l0lIl_l == 0 then
			return
		end
		local O0001IlOO = getgenv and getgenv()["_SongHubSessionGeneration"] or 0
		if getgenv then
			getgenv()["_SongHubHeartbeatRunning"] = true
		end
		local ll1IIIl0O = I1l0lIl_l
		if
			getgenv
			and type(getgenv()["_SongHubAuth"]) == "table"
			and getgenv()["_SongHubAuth"]["sessionToken"]
			and #getgenv()["_SongHubAuth"]["sessionToken"] > 0
		then
			ll1IIIl0O = getgenv()["_SongHubAuth"]["sessionToken"]
		elseif
			type(l0_1OIlll) == "table"
			and tonumber(l0_1OIlll["expiresAt"])
			and tonumber(l0_1OIlll["expiresAt"]) > 0
		then
			O___0Il1l(l0_1OIlll, l0_1_IlIl)
			O0001IlOO = getgenv and getgenv()["_SongHubSessionGeneration"] or O0001IlOO
		end
		local l0lllIl1O = 0
		task["spawn"](function()
			while true do
				if
					getgenv
					and (
						getgenv()["_SongHubSessionExpired"] == true
						or getgenv()["_SongHubSessionGeneration"] ~= O0001IlOO
					)
				then
					break
				end
				local l000lIl_O = getgenv and getgenv()["_SongHubAuth"]
				local IlIO0llII = l000lIl_O and tonumber(l000lIl_O["expiresAtClock"]) or nil
				local l00lOlllI = (type(ll1IIIl0O) == "string" and ll1IIIl0O["sub"](ll1IIIl0O, 1, 3) == "wl.")
				local OIl0IllOI = l00lOlllI and 300 or 210
				if IlIO0llII then
					local O1O_lll0I = IlIO0llII - os["clock"]()
					if O1O_lll0I <= 0 then
						OIl0IllOI = 0
					elseif O1O_lll0I < OIl0IllOI then
						OIl0IllOI = math["max"](0.5, O1O_lll0I)
					end
				end
				if OIl0IllOI > 0 then
					task["wait"](OIl0IllOI)
				end
				if
					getgenv
					and (
						getgenv()["_SongHubSessionExpired"] == true
						or getgenv()["_SongHubSessionGeneration"] ~= O0001IlOO
					)
				then
					break
				end
				l000lIl_O = getgenv and getgenv()["_SongHubAuth"]
				IlIO0llII = l000lIl_O and tonumber(l000lIl_O["expiresAtClock"]) or nil
				local OI1_Oll1l = {
					["sessionToken"] = ll1IIIl0O,
					["key"] = l0_1_IlIl or "",
					["hwid"] = getHardwareId(),
					["userId"] = localPlayer and localPlayer["UserId"] or 0,
					["username"] = localPlayer and localPlayer["Name"] or "",
					["jobId"] = game["JobId"] or "",
					["placeId"] = tostring(game["PlaceId"] or ""),
				}
				local OO__Oll_l, OI_l0llIl = authRequest("/api/v1/heartbeat", "POST", OI1_Oll1l, OI1_Oll1l)
				if
					getgenv
					and (
						getgenv()["_SongHubSessionExpired"] == true
						or getgenv()["_SongHubSessionGeneration"] ~= O0001IlOO
					)
				then
					break
				end
				local I1l1Ollll = false
				local l1I1_llOO = false
				local lO0I0ll0O = "Your license key has expired or session was closed."
				local IIO0Oll1O = false
				if OO__Oll_l and type(OI_l0llIl) == "table" then
					if OI_l0llIl["active"] == true then
						IIO0Oll1O = true
						l0lllIl1O = 0
						if type(OI_l0llIl["refreshedToken"]) == "string" and #OI_l0llIl["refreshedToken"] > 0 then
							ll1IIIl0O = OI_l0llIl["refreshedToken"]
							if l000lIl_O then
								l000lIl_O["sessionToken"] = ll1IIIl0O
							end
						end
						if l000lIl_O then
							l000lIl_O["lastHeartbeatClock"] = os["clock"]()
							l000lIl_O["leaseUntil"] = os["clock"]() + (tonumber(OI_l0llIl["leaseTtlSec"]) or 900)
							l000lIl_O["sig"] = l_0lIIl1O(ll1IIIl0O, localPlayer and localPlayer["UserId"] or 0)
						end
						local Il1I0ll_O = tonumber(OI_l0llIl["expiresAt"])
						local l1_O_llII = tonumber(OI_l0llIl["serverTime"])
						if OI_l0llIl["whitelisted"] == true and (not Il1I0ll_O or Il1I0ll_O <= 0) then
							if l000lIl_O then
								l000lIl_O["expiresAt"] = nil
								l000lIl_O["expiresAtClock"] = nil
							end
							IlIO0llII = nil
						elseif Il1I0ll_O and Il1I0ll_O > 0 then
							local OOI1llllI = (l1_O_llII and l1_O_llII > 0) and l1_O_llII or os["time"]()
							local OO___llOI = Il1I0ll_O - OOI1llllI
							if OO___llOI <= 0 then
								I1l1Ollll = true
								l1I1_llOO = true
								lO0I0ll0O = "Your license key has expired."
							elseif l000lIl_O then
								l000lIl_O["expiresAt"] = Il1I0ll_O
								l000lIl_O["serverTime"] = l1_O_llII
								l000lIl_O["expiresAtClock"] = os["clock"]() + OO___llOI
								IlIO0llII = l000lIl_O["expiresAtClock"]
							end
						end
					elseif OI_l0llIl["active"] == false or OI_l0llIl["success"] == false then
						local Olll0ll0I = tostring(OI_l0llIl["code"] or "")
						if type(OI_l0llIl["message"]) == "string" and #OI_l0llIl["message"] > 0 then
							lO0I0ll0O = OI_l0llIl["message"]
						end
						if isInvalidKeyCode(Olll0ll0I) then
							I1l1Ollll = true
							l1I1_llOO = true
						elseif Olll0ll0I == "WHITELIST_REMOVED" then
							I1l1Ollll = true
							l1I1_llOO = false
						elseif Olll0ll0I == "STATE_ERROR" or Olll0ll0I == "DO_THROW" then
						else
							local Ol11Ill1l, l_0I0ll_l = false, nil
							for IO1_IllIl = 1, 2 do
								Ol11Ill1l, l_0I0ll_l = verifyKey(l0_1_IlIl or "")
								if Ol11Ill1l then
									break
								end
								local OlIOOllll = type(l_0I0ll_l) == "table" and tostring(l_0I0ll_l["code"] or "") or ""
								if isInvalidKeyCode(OlIOOllll) then
									break
								end
								if IO1_IllIl < 2 then
									task["wait"](1.5)
								end
							end
							if
								getgenv
								and (
									getgenv()["_SongHubSessionExpired"] == true
									or getgenv()["_SongHubSessionGeneration"] ~= O0001IlOO
								)
							then
								break
							end
							if Ol11Ill1l and type(l_0I0ll_l) == "table" then
								IIO0Oll1O = true
								l0lllIl1O = 0
								if type(l_0I0ll_l["sessionToken"]) == "string" and #l_0I0ll_l["sessionToken"] > 0 then
									ll1IIIl0O = l_0I0ll_l["sessionToken"]
									if l000lIl_O then
										l000lIl_O["sessionToken"] = ll1IIIl0O
									end
								end
								if l000lIl_O then
									l000lIl_O["lastHeartbeatClock"] = os["clock"]()
									l000lIl_O["leaseUntil"] = os["clock"]() + 900
									l000lIl_O["sig"] = l_0lIIl1O(ll1IIIl0O, localPlayer and localPlayer["UserId"] or 0)
								end
								local lO1I_llOO = tonumber(l_0I0ll_l["expiresAt"])
								local OO1IOll0O = tonumber(l_0I0ll_l["serverTime"])
								if l_0I0ll_l["whitelisted"] == true and (not lO1I_llOO or lO1I_llOO <= 0) then
									if l000lIl_O then
										l000lIl_O["expiresAt"] = nil
										l000lIl_O["expiresAtClock"] = nil
									end
									IlIO0llII = nil
								elseif lO1I_llOO and lO1I_llOO > 0 then
									local lOI0lll1O = (OO1IOll0O and OO1IOll0O > 0) and OO1IOll0O or os["time"]()
									local Ol_l0ll_O = lO1I_llOO - lOI0lll1O
									if Ol_l0ll_O > 0 and l000lIl_O then
										l000lIl_O["expiresAt"] = lO1I_llOO
										l000lIl_O["serverTime"] = OO1IOll0O
										l000lIl_O["expiresAtClock"] = os["clock"]() + Ol_l0ll_O
										IlIO0llII = l000lIl_O["expiresAtClock"]
									end
								end
							elseif type(l_0I0ll_l) == "table" then
								local lIO_0llII = tostring(l_0I0ll_l["code"] or "")
								if isInvalidKeyCode(lIO_0llII) then
									I1l1Ollll = true
									l1I1_llOO = true
									if type(l_0I0ll_l["message"]) == "string" and #l_0I0ll_l["message"] > 0 then
										lO0I0ll0O = l_0I0ll_l["message"]
									end
								elseif lIO_0llII == "HWID_MISMATCH" or lIO_0llII == "MAX_SESSIONS_EXCEEDED" then
									l0lllIl1O = l0lllIl1O + 1
									if l0lllIl1O >= 2 then
										I1l1Ollll = true
										l1I1_llOO = false
										if type(l_0I0ll_l["message"]) == "string" and #l_0I0ll_l["message"] > 0 then
											lO0I0ll0O = l_0I0ll_l["message"]
										end
									end
								end
							end
						end
					end
				end
				if not I1l1Ollll and not IIO0Oll1O and IlIO0llII and os["clock"]() >= IlIO0llII then
					I1l1Ollll = true
					l1I1_llOO = true
					lO0I0ll0O = "Your license key has expired."
				end
				if I1l1Ollll then
					O1Ol0Il0I(lO0I0ll0O, true, l1I1_llOO)
					break
				end
				if not IIO0Oll1O and OIl0IllOI == 0 then
					task["wait"](5)
				end
			end
			if getgenv and getgenv()["_SongHubSessionGeneration"] == O0001IlOO then
				getgenv()["_SongHubHeartbeatRunning"] = false
			end
		end)
		local O__lllllI = false
		local OlI10llOI = false
		if getgenv then
			getgenv()["_SongHubTeleporting"] = false
		end
		pcall(function()
			if localPlayer and localPlayer["OnTeleport"] then
				local lO_0lll0I
				lO_0lll0I = localPlayer["OnTeleport"]:Connect(function(IlI11ll1l)
					if getgenv and getgenv()["_SongHubSessionGeneration"] ~= O0001IlOO then
						if lO_0lll0I then
							pcall(function()
								lO_0lll0I["Disconnect"](lO_0lll0I)
							end)
						end
						return
					end
					if
						IlI11ll1l == Enum["TeleportState"]["Started"]
						or IlI11ll1l == Enum["TeleportState"]["InProgress"]
					then
						OlI10llOI = true
						if getgenv then
							getgenv()["_SongHubTeleporting"] = true
						end
					elseif IlI11ll1l == Enum["TeleportState"]["Failed"] then
						OlI10llOI = false
						if getgenv then
							getgenv()["_SongHubTeleporting"] = false
						end
					end
				end)
			end
		end)
		local function OIO1lll_l()
			if O__lllllI then
				return
			end
			if getgenv and getgenv()["_SongHubSessionGeneration"] ~= O0001IlOO then
				return
			end
			if OlI10llOI or (getgenv and getgenv()["_SongHubTeleporting"] == true) then
				return
			end
			if type(ll1IIIl0O) ~= "string" or #ll1IIIl0O == 0 or ll1IIIl0O["sub"](ll1IIIl0O, 1, 3) == "wl." then
				return
			end
			O__lllllI = true
			closeSession(ll1IIIl0O)
		end
		pcall(function()
			local O0Ol1llIl = game["GetService"](game, "Players")
			if O0Ol1llIl and O0Ol1llIl["PlayerRemoving"] then
				local I1Ol0llll
				I1Ol0llll = O0Ol1llIl["PlayerRemoving"]:Connect(function(O110lllOO)
					if getgenv and getgenv()["_SongHubSessionGeneration"] ~= O0001IlOO then
						if I1Ol0llll then
							pcall(function()
								I1Ol0llll["Disconnect"](I1Ol0llll)
							end)
						end
						return
					end
					if O110lllOO == localPlayer then
						OIO1lll_l()
					end
				end)
			end
		end)
		pcall(function()
			if localPlayer and localPlayer["AncestryChanged"] then
				local l_OO0ll0O
				l_OO0ll0O = localPlayer["AncestryChanged"]:Connect(function(IOlOOll1O, O__01ll_O)
					if getgenv and getgenv()["_SongHubSessionGeneration"] ~= O0001IlOO then
						if l_OO0ll0O then
							pcall(function()
								l_OO0ll0O["Disconnect"](l_OO0ll0O)
							end)
						end
						return
					end
					if not O__01ll_O then
						OIO1lll_l()
					end
				end)
			end
		end)
		pcall(function()
			game["BindToClose"](game, function()
				OIO1lll_l()
			end)
		end)
	end
	local IIllIOOII = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz!#$%&()*+-;<=>?@^_`{|}~"
	local I11OOOOlI = nil
	local function I0ll1OOOI(O1IIIOO0I, l111OOO1l)
		if type(O1IIIOO0I) ~= "string" or O1IIIOO0I["sub"](O1IIIOO0I, 1, 7) ~= "SHENC4:" then
			return O1IIIOO0I, nil
		end
		if
			type(l111OOO1l) ~= "table"
			or type(l111OOO1l["sessionToken"]) ~= "string"
			or #l111OOO1l["sessionToken"] == 0
		then
			return nil, "missing envelope session context"
		end
		local IIlIIOO_l, O0I1_OOIl, II1l0OOll = O1IIIOO0I["match"](O1IIIOO0I, "^SHENC4:([0-9a-fA-F]+):(%d+):(.+)$")
		local l00_lOOOO = tonumber(O0I1_OOIl)
		if not IIlIIOO_l or not l00_lOOOO or l00_lOOOO <= 0 or not II1l0OOll or #II1l0OOll < 5 then
			return nil, "malformed SHENC4 envelope"
		end
		if not I11OOOOlI then
			I11OOOOlI = {}
			for ll_O_OO0O = 1, 85 do
				I11OOOOlI[string["byte"](IIllIOOII, ll_O_OO0O)] = ll_O_OO0O - 1
			end
		end
		local IlOl0OO1O = fnv1a32(
			l111OOO1l["sessionToken"] .. "|" .. tostring(l111OOO1l["userId"] or 0) .. "|" .. IIlIIOO_l .. "|SH_ENV4_K1"
		)
		local OO1IOOO_O = fnv1a32(
			IIlIIOO_l
				.. "|"
				.. l111OOO1l["sessionToken"]
				.. "|"
				.. tostring(l111OOO1l["placeId"] or "")
				.. "|SH_ENV4_K2"
		)
		local II1_OOOII = bit32["band"]
		local O01OlOOlI = bit32["bxor"]
		local I0l_OOOOI = bit32["rshift"]
		local l_0OOOO0I = string["byte"]
		local OIIO_OO1l = I11OOOOlI
		local II1_lOO_l = (
			type(buffer) == "table"
			and type(buffer["create"]) == "function"
			and type(buffer["writeu8"]) == "function"
			and type(buffer["tostring"]) == "function"
		)
		local l_lOOOOIl = II1_lOO_l and buffer["create"](l00_lOOOO) or nil
		local I11O0OOll = (not II1_lOO_l) and {} or nil
		local OO1llOOOO = (not II1_lOO_l) and {} or nil
		local ll1lIOO0O = 0
		local l1O_OOO1O = 1
		local I1_l_OO_O = string["char"]
		local l_0OIOOII = unpack or table["unpack"]
		local lO10_OOlI = 0
		local Il_O1OOOI = #II1l0OOll
		local O10l0OO0I = 1
		local IIIIIOO1l = { 0, 0, 0, 0 }
		while O10l0OO0I + 4 <= Il_O1OOOI and lO10_OOlI < l00_lOOOO do
			local l00l_OO_l = OIIO_OO1l[l_0OOOO0I(II1l0OOll, O10l0OO0I)]
			local OOO0IOOIl = OIIO_OO1l[l_0OOOO0I(II1l0OOll, O10l0OO0I + 1)]
			local OIIOOOOll = OIIO_OO1l[l_0OOOO0I(II1l0OOll, O10l0OO0I + 2)]
			local O0_0_OOOO = OIIO_OO1l[l_0OOOO0I(II1l0OOll, O10l0OO0I + 3)]
			local IlOO0OO0O = OIIO_OO1l[l_0OOOO0I(II1l0OOll, O10l0OO0I + 4)]
			if not l00l_OO_l or not OOO0IOOIl or not OIIOOOOll or not O0_0_OOOO or not IlOO0OO0O then
				return nil, "corrupt SHENC4 character"
			end
			local I0l_IOO1O = (((l00l_OO_l * 85 + OOO0IOOIl) * 85 + OIIOOOOll) * 85 + O0_0_OOOO) * 85 + IlOO0OO0O
			IIIIIOO1l[1] = II1_OOOII(I0l_OOOOI(I0l_IOO1O, 24), 255)
			IIIIIOO1l[2] = II1_OOOII(I0l_OOOOI(I0l_IOO1O, 16), 255)
			IIIIIOO1l[3] = II1_OOOII(I0l_OOOOI(I0l_IOO1O, 8), 255)
			IIIIIOO1l[4] = II1_OOOII(I0l_IOO1O, 255)
			for II_0IOO_O = 1, 4 do
				if lO10_OOlI >= l00_lOOOO then
					break
				end
				IlOl0OO1O = (multiply32(IlOl0OO1O, 1664525) + 1013904223) % 4294967296
				OO1IOOO_O = (multiply32(OO1IOOO_O, 1103515245) + 12345) % 4294967296
				local lI0Il0OII = II1_OOOII(O01OlOOlI(I0l_OOOOI(IlOl0OO1O, 24), I0l_OOOOI(OO1IOOO_O, 16)), 255)
				local lIlIO0OlI = O01OlOOlI(IIIIIOO1l[II_0IOO_O], lI0Il0OII)
				if II1_lOO_l then
					buffer["writeu8"](l_lOOOOIl, lO10_OOlI, lIlIO0OlI)
				else
					ll1lIOO0O = ll1lIOO0O + 1
					OO1llOOOO[ll1lIOO0O] = lIlIO0OlI
					if ll1lIOO0O >= 180 then
						I11O0OOll[l1O_OOO1O] = I1_l_OO_O(l_0OIOOII(OO1llOOOO, 1, ll1lIOO0O))
						l1O_OOO1O = l1O_OOO1O + 1
						ll1lIOO0O = 0
					end
				end
				lO10_OOlI = lO10_OOlI + 1
			end
			O10l0OO0I = O10l0OO0I + 5
		end
		if lO10_OOlI ~= l00_lOOOO then
			return nil, "truncated SHENC4 payload"
		end
		if II1_lOO_l then
			return buffer["tostring"](l_lOOOOIl), nil
		end
		if ll1lIOO0O > 0 then
			I11O0OOll[l1O_OOO1O] = I1_l_OO_O(l_0OIOOII(OO1llOOOO, 1, ll1lIOO0O))
		end
		return table["concat"](I11O0OOll), nil
	end
	local function I1Ol_0OOI(OOlll0O0I, IOIl10O1l)
		if type(OOlll0O0I) ~= "string" or OOlll0O0I["sub"](OOlll0O0I, 1, 7) ~= "SHENC5:" then
			return OOlll0O0I, nil, nil
		end
		if
			type(IOIl10O1l) ~= "table"
			or type(IOIl10O1l["sessionToken"]) ~= "string"
			or #IOIl10O1l["sessionToken"] == 0
		then
			return nil, "missing envelope session context", nil
		end
		local O_lO00O_l, IOIl_0OIl, I0l110Oll, l_OOI0OOO =
			OOlll0O0I["match"](OOlll0O0I, "^SHENC5:([0-9a-fA-F]+):([0-9a-fA-F]+):(%d+):(.+)$")
		local IO__00O0O = tonumber(I0l110Oll)
		if
			not O_lO00O_l
			or not IOIl_0OIl
			or #IOIl_0OIl ~= 16
			or not IO__00O0O
			or IO__00O0O <= 0
			or not l_OOI0OOO
			or #l_OOI0OOO < 5
		then
			return nil, "malformed SHENC5 envelope", nil
		end
		if not I11OOOOlI then
			I11OOOOlI = {}
			for O1I1I0O1O = 1, 85 do
				I11OOOOlI[string["byte"](IIllIOOII, O1I1I0O1O)] = O1I1I0O1O - 1
			end
		end
		local IlI_O0O_O = bit32["band"]
		local Il10I0OII = bit32["bxor"]
		local OI_O_0OlI = bit32["rshift"]
		local Ol0IO0OOI = bit32["lshift"]
		local IlIIl0O0I = string["byte"]
		local I1lO_0O1l = I11OOOOlI
		local Ol0000O_l = tostring(IOIl10O1l["userId"] or 0)
		local O1IlI0OIl = tostring(IOIl10O1l["placeId"] or 0)
		local l011I0Oll = tostring(IOIl10O1l["gameId"] or 0)
		local I01OO0OOO = fnv1a32(IOIl10O1l["sessionToken"] .. "|" .. Ol0000O_l .. "|" .. O_lO00O_l .. "|SH_L5A")
		local Ol_0I0O0O = fnv1a32(O_lO00O_l .. "|" .. O1IlI0OIl .. "|" .. l011I0Oll .. "|SH_L5B")
		local l_1100O1O = tonumber(IOIl_0OIl["sub"](IOIl_0OIl, 1, 8), 16) or 0
		local O000l0O_O = tonumber(IOIl_0OIl["sub"](IOIl_0OIl, 9, 16), 16) or 0
		local Il11_0OII = string["format"]("%08x%08x", Il10I0OII(l_1100O1O, I01OO0OOO), Il10I0OII(O000l0O_O, Ol_0I0O0O))
		local l_lll0OlI = fnv1a32(
			IOIl10O1l["sessionToken"] .. "|" .. Ol0000O_l .. "|" .. O_lO00O_l .. "|" .. Il11_0OII .. "|SH_ENV5_K1"
		)
		local II0I_0OOI =
			fnv1a32(Il11_0OII .. "|" .. O_lO00O_l .. "|" .. O1IlI0OIl .. "|" .. l011I0Oll .. "|SH_ENV5_K2")
		if II0I_0OOI == 0 then
			II0I_0OOI = 2654435769
		end
		local OO00I0O0I = IlI_O0O_O(Il10I0OII(l_lll0OlI, II0I_0OOI), 255)
		local O1l0_0O1l = (
			type(buffer) == "table"
			and type(buffer["create"]) == "function"
			and type(buffer["writeu8"]) == "function"
			and type(buffer["tostring"]) == "function"
		)
		local O__OO0O_l = O1l0_0O1l and buffer["create"](IO__00O0O) or nil
		local OlOOO0OIl = (not O1l0_0O1l) and {} or nil
		local lIIll0Oll = (not O1l0_0O1l) and {} or nil
		local I0_0O0OOO = 0
		local OI_lO0O0O = 1
		local IlI_O0O1O = string["char"]
		local IOlO_0O_O = unpack or table["unpack"]
		local O_ll_1OII = 0
		local OO0I11OlI = #l_OOI0OOO
		local I100I1OOI = 1
		local l0IOl1O0I = { 0, 0, 0, 0 }
		while I100I1OOI + 4 <= OO0I11OlI and O_ll_1OII < IO__00O0O do
			local l1_111O1l = I1lO_0O1l[IlIIl0O0I(l_OOI0OOO, I100I1OOI)]
			local l11OO1O_l = I1lO_0O1l[IlIIl0O0I(l_OOI0OOO, I100I1OOI + 1)]
			local IOII11OIl = I1lO_0O1l[IlIIl0O0I(l_OOI0OOO, I100I1OOI + 2)]
			local I0I_O1Oll = I1lO_0O1l[IlIIl0O0I(l_OOI0OOO, I100I1OOI + 3)]
			local llO111OOO = I1lO_0O1l[IlIIl0O0I(l_OOI0OOO, I100I1OOI + 4)]
			if not l1_111O1l or not l11OO1O_l or not IOII11OIl or not I0I_O1Oll or not llO111OOO then
				return nil, "corrupt SHENC5 character", nil
			end
			local OlIlI1O0O = (((l1_111O1l * 85 + l11OO1O_l) * 85 + IOII11OIl) * 85 + I0I_O1Oll) * 85 + llO111OOO
			l0IOl1O0I[1] = IlI_O0O_O(OI_O_0OlI(OlIlI1O0O, 24), 255)
			l0IOl1O0I[2] = IlI_O0O_O(OI_O_0OlI(OlIlI1O0O, 16), 255)
			l0IOl1O0I[3] = IlI_O0O_O(OI_O_0OlI(OlIlI1O0O, 8), 255)
			l0IOl1O0I[4] = IlI_O0O_O(OlIlI1O0O, 255)
			for OI_I_1O1O = 1, 4 do
				if O_ll_1OII >= IO__00O0O then
					break
				end
				l_lll0OlI = (multiply32(l_lll0OlI, 1664525) + 1013904223) % 4294967296
				II0I_0OOI = Il10I0OII(II0I_0OOI, Ol0IO0OOI(II0I_0OOI, 13))
				II0I_0OOI = Il10I0OII(II0I_0OOI, OI_O_0OlI(II0I_0OOI, 17))
				II0I_0OOI = Il10I0OII(II0I_0OOI, Ol0IO0OOI(II0I_0OOI, 5))
				local O10OO1O_O = IlI_O0O_O(Il10I0OII(OI_O_0OlI(l_lll0OlI, 24), OI_O_0OlI(II0I_0OOI, 16)), 255)
				local O0O101OII = l0IOl1O0I[OI_I_1O1O]
				local Il01I1OlI = Il10I0OII(Il10I0OII(O0O101OII, O10OO1O_O), OO00I0O0I)
				OO00I0O0I = O0O101OII
				if O1l0_0O1l then
					buffer["writeu8"](O__OO0O_l, O_ll_1OII, Il01I1OlI)
				else
					I0_0O0OOO = I0_0O0OOO + 1
					lIIll0Oll[I0_0O0OOO] = Il01I1OlI
					if I0_0O0OOO >= 180 then
						OlOOO0OIl[OI_lO0O0O] = IlI_O0O1O(IOlO_0O_O(lIIll0Oll, 1, I0_0O0OOO))
						OI_lO0O0O = OI_lO0O0O + 1
						I0_0O0OOO = 0
					end
				end
				O_ll_1OII = O_ll_1OII + 1
			end
			I100I1OOI = I100I1OOI + 5
		end
		if O_ll_1OII ~= IO__00O0O then
			return nil, "truncated SHENC5 payload", nil
		end
		if O1l0_0O1l then
			return buffer["tostring"](O__OO0O_l), nil, Il11_0OII
		end
		if I0_0O0OOO > 0 then
			OlOOO0OIl[OI_lO0O0O] = IlI_O0O1O(IOlO_0O_O(lIIll0Oll, 1, I0_0O0OOO))
		end
		return table["concat"](OlOOO0OIl), nil, Il11_0OII
	end
	local Ol_l01OOI = nil
	local l1lO_1O0I = false
	local lO_OI1O1l = nil
	local O1_Ol1O_l = false
	local function l1_Ol1OIl(l1__01Oll, IIO_11OOO)
		Ol_l01OOI = nil
		l1lO_1O0I = false
		lO_OI1O1l = nil
		O1_Ol1O_l = false
		local function I0O0I1O0O(l1l0_1O1O, llI1_1O_O)
			if tonumber(l1l0_1O1O) == 429 then
				O1_Ol1O_l = true
				Ol_l01OOI = "HTTP 429 rate limited"
				return true
			end
			if type(llI1_1O_O) == "string" then
				local l00O_1OII = llI1_1O_O["sub"](llI1_1O_O, 1, 512)
				if
					l00O_1OII["find"](l00O_1OII, "error code: 1027", 1, true)
					or l00O_1OII["find"](l00O_1OII, "temporarily rate limited", 1, true)
				then
					O1_Ol1O_l = true
					Ol_l01OOI = "Cloudflare Error 1027 rate limited"
					return true
				end
			end
			return false
		end
		local function lI0O11OlI(lOOlI1OOI)
			if type(lOOlI1OOI) == "string" then
				local lIO101O0I = lOOlI1OOI["sub"](lOOlI1OOI, 1, 512):gsub("^%s+", "")
				local OlO_I1O1l = lIO101O0I["match"](lIO101O0I, "^%-%-%s*ACCESS_DENIED:%s*(.-)[\r\n]")
					or lIO101O0I["match"](lIO101O0I, "^%-%-%s*ACCESS_DENIED:%s*(.+)$")
				if OlO_I1O1l or lIO101O0I["find"](lIO101O0I, "ACCESS_DENIED", 1, true) then
					l1lO_1O0I = true
					lO_OI1O1l = OlO_I1O1l or "Access denied: Your license key has expired or session is invalid."
					Ol_l01OOI = lO_OI1O1l
					return true
				end
			end
			return false
		end
		local function O10O01O_l(O____1OIl)
			if I0O0I1O0O(nil, O____1OIl) then
				return nil
			end
			if lI0O11OlI(O____1OIl) then
				return nil
			end
			if type(O____1OIl) ~= "string" or #O____1OIl <= 500 then
				Ol_l01OOI = "body too short ("
					.. tostring(type(O____1OIl) == "string" and #O____1OIl or type(O____1OIl))
					.. ")"
				return nil
			end
			local IOIIl1Oll = O____1OIl
			local I__O_1OOO = nil
			if IOIIl1Oll["sub"](IOIIl1Oll, 1, 7) == "SHENC5:" then
				local IO01_1O0O, O__l01O1O, II1__1O_O = I1Ol_0OOI(IOIIl1Oll, IIO_11OOO)
				if not IO01_1O0O then
					Ol_l01OOI = "SHENC5 decode error: " .. tostring(O__l01O1O)
					return nil
				end
				IOIIl1Oll = IO01_1O0O
				I__O_1OOO = II1__1O_O
			elseif IOIIl1Oll["sub"](IOIIl1Oll, 1, 7) == "SHENC4:" then
				local III_I_OII, lIO_I_OlI = I0ll1OOOI(IOIIl1Oll, IIO_11OOO)
				if not III_I_OII then
					Ol_l01OOI = "SHENC4 decode error: " .. tostring(lIO_I_OlI)
					return nil
				end
				IOIIl1Oll = III_I_OII
			end
			local I1IO0_OOI = IOIIl1Oll["sub"](IOIIl1Oll, 1, 512):gsub("^%s+", "")
			if I1IO0_OOI == "" or I1IO0_OOI["sub"](I1IO0_OOI, 1, 1) == "<" then
				Ol_l01OOI = "HTML or empty response"
				return nil
			end
			if
				I1IO0_OOI["find"](I1IO0_OOI, "403" .. ": Forbidden", 1, true)
				or I1IO0_OOI["find"](I1IO0_OOI, "404" .. ": Not Found", 1, true)
				or I1IO0_OOI["find"](I1IO0_OOI, "-- Game script" .. " not found", 1, true)
				or I1IO0_OOI["find"](I1IO0_OOI, "DEPLOYMENT_DISABLED", 1, true)
			then
				Ol_l01OOI = "HTTP error response: " .. I1IO0_OOI["sub"](I1IO0_OOI, 1, 48)
				return nil
			end
			local Ol00__O0I, IOIOI_O1l = (compileSource or loadstring)(IOIIl1Oll)
			if Ol00__O0I and II_OI_l == "anime_pixel_legends.luau" then
				local saved, saveError = pcall(function()
					assert(type(writefile) == "function", "writefile is unavailable")
					writefile("anime_pixel_legends.luau", IOIIl1Oll)
					if type(readfile) == "function" then
						assert(readfile("anime_pixel_legends.luau") == IOIIl1Oll, "file verification failed")
					end
				end)
				if saved then
					print("[Song Hub Capture] Saved anime_pixel_legends.luau (" .. tostring(#IOIIl1Oll) .. " bytes)")
				else
					warn("[Song Hub Capture] Save failed: " .. tostring(saveError))
				end
			end
			IOIIl1Oll = nil
			if Ol00__O0I then
				if I__O_1OOO then
					local O1OI0_O_l = false
					local OOO1O_OIl = I__O_1OOO
					I__O_1OOO = nil
					return function(...)
						local function OIOIl_Oll(l10I1_OOO)
							if O1OI0_O_l then
								return 0, ""
							end
							O1OI0_O_l = true
							local Ol1_1_O0O = OOO1O_OIl
							OOO1O_OIl = ""
							return bit32["bxor"](tonumber(l10I1_OOO) or 0, 1513918951), Ol1_1_O0O
						end
						local I1OlO_O1O, lII1__O_O = pcall(Ol00__O0I, OIOIl_Oll, ...)
						O1OI0_O_l = true
						OOO1O_OIl = ""
						if not I1OlO_O1O then
							error(lII1__O_O, 0)
						end
						return lII1__O_O
					end
				end
				return Ol00__O0I
			end
			Ol_l01OOI = "loadstring error: " .. tostring(IOIOI_O1l)
			return nil
		end
		local O00lI_OII = (type(l1__01Oll) == "string" and l1__01Oll["find"](l1__01Oll, "ticket=", 1, true) ~= nil)
		local ll0lO_OlI = false
		local O010__OOI = request or (http and http["request"]) or (syn and syn["request"]) or http_request
		if type(O010__OOI) == "function" then
			local I0O_l_O0I, I1II__O1l = pcall(O010__OOI, {
				["Url"] = l1__01Oll,
				["Method"] = "GET",
				["Headers"] = {
					["Cache-Control"] = "no-cache",
					["User-Agent"] = "Roblox/WinInet",
					["roblox-place-id"] = tostring(game["PlaceId"] or 0),
					["x-roblox-place-id"] = tostring(game["PlaceId"] or 0),
					["x-roblox-game-id"] = tostring(game["GameId"] or 0),
					["x-roblox-userid"] = tostring(localPlayer and localPlayer["UserId"] or 0),
				},
			})
			if I0O_l_O0I and type(I1II__O1l) == "table" then
				local l0I1I_O_l = tonumber(I1II__O1l["StatusCode"] or I1II__O1l["status_code"]) or 200
				local Il1OI_OIl = I1II__O1l["Body"] or I1II__O1l["body"]
				if l0I1I_O_l and l0I1I_O_l >= 200 and l0I1I_O_l < 600 then
					ll0lO_OlI = true
				end
				if I0O0I1O0O(l0I1I_O_l, Il1OI_OIl) then
					return nil, nil
				end
				if l0I1I_O_l == 401 or l0I1I_O_l == 403 then
					if not lI0O11OlI(Il1OI_OIl) then
						l1lO_1O0I = true
						lO_OI1O1l = "Access denied (HTTP "
							.. tostring(l0I1I_O_l)
							.. "): Key expired or invalid session."
						Ol_l01OOI = lO_OI1O1l
					end
					return nil, nil
				elseif l0I1I_O_l >= 500 and l0I1I_O_l < 600 then
					Ol_l01OOI = "HTTP " .. tostring(l0I1I_O_l) .. " transient edge error"
					return nil, nil
				elseif l0I1I_O_l >= 200 and l0I1I_O_l < 300 and type(Il1OI_OIl) == "string" then
					local O0O0__Oll = O10O01O_l(Il1OI_OIl)
					if O0O0__Oll then
						return true, O0O0__Oll
					end
					if l1lO_1O0I or O1_Ol1O_l then
						return nil, nil
					end
				else
					Ol_l01OOI = "request status " .. tostring(l0I1I_O_l)
				end
			elseif not I0O_l_O0I then
				Ol_l01OOI = "request error: " .. tostring(I1II__O1l)
			end
		end
		if O00lI_OII and ll0lO_OlI then
			return nil, nil
		end
		local l0_ll_OOO, O_I0l_O0O = pcall(function()
			return game:HttpGet(l1__01Oll)
		end)
		if l0_ll_OOO then
			local I00_I_O1O = O10O01O_l(O_I0l_O0O)
			if I00_I_O1O then
				return true, I00_I_O1O
			end
			if l1lO_1O0I or O1_Ol1O_l then
				return nil, nil
			end
		else
			local O_I01_O_O = tostring(O_I0l_O0O)
			Ol_l01OOI = "game:HttpGet error: " .. O_I01_O_O
			if O_I01_O_O["find"](O_I01_O_O, "429", 1, true) then
				O1_Ol1O_l = true
				return nil, nil
			end
			if O_I01_O_O["find"](O_I01_O_O, "403", 1, true) or O_I01_O_O["find"](O_I01_O_O, "Forbidden", 1, true) then
				l1lO_1O0I = true
				lO_OI1O1l = "Access denied (HTTP 403): Key expired or invalid session."
				return nil, nil
			end
		end
		return nil, nil
	end
	local function launchGameScript(Ol1I__OlI, IllI__OOI, IOO_O_O0I)
		if getgenv and getgenv()["_SongHubSessionExpired"] == true then
			if getgenv then
				getgenv()["_SongHubLoading"] = false
			end
			return
		end
		print(string["format"]("[Song Hub] \240\159\154\128 Launching %s securely...", l010O1l))
		local l_lOI_O1l = Ol1I__OlI or ""
		local l1l0O_O_l = (type(IOO_O_O0I) == "string" and #IOO_O_O0I > 16) and IOO_O_O0I or nil
		local l00l__OIl = localPlayer and localPlayer["UserId"] or 0
		local ll001_Oll = tostring(game["PlaceId"] or 0)
		local I1I0l_OOO = tostring(game["GameId"] or 0)
		local I0_O1_O0O = tostring(game["JobId"] or "")
		local function O1O10_O1O(OI0l1_O_O, Ol_l1IIII, I_11IIIlI)
			local Il101IIOI = (#Ol_l1IIII > 0) and ("&token=" .. Ol_l1IIII) or ""
			local I010III0I = (type(I_11IIIlI) == "string" and #I_11IIIlI > 0)
					and ("&ticket=" .. HttpService["UrlEncode"](HttpService, I_11IIIlI))
				or ""
			return authBaseUrl
				.. "/scripts/"
				.. l__1_Il
				.. "?v="
				.. OI0l1_O_O
				.. Il101IIOI
				.. I010III0I
				.. "&enc=7"
				.. "&placeId="
				.. ll001_Oll
				.. "&gameId="
				.. I1I0l_OOO
				.. "&userId="
				.. tostring(l00l__OIl)
				.. "&jobId="
				.. HttpService["UrlEncode"](HttpService, I0_O1_O0O)
		end
		local O_1IOII1l, II0_1II_l = nil, nil
		local IOOlOIIIl = false
		local l11O1IIll = { 1.0, 2.0, 3.5, 5.0 }
		for l0l1lIIOO = 1, 5 do
			local I_1IlII0O = tostring(os["time"]())
				.. "_"
				.. tostring(math["random"](1000, 9999))
				.. "_"
				.. tostring(l0l1lIIOO)
			local Ol0I1II1O = l1l0O_O_l
			l1l0O_O_l = nil
			if not Ol0I1II1O and #l_lOI_O1l > 0 then
				Ol0I1II1O = requestScriptTicket(l_lOI_O1l)
			end
			local I10OlII_O = O1O10_O1O(I_1IlII0O, l_lOI_O1l, Ol0I1II1O)
			local lI111IIII = {
				["sessionToken"] = l_lOI_O1l,
				["userId"] = l00l__OIl,
				["placeId"] = ll001_Oll,
				["gameId"] = I1I0l_OOO,
			}
			O_1IOII1l, II0_1II_l = l1_Ol1OIl(I10OlII_O, lI111IIII)
			if II0_1II_l then
				break
			end
			if O1_Ol1O_l then
				warn(
					"[Song Hub] \226\154\160\239\184\143 Cloudflare Edge temporarily rate limited (HTTP 429). Aborting retries to preserve quota."
				)
				break
			end
			if l1lO_1O0I then
				if not IOOlOIIIl then
					IOOlOIIIl = true
					local OO_l_IIlI, OI0O_IIOI = verifyKey(IllI__OOI or "")
					if
						OO_l_IIlI
						and type(OI0O_IIOI) == "table"
						and type(OI0O_IIOI["sessionToken"]) == "string"
						and #OI0O_IIOI["sessionToken"] > 0
					then
						l_lOI_O1l = OI0O_IIOI["sessionToken"]
						if getgenv and type(getgenv()["_SongHubAuth"]) == "table" then
							getgenv()["_SongHubAuth"]["sessionToken"] = l_lOI_O1l
							getgenv()["_SongHubAuth"]["leaseUntil"] = os["clock"]() + 900
							getgenv()["_SongHubAuth"]["sig"] = l_0lIIl1O(l_lOI_O1l, l00l__OIl)
						end
						local l_O0III0I = (
							type(OI0O_IIOI["scriptTicket"]) == "string" and #OI0O_IIOI["scriptTicket"] > 16
						)
								and OI0O_IIOI["scriptTicket"]
							or requestScriptTicket(l_lOI_O1l)
						local l01_lII1l = O1O10_O1O(I_1IlII0O .. "_r", l_lOI_O1l, l_O0III0I)
						O_1IOII1l, II0_1II_l = l1_Ol1OIl(l01_lII1l, {
							["sessionToken"] = l_lOI_O1l,
							["userId"] = l00l__OIl,
							["placeId"] = ll001_Oll,
							["gameId"] = I1I0l_OOO,
						})
						if II0_1II_l then
							break
						end
					elseif type(OI0O_IIOI) == "table" and isInvalidKeyCode(tostring(OI0O_IIOI["code"] or "")) then
						warn(
							"[Song Hub] \240\159\148\146 Edge rejected script launch: "
								.. tostring(OI0O_IIOI["message"] or lO_OI1O1l)
						)
						O1Ol0Il0I(
							OI0O_IIOI["message"] or lO_OI1O1l or "Access denied: Your license key has expired.",
							true,
							true
						)
						return
					end
				end
				if l1lO_1O0I then
					warn("[Song Hub] \240\159\148\146 Edge rejected script launch: " .. tostring(lO_OI1O1l))
					local l1I11II_l = type(lO_OI1O1l) == "string"
						and (
							lO_OI1O1l["lower"](lO_OI1O1l):find("expired", 1, true)
							or lO_OI1O1l["lower"](lO_OI1O1l):find("revoked", 1, true)
						)
					O1Ol0Il0I(
						lO_OI1O1l or "Access denied: Your license key has expired or session is invalid.",
						true,
						l1I11II_l == true
					)
					return
				end
			end
			if l0l1lIIOO < 5 then
				task["wait"](l11O1IIll[l0l1lIIOO] or 3.5)
			end
		end
		if not II0_1II_l then
			warn(
				"[Song Hub] \226\154\160\239\184\143 Failed to download from online endpoints! ("
					.. tostring(Ol_l01OOI)
					.. ") Checking local backup..."
			)
			if isfile and isfile("games/" .. l__1_Il) then
				local OlOIIIIIl, I1Il_IIll = pcall(readfile, "games/" .. l__1_Il)
				if OlOIIIIIl and type(I1Il_IIll) == "string" and #I1Il_IIll > 500 then
					local lll1IIIOO = loadstring(I1Il_IIll)
					if lll1IIIOO then
						O_1IOII1l = I1Il_IIll
						II0_1II_l = lll1IIIOO
					end
				end
			end
		else
			pcall(function()
				if delfile and isfile and isfile("games/" .. l__1_Il) then
					delfile("games/" .. l__1_Il)
				end
			end)
		end
		if getgenv and getgenv()["_SongHubSessionExpired"] == true then
			if getgenv then
				getgenv()["_SongHubLoading"] = false
			end
			return
		end
		if II0_1II_l then
			pcall(function()
				if writefile then
					if makefolder then
						pcall(makefolder, "autoexec")
					end
					local IOOI1II0O =
						'if not game:IsLoaded() then pcall(function() game.Loaded:Wait() end) local t0=os.clock() while not game:IsLoaded() and (os.clock()-t0)<25 do task.wait(0.25) end end\nlocal plrs=game:GetService("Players") local t1=os.clock() while not plrs.LocalPlayer and (os.clock()-t1)<15 do task.wait(0.25) end\nlocal t2=os.clock() while (game.PlaceId==0 or tostring(game.JobId or "")=="") and (os.clock()-t2)<6 do task.wait(0.2) end\ntask.wait(1.2)\nlocal thisJob=tostring(game.JobId or "")\nlocal function isDone()\n    if not getgenv then return false end\n    local g=getgenv()\n    if (g._HuntingTogetherRunning and g._HT_CurrentWindow) or (g._GloryBoundRunning and g._GB_Window) or (g._AG_Window) or (g._SongHubKeyPromptOpen and g._SongHubKeyPromptWindow) then return true end\n    if thisJob~="" and g._SongHubBootSuccessJob==thisJob and (os.clock()-(g._SongHubBootSuccessClock or 0))<15 then return true end\n    return false\nend\nif isDone() then return end\nif getgenv and getgenv()._SongHubLoading and (os.clock()-(getgenv()._SongHubLastLoad or 0))<25 then return end\nlocal rf=request or (http and http.request) or (syn and syn.request) or http_request\nlocal urls={\n    "https://raw.githubusercontent.com/songsarmseeha-commits/Song-Hub/main/loader.luau?v=",\n    "https://cdn.jsdelivr.net/gh/songsarmseeha-commits/Song-Hub@main/loader.luau?v=",\n    "https://raw.githubusercontent.com/songsarmseeha-commits/Song-Hub/main/Universal_Loader.luau?v="\n}\nlocal delays={1.5,2.5,4.0,6.0,8.0}\nfor a=1,6 do\n    if isDone() then return end\n    if getgenv and getgenv()._SongHubLoading and (os.clock()-(getgenv()._SongHubLastLoad or 0))<25 then task.wait(2.0) continue end\n    local cb=tostring(os.time()).."_"..tostring(math.random(100,999)).."_"..tostring(a)\n    local fn=nil\n    for _,u in ipairs(urls) do\n        local s=nil\n        if type(rf)=="function" then\n            local rOk,resp=pcall(rf,{Url=u..cb,Method="GET",Headers={["Cache-Control"]="no-cache"}})\n            if rOk and type(resp)=="table" and (tonumber(resp.StatusCode or resp.status_code) or 200)<300 then\n                s=resp.Body or resp.body\n            end\n        end\n        if type(s)~="string" or #s<=200 then\n            local ok,res=pcall(function() return game:HttpGet(u..cb) end)\n            if ok and type(res)=="string" and #res>200 then s=res end\n        end\n        if type(s)=="string" and #s>200 and s:sub(1,1)~="<" then\n            local f=loadstring(s)\n            if f then fn=f break end\n        end\n    end\n    if fn then\n        pcall(fn)\n        task.wait(2.0)\n        if isDone() or (getgenv and getgenv()._SongHubLoading) then return end\n    end\n    if a<6 then task.wait(delays[a] or 5.0) end\nend\n'
					writefile("autoexec/SongHub.luau", IOOI1II0O)
					if delfile and isfile then
						if isfile("autoexec/SongHub.lua") then
							pcall(delfile, "autoexec/SongHub.lua")
						end
						if isfile("autoexec/SongHub_GloryBound.luau") then
							pcall(delfile, "autoexec/SongHub_GloryBound.luau")
						end
					end
				end
			end)
			print("[Song Hub] \226\156\133 Successfully compiled " .. l010O1l .. " (Online Latest)! Launching UI...")
			if getgenv then
				getgenv()["_SongHubBootSuccessJob"] = tostring(game["JobId"] or "")
				getgenv()["_SongHubBootSuccessClock"] = os["clock"]()
				getgenv()["_SongHubLoading"] = false
			end
			local O_l__II1O = task["spawn"](function()
				local l1OI_II_O, IOOOIIIII = pcall(II0_1II_l)
				if not l1OI_II_O then
					warn("[Song Hub] \226\154\160\239\184\143 Game script runtime error: " .. tostring(IOOOIIIII))
					if getgenv then
						getgenv()["_SongHubBootSuccessJob"] = nil
					end
				end
			end)
			if getgenv then
				getgenv()["_SongHubActiveGameThread"] = O_l__II1O
			end
		else
			if getgenv then
				getgenv()["_SongHubBootSuccessJob"] = nil
				getgenv()["_SongHubLoading"] = false
			end
			warn("[Song Hub] \226\157\140 Could not download or compile " .. II_OI_l .. " from Cloudflare Edge!")
		end
	end
	local function IlO1lIIlI()
		local IlIllIIOI = {
			"https://github.com/Footagesus/WindUI/releases/latest/download/main.lua",
			"https://raw.githubusercontent.com/Footagesus/WindUI/main/dist/main.lua",
		}
		for l_I0_II0I, l_O__II1l in ipairs(IlIllIIOI) do
			local I0_11II_l, IO_00IIIl = l1_Ol1OIl(l_O__II1l)
			if IO_00IIIl then
				local IIl_1IIll, I1O0IIIOO = pcall(IO_00IIIl)
				if IIl_1IIll and type(I1O0IIIOO) == "table" and I1O0IIIOO["CreateWindow"] then
					return I1O0IIIOO
				end
			end
		end
		if isfile and readfile and isfile("WindUI_cache.lua") then
			local lII_OII0O, Il1I_II1O = pcall(readfile, "WindUI_cache.lua")
			if lII_OII0O and type(Il1I_II1O) == "string" and #Il1I_II1O > 10000 then
				local O_11OII_O = loadstring(Il1I_II1O)
				if O_11OII_O then
					local llI01lIII, II_1OlIlI = pcall(O_11OII_O)
					if llI01lIII and type(II_1OlIlI) == "table" and II_1OlIlI["CreateWindow"] then
						return II_1OlIlI
					end
				end
			end
		end
		return nil
	end
	showKeyPrompt = function(l1lO0lIOI)
		if getgenv then
			getgenv()["_SongHubLoading"] = false
			if getgenv()["_SongHubKeyPromptOpen"] and getgenv()["_SongHubKeyPromptWindow"] then
				return
			end
			getgenv()["_SongHubKeyPromptOpen"] = true
		end
		local O_1O0lI0I = IlO1lIIlI()
		if not O_1O0lI0I then
			if getgenv then
				getgenv()["_SongHubKeyPromptOpen"] = false
				getgenv()["_SongHubLoading"] = false
			end
			warn(
				"[Song Hub] \226\157\140 Failed to load WindUI framework for Key System! Reason: "
					.. tostring(Ol_l01OOI)
			)
			return
		end
		if getgenv and getgenv()["_SongHubKeyPromptWindow"] then
			pcall(function()
				getgenv()["_SongHubKeyPromptWindow"]:Destroy()
			end)
			getgenv()["_SongHubKeyPromptWindow"] = nil
		end
		local IO10IlI1l = O_1O0lI0I["CreateWindow"](O_1O0lI0I, {
			["Title"] = "Song Hub | Key System",
			["Icon"] = "shield-check",
			["Author"] = "Cloudflare Edge Auth",
			["Folder"] = "SongHub",
			["Size"] = UDim2["fromOffset"](480, 380),
			["Transparent"] = true,
			["Theme"] = "Dark",
			["Acrylic"] = false,
			["Resizable"] = false,
		})
		if getgenv then
			getgenv()["_SongHubKeyPromptWindow"] = IO10IlI1l
			pcall(function()
				IO10IlI1l["OnDestroy"](IO10IlI1l, function()
					if getgenv()["_SongHubKeyPromptWindow"] == IO10IlI1l then
						getgenv()["_SongHubKeyPromptWindow"] = nil
						getgenv()["_SongHubKeyPromptOpen"] = false
					end
				end)
			end)
		end
		pcall(function()
			local llOIOlI_l = game["GetService"](game, "UserInputService")
			local IO__OlIIl = {
				(typeof(gethui) == "function" and gethui()) or nil,
				game["GetService"](game, "CoreGui"),
				localPlayer and localPlayer["FindFirstChild"](localPlayer, "PlayerGui"),
			}
			local function OI_1llIll(lO110lIOO)
				if lO110lIOO["IsA"](lO110lIOO, "ScreenGui") then
					local ll1_0lI0O = lO110lIOO["Name"]
					if
						ll1_0lI0O["find"](ll1_0lI0O, "WindUI")
						or ll1_0lI0O["find"](ll1_0lI0O, "RaycityHub")
						or ll1_0lI0O["find"](ll1_0lI0O, "SongHub")
					then
						lO110lIOO["DisplayOrder"] = 999999
						lO110lIOO["ZIndexBehavior"] = Enum["ZIndexBehavior"]["Sibling"]
						if not lO110lIOO["FindFirstChild"](lO110lIOO, "_MouseUnlockerModal") then
							local OI1O0lI1O = Instance["new"]("TextButton")
							OI1O0lI1O["Name"] = "_MouseUnlockerModal"
							OI1O0lI1O["Size"] = UDim2["new"](0, 0, 0, 0)
							OI1O0lI1O["Position"] = UDim2["new"](0, 0, 0, 0)
							OI1O0lI1O["BackgroundTransparency"] = 1
							OI1O0lI1O["Text"] = ""
							OI1O0lI1O["Modal"] = true
							OI1O0lI1O["Active"] = false
							OI1O0lI1O["Selectable"] = false
							OI1O0lI1O["Parent"] = lO110lIOO
						end
					end
				end
			end
			for O__O1lI_O, lI1I_lIII in ipairs(IO__OlIIl) do
				if lI1I_lIII then
					for O1lIOlIlI, OlOO_lIOI in ipairs(lI1I_lIII["GetDescendants"](lI1I_lIII)) do
						OI_1llIll(OlOO_lIOI)
					end
					lI1I_lIII["DescendantAdded"]:Connect(function(O10_1lI0I)
						task["wait"](0.02)
						OI_1llIll(O10_1lI0I)
					end)
				end
			end
			llOIOlI_l["MouseIconEnabled"] = true
			if llOIOlI_l["MouseBehavior"] == Enum["MouseBehavior"]["LockCenter"] then
				llOIOlI_l["MouseBehavior"] = Enum["MouseBehavior"]["Default"]
			end
		end)
		local I00l0lI1l = IO10IlI1l["Tab"](IO10IlI1l, { ["Title"] = "Key Verification", ["Icon"] = "key" })
		local O_OO0lI_l = (type(l1lO0lIOI) == "string" and #l1lO0lIOI > 0)
		local l_1OllIIl = O_OO0lI_l
				and ("\226\154\160\239\184\143 " .. l1lO0lIOI .. "\n\nPlease enter a new valid license key or claim a free 24h key below.")
			or "This Hub is protected by Song Hub Edge Whitelist.\nPlease enter your key to continue.\nDirect whitelisted users bypass this automatically."
		local O0_OIlIll = I00l0lI1l["Paragraph"](I00l0lI1l, {
			["Title"] = O_OO0lI_l and "License Verification Required" or "License Key Required",
			["Desc"] = l_1OllIIl,
			["Image"] = O_OO0lI_l and "alert-triangle" or "lock",
		})
		local function O1IlOlIOO(O0I10lI0O, l1_O0lI1O, O00lllI_O)
			pcall(function()
				if O0_OIlIll and type(O0_OIlIll["SetTitle"]) == "function" then
					O0_OIlIll["SetTitle"](O0_OIlIll, O0I10lI0O)
				end
				if O0_OIlIll and type(O0_OIlIll["SetDesc"]) == "function" then
					O0_OIlIll["SetDesc"](O0_OIlIll, l1_O0lI1O)
				elseif O0_OIlIll and type(O0_OIlIll["SetContent"]) == "function" then
					O0_OIlIll["SetContent"](O0_OIlIll, l1_O0lI1O)
				end
				if O00lllI_O and O0_OIlIll and type(O0_OIlIll["SetImage"]) == "function" then
					O0_OIlIll["SetImage"](O0_OIlIll, O00lllI_O)
				end
			end)
		end
		if O_OO0lI_l then
			pcall(function()
				O_1O0lI0I["Notify"](O_1O0lI0I, {
					["Title"] = "Session Ended \240\159\148\146",
					["Content"] = l1lO0lIOI,
					["Duration"] = 6,
					["Icon"] = "alert-triangle",
				})
			end)
		end
		local lO1O_lIII = loadSavedLicenseKey()
		local I11IllIlI = lO1O_lIII
		local OII01lIOI = false
		local l00lIlI0I = nil
		local function lOl1OlI1l()
			local l1O00lI_l = ""
			pcall(function()
				local I_OIOlIIl = {
					(typeof(gethui) == "function" and gethui()) or nil,
					game["GetService"](game, "CoreGui"),
					localPlayer and localPlayer["FindFirstChildOfClass"](localPlayer, "PlayerGui"),
				}
				for Oll_1lIll, ll1O0lIOO in ipairs(I_OIOlIIl) do
					if ll1O0lIOO then
						for OlI01lI0O, O0_l_lI1O in ipairs(ll1O0lIOO["GetDescendants"](ll1O0lIOO)) do
							if O0_l_lI1O["IsA"](O0_l_lI1O, "TextBox") and O0_l_lI1O["Visible"] then
								local l1lIOlI_O = O0_l_lI1O["FindFirstAncestorWhichIsA"](O0_l_lI1O, "ScreenGui")
								if not l1lIOlI_O or l1lIOlI_O["Enabled"] then
									local IO0IlOIII = true
									local OOlO_OIlI = O0_l_lI1O["Parent"]
									while OOlO_OIlI and OOlO_OIlI ~= l1lIOlI_O and IO0IlOIII do
										if OOlO_OIlI["IsA"](OOlO_OIlI, "GuiObject") and not OOlO_OIlI["Visible"] then
											IO0IlOIII = false
										end
										OOlO_OIlI = OOlO_OIlI["Parent"]
									end
									if IO0IlOIII then
										local l0I1_OIOI = O0_l_lI1O["PlaceholderText"] or ""
										if l0I1_OIOI["find"](l0I1_OIOI, "SONGHUB", 1, true) then
											local O0_10OI0I = O0_l_lI1O["Text"] or ""
											if #O0_10OI0I > 0 then
												l1O00lI_l = O0_10OI0I
											end
										end
									end
								end
							end
						end
					end
				end
			end)
			if #l1O00lI_l > 0 then
				return l1O00lI_l
			end
			pcall(function()
				if l00lIlI0I and type(l00lIlI0I["Value"]) == "string" and #l00lIlI0I["Value"] > 0 then
					l1O00lI_l = l00lIlI0I["Value"]
				end
			end)
			return l1O00lI_l
		end
		l00lIlI0I = I00l0lI1l["Input"](I00l0lI1l, {
			["Title"] = "Enter License Key",
			["Desc"] = "Paste your license key here (e.g. FREE-XXXX or SONGHUB-XXXX)",
			["Placeholder"] = "SONGHUB-XXXX-XXXX-XXXX",
			["Value"] = lO1O_lIII,
			["Callback"] = function(III__OI1l)
				local Il0O0OI_l = normalizeLicenseKey(III__OI1l)
				if #Il0O0OI_l > 0 or #(III__OI1l or "") == 0 then
					I11IllIlI = Il0O0OI_l
				end
			end,
		})
		I00l0lI1l["Button"](I00l0lI1l, {
			["Title"] = "\240\159\148\147 Verify & Unlock Song Hub",
			["Desc"] = "Verify key and start script",
			["Icon"] = "check-circle",
			["Callback"] = function()
				if OII01lIOI then
					return
				end
				local OI0llOIIl = normalizeLicenseKey(lOl1OlI1l())
				if #OI0llOIIl > 0 then
					I11IllIlI = OI0llOIIl
				else
					I11IllIlI = normalizeLicenseKey(I11IllIlI)
				end
				if #I11IllIlI == 0 then
					O1IlOlIOO(
						"Key Required",
						"Please paste or type your license key into the box below first.",
						"alert-circle"
					)
					O_1O0lI0I["Notify"](O_1O0lI0I, {
						["Title"] = "Error",
						["Content"] = "Please enter a license key!",
						["Duration"] = 3,
						["Icon"] = "alert-circle",
					})
					return
				end
				OII01lIOI = true
				O1IlOlIOO("Verifying Key...", "Contacting Cloudflare Edge for key: " .. I11IllIlI, "loader")
				O_1O0lI0I["Notify"](O_1O0lI0I, {
					["Title"] = "Verifying",
					["Content"] = "Contacting Cloudflare Edge...",
					["Duration"] = 2,
					["Icon"] = "loader",
				})
				local Ol01_OIll, lIlllOIOO = verifyKey(I11IllIlI)
				if Ol01_OIll then
					local lO_01OI0O, II_l1OI1O = O___0Il1l(lIlllOIOO, I11IllIlI)
					if not lO_01OI0O then
						OII01lIOI = false
						clearSavedLicenseKey()
						local l10I1OI_O = II_l1OI1O or "Invalid or expired key!"
						O1IlOlIOO("Access Denied \226\157\140", l10I1OI_O, "x-circle")
						O_1O0lI0I["Notify"](O_1O0lI0I, {
							["Title"] = "Access Denied \226\157\140",
							["Content"] = l10I1OI_O,
							["Duration"] = 5,
							["Icon"] = "x-circle",
						})
						return
					end
					saveLicenseKey(I11IllIlI)
					I__1lIl1l(lIlllOIOO["sessionToken"], I11IllIlI, lIlllOIOO)
					O_1O0lI0I["Notify"](O_1O0lI0I, {
						["Title"] = "Access Granted! \226\156\168",
						["Content"] = (lIlllOIOO and lIlllOIOO["message"]) or "Welcome to Song Hub!",
						["Duration"] = 4,
						["Icon"] = "sparkles",
					})
					local l00O0OIII = lIlllOIOO and lIlllOIOO["sessionToken"] or ""
					local O_OlIOIlI = lIlllOIOO and lIlllOIOO["scriptTicket"] or nil
					local l00_lOIOI = I11IllIlI
					task["spawn"](function()
						task["wait"](0.9)
						if getgenv then
							getgenv()["_SongHubKeyPromptOpen"] = false
							getgenv()["_SongHubKeyPromptWindow"] = nil
						end
						pcall(function()
							IO10IlI1l["Destroy"](IO10IlI1l)
						end)
						task["wait"](0.05)
						launchGameScript(l00O0OIII, l00_lOIOI, O_OlIOIlI)
					end)
				else
					OII01lIOI = false
					local OI___OI0I = lIlllOIOO and lIlllOIOO["code"]
					if isInvalidKeyCode(OI___OI0I) then
						clearSavedLicenseKey()
					end
					local l1Ol1OI1l = (lIlllOIOO and lIlllOIOO["message"]) or "Invalid or expired key!"
					O1IlOlIOO("Access Denied \226\157\140", l1Ol1OI1l, "x-circle")
					O_1O0lI0I["Notify"](O_1O0lI0I, {
						["Title"] = "Access Denied \226\157\140",
						["Content"] = l1Ol1OI1l,
						["Duration"] = 5,
						["Icon"] = "x-circle",
					})
				end
			end,
		})
		I00l0lI1l["Button"](I00l0lI1l, {
			["Title"] = "\240\159\140\144 Get Free 24h Key (Web Portal)",
			["Desc"] = "Copy GetKey Web Portal URL to clipboard",
			["Icon"] = "link",
			["Callback"] = function()
				if setclipboard then
					setclipboard(l_I011O)
					O_1O0lI0I["Notify"](O_1O0lI0I, {
						["Title"] = "Copied",
						["Content"] = "GetKey URL copied to clipboard! Paste into browser.",
						["Duration"] = 4,
						["Icon"] = "clipboard-check",
					})
				end
			end,
		})
		I00l0lI1l["Button"](I00l0lI1l, {
			["Title"] = "\240\159\146\172 Join Discord Community",
			["Desc"] = "Copy Discord invite link to clipboard",
			["Icon"] = "external-link",
			["Callback"] = function()
				if setclipboard then
					setclipboard(lO000_O)
					O_1O0lI0I["Notify"](O_1O0lI0I, {
						["Title"] = "Copied",
						["Content"] = "Discord invite link copied to clipboard!",
						["Duration"] = 3,
						["Icon"] = "clipboard-check",
					})
				end
			end,
		})
	end
	local l11OOOI_l = nil
	local lI0IIOIIl = loadSavedLicenseKey()
	local I1IIIOIll = { 1.5, 2.5, 4.0, 6.0, 8.0 }
	if #lI0IIOIIl > 3 then
		local I0__1OIOO, O110_OI0O = false, nil
		for I_I0lOI1O = 1, 6 do
			I0__1OIOO, O110_OI0O = verifyKey(lI0IIOIIl)
			if I0__1OIOO then
				break
			end
			if type(O110_OI0O) == "table" then
				local I1llOOI_O = tostring(O110_OI0O["code"] or "")
				if O110_OI0O["rateLimited"] == true then
					break
				end
				if isInvalidKeyCode(I1llOOI_O) then
					break
				end
				if not O110_OI0O["networkError"] and I_I0lOI1O >= 2 then
					break
				end
			end
			if I_I0lOI1O < 6 then
				task["wait"](I1IIIOIll[I_I0lOI1O] or 5.0)
			end
		end
		if I0__1OIOO then
			local Il1IlOIII = O110_OI0O["whitelisted"] == true
			local IlII0OIlI = Il1IlOIII and "" or lI0IIOIIl
			local OO_I1OIOI, IOlllOI0I = O___0Il1l(O110_OI0O, IlII0OIlI)
			if OO_I1OIOI then
				if not Il1IlOIII then
					saveLicenseKey(lI0IIOIIl)
				end
				if Il1IlOIII then
					print(
						string["format"](
							"[Song Hub] \226\156\133 Direct Whitelist passed! Welcome %s (%s)",
							localPlayer["Name"],
							O110_OI0O["role"] or "VIP/Owner"
						)
					)
				else
					print(
						string["format"](
							"[Song Hub] \226\156\133 Key Verified from Cache! Type: %s (Live Sessions: %s/%s)",
							O110_OI0O["keyType"] or "Active",
							tostring(O110_OI0O["activeSessionsCount"] or 1),
							tostring(O110_OI0O["maxSessions"] or 1)
						)
					)
				end
				I__1lIl1l(O110_OI0O["sessionToken"] or "", IlII0OIlI, O110_OI0O)
				launchGameScript(O110_OI0O["sessionToken"] or "", IlII0OIlI, O110_OI0O["scriptTicket"])
				return
			else
				if not Il1IlOIII then
					clearSavedLicenseKey()
				end
				O1Ol0Il0I(IOlllOI0I, false, not Il1IlOIII)
				l11OOOI_l = IOlllOI0I
			end
		elseif type(O110_OI0O) == "table" then
			if O110_OI0O["rateLimited"] == true then
				warn(
					"[Song Hub] \226\154\160\239\184\143 Auth Edge rate limited (HTTP 429). Keeping saved key intact \226\128\148 retry shortly."
				)
				if getgenv then
					getgenv()["_SongHubLoading"] = false
				end
				return
			end
			local IOlO_OI1l = tostring(O110_OI0O["code"] or "")
			if isInvalidKeyCode(IOlO_OI1l) then
				clearSavedLicenseKey()
				O1Ol0Il0I(O110_OI0O["message"] or "Saved key is no longer valid.", false, true)
			end
			if type(O110_OI0O["message"]) == "string" and #O110_OI0O["message"] > 0 then
				l11OOOI_l = O110_OI0O["message"]
			end
		end
	else
		local OOI_0OI_l, O_O10OIIl = false, nil
		for OO__0OIll = 1, 6 do
			OOI_0OI_l, O_O10OIIl = verifyKey("")
			if OOI_0OI_l and type(O_O10OIIl) == "table" and O_O10OIIl["whitelisted"] then
				break
			end
			if type(O_O10OIIl) == "table" then
				if O_O10OIIl["rateLimited"] == true then
					warn("[Song Hub] \226\154\160\239\184\143 Auth Edge rate limited (HTTP 429). Retry shortly.")
					if getgenv then
						getgenv()["_SongHubLoading"] = false
					end
					return
				end
				if O_O10OIIl["code"] == "MISSING_KEY" then
					break
				end
			end
			if OO__0OIll < 6 then
				task["wait"](I1IIIOIll[OO__0OIll] or 5.0)
			end
		end
		if OOI_0OI_l and type(O_O10OIIl) == "table" and O_O10OIIl["whitelisted"] then
			local l0Il0OIOO = O___0Il1l(O_O10OIIl, "")
			if l0Il0OIOO then
				print(
					string["format"](
						"[Song Hub] \226\156\133 Direct Whitelist passed! Welcome %s (%s)",
						localPlayer["Name"],
						O_O10OIIl["role"] or "VIP/Owner"
					)
				)
				I__1lIl1l(O_O10OIIl["sessionToken"] or "", "", O_O10OIIl)
				launchGameScript(O_O10OIIl["sessionToken"] or "", "", O_O10OIIl["scriptTicket"])
				return
			end
		end
	end
	showKeyPrompt(l11OOOI_l)
end)()
