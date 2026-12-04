-- Free LFG - "Channels" tab (1.1): the group searches posted in chat channels ("LFM DM need heal", "LF2M SFK"),
-- in a table: when, channel, who, which dungeon (from your synonyms), roles asked, the message. Msg / Custom reply
-- as in the Browse tab (names with a space work). You choose the channels listened to, the words that make a
-- post a group search, and the synonyms of each dungeon. Kept 15 minutes by default, one line per author.

local ADDON, ns = ...

ns.POST_DEFAULTS = {
    postChannels = "",   -- empty = every public channel; else names separated by commas (part of the name is enough)
    postKeywords = "lfm, lfg, lf1m, lf2m, lf3m, lf4m, lf tank, lf heal, lf healer, lf dps, need tank, need heal, need healer, need dps, need more",
    postSynonyms = "Ragefire Chasm = rfc, ragefire; Wailing Caverns = wc, wailing; The Deadmines = dm, vc, deadmines; "
        .. "Shadowfang Keep = sfk, shadowfang; Blackfathom Deeps = bfd, blackfathom; The Stockade = stocks, stockade; "
        .. "Gnomeregan = gnomer, gnomeregan; Razorfen Kraul = rfk, kraul; Scarlet Monastery = sm, scarlet, cath, armory, lib, gy; "
        .. "Razorfen Downs = rfd, downs; Uldaman = ulda, uldaman; Zul'Farrak = zf, zul; Maraudon = mara, maraudon; "
        .. "Sunken Temple = st, sunken, atal; Blackrock Depths = brd; Lower Blackrock Spire = lbrs; Upper Blackrock Spire = ubrs; "
        .. "Dire Maul = dme, dmw, dmn, diremaul; Scholomance = scholo, scholomance; Stratholme = strat, stratholme",
    postOnlyKnown = false,  -- show only the posts naming a dungeon of the synonyms
    postKeep = 15,          -- minutes
}

local function Trim(s) return (tostring(s or ""):match("^%s*(.-)%s*$")) end
local function Split(s, sep)
    local out = {}
    for part in (tostring(s or "") .. sep):gmatch("(.-)" .. sep:gsub("%p", "%%%0")) do
        local piece = Trim(part)
        if piece ~= "" then out[#out + 1] = piece end
    end
    return out
end
local function Clean(text) return " " .. tostring(text or ""):lower():gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("[%p]", " ") .. " " end
local function Has(t, word)
    word = Clean(word):match("^%s*(.-)%s*$")
    if word == "" then return false end
    return t:find("%f[%w]" .. word:gsub("%s+", "%%s+") .. "%f[%W]") ~= nil
end

-- "Name = a, b; Other = c" -> { { name, words } } (pure)
function ns.ParseSynonyms(text)
    local out = {}
    for _, entry in ipairs(Split(text, ";")) do
        local name, list = entry:match("^(.-)=(.*)$")
        if name and Trim(name) ~= "" then
            local words = Split(list, ",")
            words[#words + 1] = Trim(name)
            out[#out + 1] = { name = Trim(name), words = words }
        end
    end
    return out
end

-- is a channel listened to? (pure) channel = the game's channel name ("Trade - City"), list = "trade, cain"
function ns.ChannelListened(channel, list)
    local names = Split(list, ",")
    if #names == 0 then return true end
    local c = tostring(channel or ""):lower()
    for _, n in ipairs(names) do if c:find(n:lower(), 1, true) then return true end end
    return false
end

-- is this a group search? returns nil, or { dungeon, tank, heal, dps, lfm } (pure)
function ns.ParsePost(text, keywords, synonyms)
    if type(text) ~= "string" then return nil end
    local t = Clean(text)
    local hit = false
    for _, k in ipairs(Split(keywords, ",")) do if Has(t, k) then hit = true; break end end
    if not hit then return nil end
    local r = { lfm = not Has(t, "lfg") or Has(t, "lfm") }
    for _, s in ipairs(synonyms or {}) do
        for _, w in ipairs(s.words) do if Has(t, w) then r.dungeon = s.name; break end end
        if r.dungeon then break end
    end
    r.tank = Has(t, "tank")
    r.heal = Has(t, "heal") or Has(t, "healer") or Has(t, "heals")
    r.dps = Has(t, "dps") or Has(t, "dd")
    return r
end

-- store: one line per author, newest first
ns.posts = {}
function ns.AddPost(p, now)
    for i = #ns.posts, 1, -1 do if ns.posts[i].author == p.author then table.remove(ns.posts, i) end end
    p.time = now
    table.insert(ns.posts, 1, p)
    while #ns.posts > 100 do table.remove(ns.posts) end
end
function ns.PurgePosts(now, minutes)
    local keep = (tonumber(minutes) or 15) * 60
    for i = #ns.posts, 1, -1 do if now - (ns.posts[i].time or 0) > keep then table.remove(ns.posts, i) end end
end

local synCache, synText
local function Synonyms(p)
    local text = p.postSynonyms
    if text == nil then text = ns.POST_DEFAULTS.postSynonyms end
    if synText ~= text then synText = text; synCache = ns.ParseSynonyms(text) end
    return synCache
end

local function Get(p, k)
    local v = p[k]
    if v == nil then v = ns.POST_DEFAULTS[k] end
    return v
end
ns.PostSetting = function(k) return Get(ns.P(), k) end

local function Secret(v) return issecretvalue and issecretvalue(v) end

function ns.OnChannelMessage(text, author, channel, baseName)
    if Secret(text) or Secret(author) or Secret(channel) then return end
    if type(text) ~= "string" or type(author) ~= "string" or author == "" then return end
    local p = ns.P()
    local chName = (type(baseName) == "string" and baseName ~= "" and baseName) or tostring(channel or ""):gsub("^%d+%.%s*", "")
    if not ns.ChannelListened(chName, Get(p, "postChannels")) then return end
    local r = ns.ParsePost(text, Get(p, "postKeywords"), Synonyms(p))
    if not r then return end
    if Get(p, "postOnlyKnown") and not r.dungeon then return end
    r.author, r.text, r.channel = author, text, chName
    local now = GetTime and GetTime() or 0
    ns.AddPost(r, now)
    ns.PurgePosts(now, Get(p, "postKeep"))
    if ns.OnPostsChanged then ns.OnPostsChanged() end
end

local ev = CreateFrame("Frame")
pcall(ev.RegisterEvent, ev, "CHAT_MSG_CHANNEL")
ev:SetScript("OnEvent", function(_, _, text, author, _, channel, _, _, _, _, baseName)
    if ns.Safe then ns.Safe("channel post", ns.OnChannelMessage, text, author, channel, baseName)
    else pcall(ns.OnChannelMessage, text, author, channel, baseName) end
end)

-- a post as a Browse row, for Msg / Custom (their templates use {dungeon} and {leader})
function ns.PostRow(post)
    local short = post.author:gsub("%-.*$", "")
    return { leaderFull = post.author, leader = short, dungeon = post.dungeon or "your group", dungeonShort = post.dungeon or "your group" }
end
