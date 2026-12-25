-- Free LFG - "Create" tab (1.1): list your own group in the group finder: tick the activities, choose the play style,
-- write a comment, "List my group" (a click: the game asks for one). "Remove listing" takes it down.
-- 1.4.0: same fields as the game's own window (Blizzard_LFGVanilla_Listing.lua): play style (the game requires one),
-- voice chat, new player friendly, roles. The comment is not a field: the game reads it from its own text box
-- (LFGListingComment), which refuses any text set by an addon. That box is shown in this tab while it is open.

local ADDON, ns = ...

ns.createSel = {}     -- [activityID] = true, ticked in the Create tab (this session)
ns.createOpt = {}     -- style, voice, newbie, roles = { tank, healer, dps } (this session)

local function L() return C_LFGList end
local function Secret(v) return issecretvalue and issecretvalue(v) or false end

function ns.ActiveListing()
    local lfg = L()
    if not lfg then return nil end
    if lfg.HasActiveEntryInfo then
        local ok, has = pcall(lfg.HasActiveEntryInfo)
        if ok and not has then return nil end
    end
    if lfg.GetActiveEntryInfo then
        local ok, info = pcall(lfg.GetActiveEntryInfo)
        if ok and info then return info end
    end
    return nil
end

-- the selected activity ids, sorted (pure)
function ns.SelectedIDs(sel)
    local ids = {}
    for id, v in pairs(sel or {}) do if v then ids[#ids + 1] = id end end
    table.sort(ids)
    return ids
end

-- ------------------------------------------------------------ choices of the game's window
function ns.StyleItems()
    local e = Enum and Enum.LFGEntryGeneralPlaystyle or {}
    return { { key = e.Learning or 1, label = GROUP_FINDER_GENERAL_PLAYSTYLE1 or "Learning" },
             { key = e.FunRelaxed or 2, label = GROUP_FINDER_GENERAL_PLAYSTYLE2 or "Relaxed" },
             { key = e.FunSerious or 3, label = GROUP_FINDER_GENERAL_PLAYSTYLE3 or "Competitive" },
             { key = e.Expert or 4, label = GROUP_FINDER_GENERAL_PLAYSTYLE4 or "Carry Offered" } }
end
function ns.VoiceItems()
    local e = Enum and Enum.LFGEntryVoiceMode or {}
    local out = { { key = e.None or 0, label = VOICE_CHAT_MODE_NONE or "None" } }
    -- like the game: Discord only where its voice is enabled
    local ok, on = pcall(function() return C_Discord.IsVoiceEnabled() end)
    if ok and on then out[#out + 1] = { key = e.Discord or 2, label = VOICE_CHAT_MODE_DISCORD or "Discord" } end
    out[#out + 1] = { key = e.Legacy or 1, label = VOICE_CHAT_MODE_LEGACY or "In-game voice" }
    out[#out + 1] = { key = e.Custom or 3, label = VOICE_CHAT_MODE_CUSTOM or "Other" }
    return out
end

-- what the player has not chosen yet comes from the active listing, else from the game's own settings
function ns.FillOptions(act)
    local o = ns.createOpt
    if act then
        local s, v, n = act.generalPlaystyle, act.voiceMode, act.newPlayerFriendly
        if o.style == nil and not Secret(s) and s and s ~= 0 then o.style = s end
        if o.voice == nil and not Secret(v) then o.voice = v end
        if o.newbie == nil and not Secret(n) then o.newbie = n end
    end
    if o.newbie == nil and GetCVarBool then
        local ok, v = pcall(GetCVarBool, "lfgNewPlayerFriendly")
        if ok then o.newbie = v and true or false end
    end
    if not o.roles then
        local ok, r = pcall(function() return C_LFGListRoles.GetRoles() end)
        if ok and type(r) == "table" and not Secret(r.tank) then
            o.roles = { tank = r.tank and true or false, healer = r.healer and true or false, dps = r.dps and true or false }
        end
    end
    return o
end

-- ------------------------------------------------------------ checks (the ones of the game's List button)
local function CategoryNeedsComment(cat)
    local ok, info = pcall(function() return C_LFGList.GetLfgCategoryInfo(cat) end)
    return ok and type(info) == "table" and info.autoChooseActivity and true or false
end
local function CommentIsEmpty()
    local box = _G.LFGListingComment and _G.LFGListingComment.EditBox
    if not box then return true end
    local ok, t = pcall(box.GetText, box)
    if not ok or Secret(t) then return false end
    return t == nil or t == ""
end
-- nil = the listing can be sent, else the reason
function ns.ListingProblem(ids, opt, cat)
    if #ids == 0 then return "Tick at least one activity (for a custom group: choose the Custom category and tick its activity)." end
    local max = Constants and Constants.LFGConstsExposed and Constants.LFGConstsExposed.GROUP_FINDER_MAX_ACTIVITY_CAPACITY or 16
    if #ids > max then return "The game takes " .. max .. " activities at most (" .. #ids .. " ticked)." end
    if not opt.style then return "Choose a play style: the game requires one." end
    if IsInGroup and IsInGroup() then
        if UnitIsGroupLeader and not UnitIsGroupLeader("player") then return "Only the group leader can list the group." end
        local n = GetNumGroupMembers and GetNumGroupMembers() or 0
        for _, id in ipairs(ids) do
            local ok, a = pcall(function() return C_LFGList.GetActivityInfoTable(id) end)
            local m = ok and type(a) == "table" and a.maxNumPlayers
            if m and m ~= 0 and m <= n then return "Your group is already full for one of the ticked activities (" .. m .. " players)." end
        end
    end
    if cat and CategoryNeedsComment(cat) and CommentIsEmpty() then return "This category needs a comment." end
    return nil
end

-- ------------------------------------------------------------ list, update, remove
function ns.ListMyGroup(ids, opt, cat)
    local lfg = L()
    if not (lfg and lfg.CreateListing) then return false, "Listing a group is not available on this client." end
    opt = opt or {}
    local why = ns.ListingProblem(ids, opt, cat)
    if why then return false, why end
    local createData = { activityIDs = ids, newPlayerFriendly = opt.newbie and true or false,
                         generalPlaystyle = opt.style, voiceMode = opt.voice or 0 }
    -- 1.2.1: a protected call: made straight from the click, without pcall, wrapper or deferred call in between.
    -- One protected call per click, and nothing for the comment (1.4.0): the old attempt to send it called
    -- C_LFGList.SetEntryTitle, protected too and not made for that: that call was the one the game blocked.
    local blocked, ok = ns.blockedCount or 0, nil
    ns.listPending = true
    if ns.ActiveListing() then
        ok = lfg.UpdateListing(createData)
    else
        ok = lfg.CreateListing(createData)
    end
    if (ns.blockedCount or 0) > blocked then ns.listPending = nil; return false, "The game blocked the listing." end
    if ok == false then ns.listPending = nil; return false, "The game did not accept this listing." end
    -- solo: the roles go after the listing, as the game's window does (not a protected call)
    if opt.roles and not (IsInGroup and IsInGroup()) and C_LFGListRoles and C_LFGListRoles.SetRoles then
        pcall(C_LFGListRoles.SetRoles, { tank = opt.roles.tank and true or false, healer = opt.roles.healer and true or false, dps = opt.roles.dps and true or false })
    end
    return true
end

function ns.RemoveMyListing()
    local lfg = L()
    if not (lfg and lfg.RemoveListing) then return false, "Not available on this client." end
    lfg.RemoveListing()
    return true
end

function ns.PrintLFGApi()
    local lfg = L()
    if not lfg then ns.Print("C_LFGList is not available.") return end
    local names = {}
    for k, v in pairs(lfg) do if type(v) == "function" then names[#names + 1] = k end end
    table.sort(names)
    ns.Print(#names .. " functions: " .. table.concat(names, ", "))
end

-- ------------------------------------------------------------ the game's comment box, lent to this tab
-- Moved, never written to: the player types in it, and the game reads it when the listing is sent. It goes back
-- as soon as this tab closes or the game's own window needs it.
local home, holder
function ns.ReturnComment(byGame)
    local c = _G.LFGListingComment
    if not (home and home.out and c) then return end
    home.out = false
    c:SetParent(home.view)
    c:SetFrameLevel(home.level)
    c:ClearAllPoints()
    for _, p in ipairs(home.points) do c:SetPoint(p[1], p[2], p[3], p[4], p[5]) end
    if not byGame then c:SetHeight(home.h) end      -- the game has just set the height it wants
    if c.EditBox then c.EditBox:ClearFocus() end
end
-- true, or false and why ("none": the game's window is not loaded, "game": the game is showing it)
function ns.BorrowComment(to)
    local c = _G.LFGListingComment
    if not (c and c.GetParent and c.EditBox) then return false, "none" end
    if home and home.out then return true end
    local view = home and home.view or c:GetParent()
    if view:IsVisible() then return false, "game" end
    if not home then
        home = { view = view }
        view:HookScript("OnShow", function()
            if not home.out then return end
            -- the game has just placed the box in its window, counting from the parent it had: keep its numbers
            local p, _, rp, x, y = c:GetPoint(1)
            if p then home.points = { { p, view, rp, x, y } } end
            ns.ReturnComment(true)
            if ns.kit then ns.kit:Refresh() end
        end)
        view:HookScript("OnHide", function() C_Timer.After(0, function() if holder and holder:IsVisible() and ns.kit then ns.kit:Refresh() end end) end)
    end
    home.level, home.h, home.points = c:GetFrameLevel(), c:GetHeight(), {}
    for i = 1, c:GetNumPoints() do local p, rel, rp, x, y = c:GetPoint(i); home.points[i] = { p, rel or view, rp, x, y } end
    home.out = true
    c:SetParent(to)
    c:SetFrameLevel(to:GetFrameLevel() + 2)
    c:ClearAllPoints()
    c:SetPoint("TOPLEFT", to, "TOPLEFT", 0, 0)
    c:SetHeight(47)
    c:Show()
    return true
end

-- ------------------------------------------------------------ the tab
function ns.BuildCreatePage(kit, p, C)
    local PAD = kit.PAD
    local opt = ns.createOpt
    local status = kit:Text(p, 12, C.dim); status:SetPoint("TOPLEFT", PAD + 2, -12); status:SetPoint("TOPRIGHT", -PAD, -12); status:SetJustifyH("LEFT")
    -- 1.1.0: category (Dungeons, Quests & Zones, Custom…) and "at my level / all" as in the Browse tab
    local colOff = 0
    local function CatItems()
        local out = {}
        for _, c in ipairs(ns.Categories()) do out[#out + 1] = { key = c.id, label = c.name } end
        if #out == 0 then out[1] = { key = 0, label = "No category" } end
        return out
    end
    local function Cat() if not ns.createCat then ns.createCat = ns.CurrentCategory and ns.CurrentCategory() end return ns.createCat end
    -- a dropdown this page places itself
    local function Drop(w, items, get, set)
        local d = kit:Dropdown(p, nil, PAD, -36, w, items, get, set, 0)
        if kit.flow then kit.flow[#kit.flow] = nil end
        d:ClearAllPoints()
        return d
    end
    local catDD = Drop(190, CatItems, function() return Cat() or 0 end,
        function(v) if v ~= ns.createCat then ns.createCat = v; ns.createSel = {}; colOff = 0 end; kit:Refresh() end)
    catDD:SetPoint("TOPLEFT", PAD, -36)
    local modeDD = Drop(210, { { key = "level", label = "Activities at my level" }, { key = "all", label = "All activities" } },
        function() return ns.createAll and "all" or "level" end,
        function(v) ns.createAll = (v == "all"); colOff = 0; kit:Refresh() end)
    modeDD:SetPoint("TOPLEFT", PAD + 200, -36)
    local function Visible() return ns.Activities(Cat(), not ns.createAll) end
    local allB = kit:Button(p, "Tick all", 80, false, function() for _, a in ipairs(Visible()) do ns.createSel[a.id] = true end; kit:Refresh() end)
    allB:SetHeight(24); allB:SetPoint("TOPLEFT", PAD + 420, -37)
    local noneB = kit:Button(p, "Clear", 70, false, function() ns.createSel = {}; kit:Refresh() end)
    noneB:SetHeight(24); noneB:SetPoint("LEFT", allB, "RIGHT", 6, 0)
    local picked = kit:Text(p, 12, C.dim); picked:SetPoint("LEFT", noneB, "RIGHT", 12, 0)

    -- a check box with its text
    local function Tick(w, onClick)
        local r = CreateFrame("Button", nil, p); r:SetSize(w, 20)
        r.hl = r:CreateTexture(nil, "HIGHLIGHT"); r.hl:SetAllPoints(); r.hl:SetColorTexture(1, 1, 1, 0.06)
        r.box = kit:Fill(r, C.control); r.box:SetSize(14, 14); r.box:SetPoint("LEFT", 2, 0)
        r.tick = kit:Fill(r, C.accent, "ARTWORK"); r.tick:SetSize(8, 8); r.tick:SetPoint("CENTER", r.box, "CENTER")
        r.t = kit:Text(r, 12, C.text); r.t:SetPoint("LEFT", r.box, "RIGHT", 8, 0); r.t:SetWidth(w - 40); r.t:SetJustifyH("LEFT"); r.t:SetWordWrap(false)
        r:SetScript("OnClick", onClick)
        return r
    end
    local rows = {}
    local function Row(i)
        if not rows[i] then
            rows[i] = Tick(310, function(s) if s.id then ns.createSel[s.id] = (not ns.createSel[s.id]) or nil; kit:Refresh() end end)
        end
        return rows[i]
    end

    -- the choices of the game's window
    local styleL = kit:Text(p, 12, C.dim); styleL:SetText("Play style")
    local styleDD = Drop(170, ns.StyleItems, function() return opt.style end, function(v) opt.style = v; kit:Refresh() end)
    styleDD.placeholder = "|cffff9a5cChoose one|r"
    local voiceL = kit:Text(p, 12, C.dim); voiceL:SetText("Voice chat")
    local voiceDD = Drop(150, ns.VoiceItems, function() return opt.voice or 0 end, function(v) opt.voice = v; kit:Refresh() end)
    local newbie = Tick(170, function() opt.newbie = not opt.newbie; kit:Refresh() end); newbie.t:SetText("New player friendly")
    local rolesL = kit:Text(p, 12, C.dim); rolesL:SetText("My roles")
    local roleT = {}
    for i, d in ipairs({ { "tank", "Tank" }, { "healer", "Healer" }, { "dps", "DPS" } }) do
        roleT[i] = Tick(80, function(s)
            if s.off then return end
            opt.roles = opt.roles or {}; opt.roles[s.role] = not opt.roles[s.role]; kit:Refresh()
        end)
        roleT[i].role = d[1]; roleT[i].t:SetText(d[2])
    end

    holder = CreateFrame("Frame", nil, p); holder:SetSize(394, 47)
    local hbg = kit:Fill(holder, C.control); hbg:SetAllPoints()
    local hint = kit:Text(holder, 12, C.muted); hint:SetPoint("LEFT", 10, 0); hint:SetWidth(374); hint:SetJustifyH("LEFT")
    local ctip = kit:Text(p, 11, C.muted); ctip:SetText("Comment shown to the players who search. The game wants it typed by hand: no paste.")

    local msg = kit:Text(p, 12, C.text)
    local problem            -- the reason shown under the button: goes away once it no longer holds
    local function Say(text, col) problem = nil; msg:SetText(text and ("|cff" .. (col or "ff6b61") .. text .. "|r") or "") end
    local list = kit:Button(p, "List my group", 150, true, function()
        local ok, why = ns.ListMyGroup(ns.SelectedIDs(ns.createSel), opt, Cat())
        if ok then
            if ns.listPending then Say("Sent to the group finder...", "b3b6bf") end
        else
            Say(tostring(why))
            if why == ns.ListingProblem(ns.SelectedIDs(ns.createSel), opt, Cat()) then problem = why end
        end
    end)
    local remove = kit:Button(p, "Remove listing", 130, false, function()
        local ok, why = ns.RemoveMyListing()
        if not ok then Say(tostring(why)) end
    end)

    local cols, total = 1, 1
    local function Draw()
        local act = ns.ActiveListing()
        ns.FillOptions(act)
        if problem and ns.ListingProblem(ns.SelectedIDs(ns.createSel), opt, Cat()) ~= problem then Say() end
        status:SetText(act and "|cff73d980Your group is listed.|r Change the activities, the choices or the comment and press Update listing."
            or "Your group is not listed. Tick the activities, choose a play style, write a comment, then List my group.")
        list.label:SetText(act and "Update listing" or "List my group")
        local acts = Visible()
        for _, r in ipairs(rows) do r:Hide() end
        cols = math.max(1, math.floor(((p:GetWidth() or 960) - 2 * PAD) / 320))
        -- as many lines as the window has room for above the choices; the mouse wheel shows the next columns
        local room = math.max(4, math.min(16, math.floor(((p:GetHeight() or 554) - 74 - 184) / 22)))
        local per = math.max(math.min(8, room), math.ceil(math.min(#acts, cols * room) / cols))
        total = math.max(1, math.ceil(#acts / per))
        colOff = math.max(0, math.min(colOff, total - cols))
        for i = 1, math.min(#acts - colOff * per, cols * per) do
            local a, r = acts[i + colOff * per], Row(i)
            r.id = a.id
            r.t:SetText(a.name .. (a.range and a.range ~= "" and ("  |cff808590" .. a.range .. "|r") or ""))
            r.tick:SetShown(ns.createSel[a.id] and true or false)
            local col, row = math.floor((i - 1) / per), (i - 1) % per
            r:ClearAllPoints(); r:SetPoint("TOPLEFT", p, "TOPLEFT", PAD + col * 320, -74 - row * 22); r:Show()
        end
        picked:SetText(#ns.SelectedIDs(ns.createSel) .. " ticked" .. (total > cols and "  ·  mouse wheel: more activities" or ""))

        local y = -74 - math.min(math.max(#acts, 1), per) * 22 - 14
        local function At(o, x, yy) o:ClearAllPoints(); o:SetPoint("TOPLEFT", p, "TOPLEFT", PAD + x, yy) end
        At(styleL, 2, y - 6); At(styleDD, 70, y); At(voiceL, 262, y - 6); At(voiceDD, 332, y); At(newbie, 500, y - 3)
        newbie.tick:SetShown(opt.newbie and true or false)
        At(holder, 6, y - 40); At(ctip, 2, y - 96)      -- the frame of the game's box goes 6 px past it
        -- roles: for a solo player; in a group the game uses the role of each member
        local solo = not (IsInGroup and IsInGroup())
        local can = {}
        if UnitGetAvailableRoles then can.tank, can.healer, can.dps = UnitGetAvailableRoles("player") else can.tank, can.healer, can.dps = true, true, true end
        rolesL:SetShown(solo); At(rolesL, 430, y - 57)
        for i, t in ipairs(roleT) do
            At(t, 490 + (i - 1) * 86, y - 54); t:SetShown(solo)
            t.off = not can[t.role]; t:SetAlpha(t.off and 0.35 or 1)
            t.tick:SetShown(opt.roles and opt.roles[t.role] and true or false)
        end
        At(list, 0, y - 118)
        remove:ClearAllPoints(); remove:SetPoint("LEFT", list, "RIGHT", 8, 0); remove:SetShown(act and true or false)
        msg:ClearAllPoints(); msg:SetPoint("LEFT", act and remove or list, "RIGHT", 14, 0)

        local ok, why = ns.BorrowComment(holder)
        hbg:SetShown(not ok); hint:SetShown(not ok)
        if ok then
            -- the game's own rule: no comment from an account without the authenticator it asks for
            local got, auth = pcall(function() return C_LFGList.IsPlayerAuthenticatedForLFG(Cat()) end)
            if got then _G.LFGListingComment.EditBox:SetEnabled(auth and true or false) end
        else
            hint:SetText(why == "game" and "The comment box is in the game's group finder window: write it there, or close that window."
                or "Open the game's group finder once to write a comment.")
        end
    end
    p:EnableMouseWheel(true)
    p:SetScript("OnMouseWheel", function(_, d)
        local n = math.max(0, math.min(colOff - d, total - cols))
        if n ~= colOff then colOff = n; kit:Refresh() end
    end)
    kit:OnRefresh(function() if p:IsVisible() then pcall(Draw) end end)
    kit.onResize[#kit.onResize + 1] = function() if p:IsVisible() then pcall(Draw) end end
    p:HookScript("OnShow", function() pcall(Draw) end)
    p:HookScript("OnHide", function() ns.ReturnComment() end)

    -- the game's answer
    local ev = CreateFrame("Frame")
    for _, e in ipairs({ "LFG_LIST_ACTIVE_ENTRY_UPDATE", "LFG_LIST_ENTRY_CREATION_FAILED", "GROUP_ROSTER_UPDATE" }) do pcall(ev.RegisterEvent, ev, e) end
    ev:SetScript("OnEvent", function(_, e)
        if e == "LFG_LIST_ENTRY_CREATION_FAILED" then
            ns.listPending = nil
            Say("The game's server refused the listing.")
        elseif e == "LFG_LIST_ACTIVE_ENTRY_UPDATE" then
            if ns.ActiveListing() then
                if ns.listPending then Say("Your group is listed.", "73d980") end
            else
                Say(ns.listPending and "The listing was not kept by the game." or "Listing removed.", ns.listPending and "ff6b61" or "b3b6bf")
            end
            ns.listPending = nil
        end
        if p:IsVisible() then kit:Refresh() end
    end)
end
