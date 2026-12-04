-- Free LFG - "Create" tab (1.1): list your own group in the group finder: tick the activities, write a comment,
-- "List my group" (a click: the game asks for one). "Remove listing" takes it down. The exact shape of the game's
-- listing functions on Forever is not documented: several known shapes are tried, the first the game accepts wins,
-- and "/flfg api" prints the group finder functions this client has (to adjust if none fits).

local ADDON, ns = ...

ns.createSel = {}     -- [activityID] = true, ticked in the Create tab (this session)
ns.createComment = ""

local function L() return C_LFGList end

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

local function SetComment(text)
    local lfg = L()
    for _, f in ipairs({ "SetEntryComment", "SetComment", "SetLFGComment", "SetEntryTitle" }) do
        if type(lfg[f]) == "function" and pcall(lfg[f], text) then return true end
    end
    return false
end

function ns.ListMyGroup(ids, comment)
    local lfg = L()
    if not (lfg and lfg.CreateListing) then return false, "Listing a group is not available on this client." end
    if #ids == 0 then return false, "Tick at least one activity (for a custom group: choose the Custom category and tick its activity)." end
    if IsInGroup and IsInGroup() and UnitIsGroupLeader and not UnitIsGroupLeader("player") then return false, "Only the group leader can list the group." end
    comment = tostring(comment or "")
    local edit = ns.ActiveListing() and lfg.UpdateListing or lfg.CreateListing
    local attempts = {
        function() return pcall(edit, ids) end,                                                  -- Classic style: list of activities
        function() return pcall(edit, { activityIDs = ids, comment = comment }) end,             -- newer: one table
        function() return pcall(edit, ids[1], 0, 0, false, false) end,                           -- older: one activity
    }
    SetComment(comment)
    for _, try in ipairs(attempts) do
        local ok, res = try()
        if ok and res ~= false then return true end
    end
    return false, "The game did not accept the listing. Type /flfg api and send the result to the author."
end

function ns.RemoveMyListing()
    local lfg = L()
    if not (lfg and lfg.RemoveListing) then return false, "Not available on this client." end
    local ok = pcall(lfg.RemoveListing)
    return ok, ok and nil or "The game refused."
end

