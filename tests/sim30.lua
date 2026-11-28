-- Leiser Standard (ab 1.7.1): AH-Suche aus, Chat-Meldungen aus (nur die Versionsmeldung).
-- lua51 sim30.lua <GuildERP.lua>
dofile((arg[0]:gsub("sim30%.lua$", "")) .. "stubs.lua")
GetItemInfo = nil
C_Item = { GetItemIconByID = function(id) return "icon" .. id end }
Minimap = CreateFrame("Frame", "Minimap")
local anfragen = 0
C_AuctionHouse = {
  MakeItemKey = function(id) return { itemID = id } end,
  SendSearchQuery = function() anfragen = anfragen + 1 end,
  SendBrowseQuery = function() end,
  ReplicateItems = function() anfragen = anfragen + 1 end,
  GetNumReplicateItems = function() return 0 end,
}
local function neu(optionen)
    GuildERPData = {
        characters = { ["Forever-Zwerg"] = { name = "Zwerg", faction = "Alliance",
            recipes = { ["Schmiedekunst"] = { [1] = true } }, bags = {}, bank = {} } },
        recipes = { [1] = { name = "Kupferbarren schmieden", profession = "Schmiedekunst", itemID = 2840,
            reagents = { { itemID = 2770, count = 1 } } } },
        items = {}, settings = { optionen = optionen }, orders = {}, plans = {},
    }
end
local fehler = 0
local function pruefe(ok, text)
    if not ok then fehler = fehler + 1; realPrint("FEHLER " .. text) else realPrint("ok     " .. text) end
end
local function gedruckt(muster)
    for _, t in ipairs(printed) do if string.find(t, muster, 1, true) then return true end end
    return false
end

-- 1) Standard: nichts eingestellt
PLAYER = { name = "Zwerg", realm = "Forever", faction = "Alliance", class = "WARRIOR", zone = "Eisenschmiede" }
neu(nil)
assert(loadfile(arg[1]))()
Fire("PLAYER_LOGIN"); RunTimers()
pruefe(gedruckt("geladen. /gerp öffnet die Werkstatt."), "Versionsmeldung kommt immer")
local vorher = #printed
local ah = CreateFrame("Frame", "AuctionHouseFrame"); AuctionHouseFrame = ah
Fire("AUCTION_HOUSE_SHOW"); for i = 1, 20 do RunTimers() end
pruefe(anfragen == 0, "keine AH-Suche im Standard (Anfragen: " .. anfragen .. ")")
pruefe(not (GuildERPPreise and GuildERPPreise.shown), "kein Preisfenster am Auktionshaus")
Fire("AUCTION_HOUSE_CLOSED"); RunTimers()
pruefe(#printed == vorher, "keine Chat-Meldungen danach (neu: " .. (#printed - vorher) .. ")")

-- Haendler mit einer Zutat: Meldung nur, wenn "Meldungen im Chat" an ist
MERCHANT = { { 2770, 10 } }
ITEMS = ITEMS or {}; ITEMS[2770] = "Kupfererz"
vorher = #printed
Fire("MERCHANT_SHOW"); for i = 1, 10 do RunTimers() end
pruefe(#printed == vorher, "Haendler gelesen, aber keine Chat-Meldung im Standard")
pruefe(GuildERPData.vendors and GuildERPData.vendors[2770] ~= nil, "Haendler-Zutat trotzdem gemerkt")
GuildERPData.settings.optionen = { chat = true }
GuildERPData.vendors = {}
Fire("MERCHANT_SHOW"); for i = 1, 10 do RunTimers() end
pruefe(gedruckt("zum Kaufen gemerkt."), "mit eingeschalteter Option kommt die Meldung")

realPrint("Fehler: " .. fehler)
if fehler > 0 then os.exit(1) end