function ns.PrintLFGApi()
    local lfg = L()
    if not lfg then ns.Print("C_LFGList is not available.") return end
    local names = {}
    for k, v in pairs(lfg) do if type(v) == "function" then names[#names + 1] = k end end
    table.sort(names)
    ns.Print(#names .. " functions: " .. table.concat(names, ", "))
end

function ns.BuildCreatePage(kit, p, C)
    local PAD = kit.PAD
    local status = kit:Text(p, 12, C.dim); status:SetPoint("TOPLEFT", PAD + 2, -12); status:SetPoint("TOPRIGHT", -PAD, -12); status:SetJustifyH("LEFT")
    -- 1.1.0: category (Dungeons, Quests & Zones, Custom…) and "at my level / all" as in the Browse tab
    local function CatItems()
        local out = {}
        for _, c in ipairs(ns.Categories()) do out[#out + 1] = { key = c.id, label = c.name } end
        if #out == 0 then out[1] = { key = 0, label = "No category" } end
        return out
    end
    local function Cat() if not ns.createCat then ns.createCat = ns.CurrentCategory and ns.CurrentCategory() end return ns.createCat end
    local catDD = kit:Dropdown(p, nil, PAD, -36, 190, CatItems, function() return Cat() or 0 end,
        function(v) if v ~= ns.createCat then ns.createCat = v; ns.createSel = {} end; kit:Refresh() end, 0)
    catDD:ClearAllPoints(); catDD:SetPoint("TOPLEFT", PAD, -36); if kit.flow then kit.flow[#kit.flow] = nil end
    local modeDD = kit:Dropdown(p, nil, PAD + 200, -36, 210,
        { { key = "level", label = "Activities at my level" }, { key = "all", label = "All activities" } },
        function() return ns.createAll and "all" or "level" end,
        function(v) ns.createAll = (v == "all"); kit:Refresh() end, 0)
    modeDD:ClearAllPoints(); modeDD:SetPoint("TOPLEFT", PAD + 200, -36); if kit.flow then kit.flow[#kit.flow] = nil end
    local function Visible() return ns.Activities(Cat(), not ns.createAll) end
    local allB = kit:Button(p, "Tick all", 80, false, function() for _, a in ipairs(Visible()) do ns.createSel[a.id] = true end; kit:Refresh() end)
    allB:SetHeight(24); allB:SetPoint("TOPLEFT", PAD + 420, -37)
    local noneB = kit:Button(p, "Clear", 70, false, function() ns.createSel = {}; kit:Refresh() end)
    noneB:SetHeight(24); noneB:SetPoint("LEFT", allB, "RIGHT", 6, 0)
    local picked = kit:Text(p, 12, C.dim); picked:SetPoint("LEFT", noneB, "RIGHT", 12, 0)
    local rows = {}
    local cbox = kit:InputBox(p, 420); cbox:SetMaxLetters(127)
    local ctip = kit:Text(p, 11, C.muted); ctip:SetText("Comment shown to the players who search")
    cbox:SetScript("OnTextChanged", function(s, user) if user then ns.createComment = s:GetText() or "" end end)
    local msg = kit:Text(p, 12, C.text)
    local list = kit:Button(p, "List my group", 150, true, function()
        local ok, why = ns.ListMyGroup(ns.SelectedIDs(ns.createSel), ns.createComment)
        msg:SetText(ok and "|cff73d980Sent to the group finder.|r" or ("|cffff6b61" .. tostring(why) .. "|r"))
        C_Timer.After(1, function() kit:Refresh() end)
    end)
    local remove = kit:Button(p, "Remove listing", 130, false, function()
        local ok, why = ns.RemoveMyListing()
        msg:SetText(ok and "Listing removed." or ("|cffff6b61" .. tostring(why) .. "|r"))
        C_Timer.After(1, function() kit:Refresh() end)
    end)
    local function Row(i)
        local r = rows[i]
        if r then return r end
        r = CreateFrame("Button", nil, p); r:SetSize(310, 20)
        r.hl = r:CreateTexture(nil, "HIGHLIGHT"); r.hl:SetAllPoints(); r.hl:SetColorTexture(1, 1, 1, 0.06)
        r.box = kit:Fill(r, C.control); r.box:SetSize(14, 14); r.box:SetPoint("LEFT", 2, 0)
        r.tick = kit:Fill(r, C.accent); r.tick:SetSize(8, 8); r.tick:SetPoint("CENTER", r.box, "CENTER")
        r.t = kit:Text(r, 12, C.text); r.t:SetPoint("LEFT", r.box, "RIGHT", 8, 0); r.t:SetWidth(270); r.t:SetJustifyH("LEFT"); r.t:SetWordWrap(false)
        r:SetScript("OnClick", function(s) if s.id then ns.createSel[s.id] = (not ns.createSel[s.id]) or nil; kit:Refresh() end end)
        rows[i] = r
        return r
    end
    local function Draw()
        local act = ns.ActiveListing()
        status:SetText(act and "|cff73d980Your group is listed.|r Change the activities or the comment and press List my group to update it."
            or "Your group is not listed. Tick the activities, write a comment, then List my group.")
        local acts = Visible()
        for _, r in ipairs(rows) do r:Hide() end
        picked:SetText(#ns.SelectedIDs(ns.createSel) .. " ticked")
        local cols = math.max(1, math.floor(((p:GetWidth() or 960) - 2 * PAD) / 320))
        local per = math.max(8, math.ceil(math.min(#acts, cols * 16) / cols))
        for i = 1, math.min(#acts, cols * per) do
            local a, r = acts[i], Row(i)
            r.id = a.id
            r.t:SetText(a.name .. (a.range and a.range ~= "" and ("  |cff808590" .. a.range .. "|r") or ""))
            r.tick:SetShown(ns.createSel[a.id] and true or false)
            local col, row = math.floor((i - 1) / per), (i - 1) % per
            r:ClearAllPoints(); r:SetPoint("TOPLEFT", p, "TOPLEFT", PAD + col * 320, -74 - row * 22); r:Show()
        end
        local y = -74 - math.min(math.max(#acts, 1), per) * 22 - 16
        if not cbox:HasFocus() then cbox:SetText(ns.createComment or "") end
        cbox:ClearAllPoints(); cbox:SetPoint("TOPLEFT", p, "TOPLEFT", PAD, y)
        ctip:ClearAllPoints(); ctip:SetPoint("TOPLEFT", cbox, "BOTTOMLEFT", 2, -3)
        list:ClearAllPoints(); list:SetPoint("TOPLEFT", p, "TOPLEFT", PAD, y - 50)
        remove:ClearAllPoints(); remove:SetPoint("LEFT", list, "RIGHT", 8, 0); remove:SetShown(act and true or false)
        msg:ClearAllPoints(); msg:SetPoint("TOPLEFT", list, "BOTTOMLEFT", 2, -10)
    end
    kit:OnRefresh(function() if p:IsVisible() then pcall(Draw) end end)
    p:HookScript("OnShow", function() pcall(Draw) end)
end
