local addonName, addonTable = ...
VendorItemFilter = {}
VendorItemFilter.currentFilter = "ALL"
local L = addonTable.L

-- Small helper so new strings work even if you haven't added them to your
-- Locales file yet. Add real entries to L later and these will pick them up
-- automatically (L.Mounts, L.Pets, L.CosmeticSets, L.Tabards, L.Incarnations, L.Toys, L.Cosmetics).
local function TX(key, default)
    return (L and L[key]) or default
end

local function SaveFilter(filterKey)
    VendorItemFilterDB = VendorItemFilterDB or {}
    VendorItemFilterDB.lastFilter = filterKey
end

local function LoadFilter()
    VendorItemFilterDB = VendorItemFilterDB or {}
    return VendorItemFilterDB.lastFilter or "ALL"
end

-- The two checkboxes persist across vendors and sessions (unlike the
-- category filter/search, which intentionally always reset to All).
local function SaveCheckboxState(key, value)
    VendorItemFilterDB = VendorItemFilterDB or {}
    VendorItemFilterDB[key] = value
end

local function LoadCheckboxState(key)
    VendorItemFilterDB = VendorItemFilterDB or {}
    return VendorItemFilterDB[key] or false
end

-- CATEGORÍAS ARMADURA
VendorItemFilter.ArmorSlots = {
    Cloth   = { text=L.Cloth,   slots={"HEAD","SHOULDER","CHEST","WAIST","LEGS","FEET","WRIST","HANDS"} },
    Leather = { text=L.Leather, slots={"HEAD","SHOULDER","CHEST","WAIST","LEGS","FEET","WRIST","HANDS"} },
    Mail    = { text=L.Mail,    slots={"HEAD","SHOULDER","CHEST","WAIST","LEGS","FEET","WRIST","HANDS"} },
    Plate   = { text=L.Plate,   slots={"HEAD","SHOULDER","CHEST","WAIST","LEGS","FEET","WRIST","HANDS"} },
}

local ArmorSlotText = {
    HEAD=L.Head, SHOULDER=L.Shoulder, CHEST=L.Chest, WAIST=L.Waist,
    LEGS=L.Legs, FEET=L.Feet, WRIST=L.Wrist, HANDS=L.Hands,
}

VendorItemFilter.ArmorJewelry = {
    Amulet  = { text=L.Amulets,  equipLoc={"INVTYPE_NECK"} },
    Ring    = { text=L.Rings,    equipLoc={"INVTYPE_FINGER"} },
    Trinket = { text=L.Trinkets, equipLoc={"INVTYPE_TRINKET"} },
}

-- NOTE: Tabard used to live here. It's been moved into the new Cosmetics
-- menu below, since it's a vanity item rather than real armor.
-- Shield stays purely here (armor), not under Weapons. Off Hand here is the
-- broader "off-hand slot" view — holdables (tomes, orbs) plus shields,
-- since a shield does technically occupy the off-hand slot — while
-- weapon-type off-hands (staves, swords used off-hand) live only under
-- Weapons > One-Handed instead.
VendorItemFilter.ArmorOther = {
    Cloak   = { text=L.Cloaks,   equipLoc={"INVTYPE_CLOAK"} },
    Relic   = { text=L.Relic,    isHeirloom=true },
    Shield  = { text=L.Shield,   equipLoc={"INVTYPE_SHIELD"} },
    OffHand = { text=L.OffHand,  equipLoc={"INVTYPE_HOLDABLE","INVTYPE_SHIELD"} },
    Shirt   = { text=L.Shirt,    equipLoc={"INVTYPE_BODY"} },
}

-- CATEGORÍAS ARMAS
-- Ordered array (not a dict) so the Weapons menu always lists categories in
-- a deliberate, stable order — Other last, rather than whatever order
-- pairs() happens to iterate a plain table in.
VendorItemFilter.WeaponCategories = {
    { key="Ranged", text=L.Ranged, subs={
        { key="Bow",      text="Bows",      equipLoc={"INVTYPE_RANGED","INVTYPE_RANGEDRIGHT"}, itemSubType="Bows" },
        { key="Crossbow", text="Crossbows", equipLoc={"INVTYPE_RANGED","INVTYPE_RANGEDRIGHT"}, itemSubType="Crossbows" },
        { key="Gun",      text="Guns",      equipLoc={"INVTYPE_RANGED","INVTYPE_RANGEDRIGHT"}, itemSubType="Guns" },
        { key="Thrown",   text="Thrown",    equipLoc={"INVTYPE_THROWN"} },
    }},
    { key="OneHanded", text=L.OneHanded, subs={
        { key="Generic",  text=L.OneHanded,   equipLoc={"INVTYPE_WEAPON"} },
        -- A generic one-handed weapon (INVTYPE_WEAPON) is flexible and can
        -- go in either hand, so "Main Hand" / "Off Hand" mean "everything
        -- that could go there" — including the flexible ones — not just
        -- items strictly restricted to that one slot.
        { key="MainHand", text=L.MainHand,    equipLoc={"INVTYPE_WEAPONMAINHAND","INVTYPE_WEAPON"} },
        { key="OffHand",  text=L.OffHand,     equipLoc={"INVTYPE_WEAPONOFFHAND","INVTYPE_HOLDABLE","INVTYPE_WEAPON"} },
        { key="Fist",     text=L.FistWeapons, equipLoc={"INVTYPE_WEAPON"} },
    }},
    { key="TwoHanded", text=L.TwoHanded, subs={
        { key="Axe",     text="Axes",     equipLoc={"INVTYPE_2HWEAPON"}, itemSubType="Two-Handed Axes" },
        { key="Sword",   text="Swords",   equipLoc={"INVTYPE_2HWEAPON"}, itemSubType="Two-Handed Swords" },
        { key="Mace",    text="Maces",    equipLoc={"INVTYPE_2HWEAPON"}, itemSubType="Two-Handed Maces" },
        { key="Polearm", text="Polearms", equipLoc={"INVTYPE_2HWEAPON"}, itemSubType="Polearms" },
        { key="Staff",   text="Staves",   equipLoc={"INVTYPE_2HWEAPON"}, itemSubType="Staves" },
    }},
    { key="Other", text=L.OtherWeapons, subs={
        { key="Fishing", text=L.FishingPoles, equipLoc={"INVTYPE_FISHINGPOLE"} },
    }},
}

-- CATEGORÍAS COSMÉTICOS (Mounts, Pets, Cosmetic Sets, Tabards, Incarnations, Toys)
-- These are vanity items sold alongside real gear on Ascension vendors.
-- They frequently reuse the same generic icon per type, so they can't be told
-- apart by texture — detection below uses tooltip text / item name instead.
-- Kept as an ordered array (not a dict) so the dropdown order is stable.
VendorItemFilter.Cosmetics = {
    { key="Mount",       filterKey="COSMETIC_MOUNT",       text=TX("Mounts", "Mounts") },
    { key="Pet",         filterKey="COSMETIC_PET",         text=TX("Pets", "Pets") },
    { key="Set",         filterKey="COSMETIC_SET",         text=TX("CosmeticSets", "Cosmetic Sets") },
    { key="Tabard",      filterKey="COSMETIC_TABARD",      text=TX("Tabards", "Tabards") },
    { key="Incarnation", filterKey="COSMETIC_INCARNATION", text=TX("Incarnations", "Incarnations") },
    { key="Toy",         filterKey="COSMETIC_TOY",         text=TX("Toys", "Toys") },
}

-- Quick lookup: filterKey -> the classification GetCosmeticType() should return
local CosmeticFilterMap = {
    COSMETIC_MOUNT       = "MOUNT",
    COSMETIC_PET         = "PET",
    COSMETIC_SET         = "SET",
    COSMETIC_INCARNATION = "INCARNATION",
    COSMETIC_TOY         = "TOY",
}

-- Hidden scanning tooltip used to read the real merchant tooltip text for an
-- item (mirrors exactly what you see hovering it in the vendor window).
local scanTooltip = CreateFrame("GameTooltip", "VendorItemFilterScanTooltip", nil, "GameTooltipTemplate")
scanTooltip:SetOwner(WorldFrame, "ANCHOR_NONE")

local function GetItemIDFromLink(link)
    if not link then return nil end
    local id = link:match("item:(%d+)")
    return id and tonumber(id) or nil
end

-- Caches classification per itemID so we only ever scan a tooltip once per item.
VendorItemFilter.CosmeticCache = VendorItemFilter.CosmeticCache or {}

-- Returns "MOUNT" | "PET" | "SET" | "INCARNATION" | "TOY" | false
function VendorItemFilter:GetCosmeticType(index, link, itemName)
    local id = GetItemIDFromLink(link)
    if id and self.CosmeticCache[id] ~= nil then
        return self.CosmeticCache[id]
    end

    local result = false

    -- Name-based: every Druid form appearance on Ascension is named
    -- "Incarnation: <Form Name>" (e.g. "Incarnation: Plague Bear (Black)")
    if itemName and itemName:find("^Incarnation:") then
        result = "INCARNATION"
    end

    local scannedFully = true
    if not result and index then
        scanTooltip:ClearLines()
        scanTooltip:SetMerchantItem(index)

        local body = {}
        for i = 1, scanTooltip:NumLines() do
            local fs = _G["VendorItemFilterScanTooltipTextLeft"..i]
            local text = fs and fs:GetText()
            if text then body[#body+1] = text end
        end
        -- If we only got one line back, item data probably wasn't cached yet.
        -- Don't lock in a false negative — let it retry on the next pass.
        scannedFully = (#body > 1)
        local text = table.concat(body, "\n")

        if text:find("non%-combat companion") then
            result = "PET"
        elseif text:find("Teaches you how to summon this mount") then
            result = "MOUNT"
        elseif text:find("Transmogrification") and text:lower():find("set") then
            -- Catches every "set" wording variant Ascension uses — armor
            -- sets ("...for Transmogrification") and weapon sets
            -- ("...used with Transmogrification"), both of which mention
            -- "set" explicitly — while excluding single-piece transmog
            -- items that mention "Transmogrification" too but describe
            -- themselves as an "item," not a "set" (e.g. some off-hand
            -- pieces), which used to get incorrectly swept in here.
            result = "SET"
        elseif text:find("Use: Summon your") then
            result = "TOY"
        end
    end

    if id and (result ~= false or scannedFully) then
        self.CosmeticCache[id] = result
    end

    return result
end

-- FUNCIONES DE FILTRO
local function ShouldShowItem(link, index)
    if not link or VendorItemFilter.currentFilter=="ALL" then return true end
    local itemName, _, _, _, _, itemType, itemSubType, _, itemEquipLoc = GetItemInfo(link)
    local f = VendorItemFilter.currentFilter

    -- Data not cached yet. Filtering now scans the WHOLE vendor list (to
    -- build the merged custom-overlay view), not just one native page, so
    -- this fires far more often than a simple per-page filter would.
    -- Defaulting to "show" here let stale/blank ghost entries render before
    -- their data arrived. Hide instead; the debounced GET_ITEM_INFO_RECEIVED
    -- handler re-applies the filter once the real data streams in.
    if not itemType then return false end

    -- COSMETICS — checked first so the "_" splitting below never sees these keys.
    if f == "COSMETIC_TABARD" then
        return itemEquipLoc == "INVTYPE_TABARD"
    elseif CosmeticFilterMap[f] then
        local ctype = VendorItemFilter:GetCosmeticType(index, link, itemName)
        return ctype == CosmeticFilterMap[f]
    end

    if f:find("_") then
        local typ, slot = f:match("^(%a+)_(%a+)$")
        if typ and slot and VendorItemFilter.ArmorSlots[typ] then
            return itemSubType==VendorItemFilter.ArmorSlots[typ].text
                   and (itemEquipLoc:upper()=="INVTYPE_"..slot:upper())
        end
    end
    for typ,data in pairs(VendorItemFilter.ArmorSlots) do
        if f==typ then return itemSubType==data.text end
    end
    for cat,v in pairs(VendorItemFilter.ArmorJewelry) do
        if f==cat then return itemEquipLoc==v.equipLoc[1] end
    end
    for cat,v in pairs(VendorItemFilter.ArmorOther) do
        if f==cat then
            if v.isHeirloom then
                local _, _, quality = GetItemInfo(link)
                if not quality then return false end
                return quality == 7
            end
            if type(v.equipLoc)=="table" then
                return tContains(v.equipLoc,itemEquipLoc)
            else
                return itemEquipLoc==v.equipLoc
            end
        end
    end

    -- ARMAS
    for _, catData in ipairs(VendorItemFilter.WeaponCategories) do
        if f == catData.key then
            -- Whole category selected (e.g. "Ranged") — matches any sub
            -- within it.
            for _, sub in ipairs(catData.subs) do
                if tContains(sub.equipLoc, itemEquipLoc) and (not sub.itemSubType or sub.itemSubType == itemSubType) then
                    return true
                end
            end
            return false
        end
        for _, sub in ipairs(catData.subs) do
            if f == (catData.key.."_"..sub.key) then
                return tContains(sub.equipLoc, itemEquipLoc) and (not sub.itemSubType or sub.itemSubType == itemSubType)
            end
        end
    end
    return true
end

-- LAYOUT: capture each native slot's on-screen position AND size once per
-- vendor. These are reused as the exact placement for our own custom
-- overlay buttons below, so the custom view lines up with the game's own
-- grid rather than a hardcoded guess. Works under ElvUI too, since it
-- measures real layout. Re-captured per vendor (not just once per session)
-- since different vendors can have different layouts — e.g. a repair-
-- capable vendor has an extra native "Repair Items" panel that shifts
-- things, which a stale cache from an earlier, different vendor won't
-- account for.
VendorItemFilter.SlotOffsets = VendorItemFilter.SlotOffsets or {}
local slotOffsetsCaptured = false

local function ResetSlotOffsetsCache()
    slotOffsetsCaptured = false
    VendorItemFilter.SlotOffsets = {}
end

local function CaptureSlotOffsets()
    if slotOffsetsCaptured then return end
    if not (MerchantFrame and MerchantFrame:GetLeft()) then return end

    local allGood = true
    for i = 1, MERCHANT_ITEMS_PER_PAGE do
        local row = _G["MerchantItem"..i]
        local iconBtn = _G["MerchantItem"..i.."ItemButton"]
        if row and row:GetLeft() and row:GetTop() then
            local entry = {
                x = row:GetLeft() - MerchantFrame:GetLeft(),
                y = row:GetTop() - MerchantFrame:GetTop(),
                width = row:GetWidth(),
                height = row:GetHeight(),
            }
            -- The row (MerchantItemN) is the whole icon+name+price strip —
            -- wide and short. The actual square icon is its child button,
            -- MerchantItemNItemButton. We need ITS geometry (relative to the
            -- row) to size/place our own icon correctly instead of stretching
            -- it across the full row width.
            if iconBtn and iconBtn:GetLeft() and iconBtn:GetTop() then
                entry.iconOffsetX = iconBtn:GetLeft() - row:GetLeft()
                entry.iconOffsetY = iconBtn:GetTop() - row:GetTop()
                entry.iconWidth = iconBtn:GetWidth()
                entry.iconHeight = iconBtn:GetHeight()
            end
            VendorItemFilter.SlotOffsets[i] = entry
        else
            allGood = false
        end
    end
    slotOffsetsCaptured = allGood
end

-- CUSTOM OVERLAY: the native MerchantItemN buttons always resolve "which
-- item am I" from (real page + slot number) at click/hover time, no matter
-- what we display on them or set their ID to — confirmed by direct testing.
-- That means repositioning native buttons can only ever reorganize ONE real
-- page at a time; it can never show item #6 and item #47 side by side.
--
-- Our own buttons don't have that limitation: GetMerchantItemInfo(index),
-- GetMerchantItemLink(index), GameTooltip:SetMerchantItem(index), and
-- BuyMerchantItem(index) all work directly off a plain index regardless of
-- what page is "current" (also confirmed by direct testing). So for any
-- filter other than "All", we hide the native grid entirely and draw our
-- own — built from a single merged list spanning the WHOLE vendor — while
-- "All" is left 100% untouched and vanilla.
VendorItemFilter.virtualPage = VendorItemFilter.virtualPage or 1
VendorItemFilter.filteredIndices = VendorItemFilter.filteredIndices or {}
VendorItemFilter.affordableOnly = VendorItemFilter.affordableOnly or false
VendorItemFilter.usableOnly = VendorItemFilter.usableOnly or false

local overlayButtons = {}
local overlayLabel = nil
local overlayCurrencyLabel = nil
-- Tracks whether WE hid MerchantMoneyFrame (only true for alt-currency
-- vendors, via UpdateCurrencyDisplay below). Other code paths that want to
-- "restore" it should only actually touch it if this is true — calling
-- Show() on a native frame we never interfered with in the first place
-- risks stepping on native behavior we don't control (e.g. a temporary
-- "sold for X" animation that also wants to manage that same area).
local moneyFrameHiddenByUs = false
local nativePageText = nil
local pagingHooked = false

-- Finds the "Page X of Y" FontString by content rather than by a guessed
-- name, so it works without needing another round of frame-name diagnostics.
local function FindNativePageText()
    if nativePageText then return nativePageText end
    if not MerchantFrame then return nil end
    for _, region in ipairs({ MerchantFrame:GetRegions() }) do
        if region.GetObjectType and region:GetObjectType() == "FontString" then
            local text = region:GetText()
            if text and text:find("Page %d+ of %d+") then
                nativePageText = region
                return nativePageText
            end
        end
    end
    return nil
end

local function EnsureOverlayLabel()
    if overlayLabel then return end
    if not MerchantFrame then return end
    overlayLabel = MerchantFrame:CreateFontString("VendorItemFilterPageText", "OVERLAY", "GameFontNormal")
    local nativeText = FindNativePageText()
    if nativeText then
        overlayLabel:SetPoint("CENTER", nativeText, "CENTER", 0, 0)
    else
        overlayLabel:SetPoint("BOTTOM", MerchantFrame, "BOTTOM", 0, 90)
    end

    -- Currency holdings replace the native gold display (MerchantMoneyFrame
    -- — a name confirmed directly from this client earlier, not a guess)
    -- when the current page is priced in an alt-currency, since gold isn't
    -- relevant there. Falls back to the old position if that frame isn't
    -- found for some reason.
    overlayCurrencyLabel = MerchantFrame:CreateFontString("VendorItemFilterCurrencyText", "OVERLAY", "GameFontNormal")
    overlayCurrencyLabel:SetTextColor(1, 1, 1)
    if MerchantMoneyFrame then
        overlayCurrencyLabel:SetPoint("CENTER", MerchantMoneyFrame, "CENTER", 0, 0)
    else
        overlayCurrencyLabel:SetPoint("BOTTOM", overlayLabel, "TOP", 0, 4)
        overlayCurrencyLabel:SetWidth(math.max(200, MerchantFrame:GetWidth() - 60))
        overlayCurrencyLabel:SetJustifyH("CENTER")
    end
end

local function SetNativeItemButtonsShown(shown)
    for i = 1, MERCHANT_ITEMS_PER_PAGE do
        local btn = _G["MerchantItem"..i]
        if btn then
            if shown then btn:Show() else btn:Hide() end
        end
    end
end

-- Standard confirm/cancel popup, defined once at load time. The "are you
-- sure" step is purely a client-side courtesy Blizzard shows before
-- spending non-gold currency — not something the server requires — so we
-- can safely reproduce it ourselves rather than blocking the purchase.
StaticPopupDialogs["VENDORITEMFILTER_CONFIRM_PURCHASE"] = {
    text = "Buy %s using its listed currency?",
    button1 = "Buy",
    button2 = "Cancel",
    OnAccept = function(self, data)
        if data and data.idx then
            BuyMerchantItem(data.idx, 1)
        end
    end,
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
    preferredIndex = 3,
}

function VendorItemFilter:BuyOverlayItem(realIndex)
    local name, _, price, _, _, _, extendedCost = GetMerchantItemInfo(realIndex)
    -- extendedCost and a real gold price aren't mutually exclusive — some
    -- items charge gold AND extra currency, and some just carry a leftover
    -- extendedCost flag from whatever template they were built from without
    -- actually requiring anything beyond gold. A real price always wins;
    -- only treat it as an alt-currency purchase when there's truly no gold
    -- price to fall back on.
    local hasGoldPrice = price and price > 0
    if not hasGoldPrice and extendedCost and extendedCost ~= 0 then
        StaticPopup_Show("VENDORITEMFILTER_CONFIRM_PURCHASE", name or "This item", nil, { idx = realIndex })
        return
    end
    BuyMerchantItem(realIndex, 1)
end

local function EnsureOverlayButtons()
    if #overlayButtons > 0 then return end
    if not (MerchantFrame and VendorItemFilter.SlotOffsets[1]) then return end

    -- Copy the native item name's actual font object rather than guessing a
    -- font name — guarantees identical font, size, and line-wrapping
    -- behavior between the native "All" view and our filtered overlay,
    -- instead of two separate guesses that can drift apart visually.
    local nativeFont = _G["MerchantItem1Name"] and _G["MerchantItem1Name"]:GetFontObject()

    -- Same idea for the hover highlight: the native icon-sized button is
    -- MerchantItem1ItemButton (a child of the row, MerchantItem1) — copy
    -- ITS actual highlight texture/blend rather than guessing a path, so
    -- our glow matches exactly instead of being an approximation.
    local nativeIconButton = _G["MerchantItem1ItemButton"]
    local nativeHighlight = nativeIconButton and nativeIconButton:GetHighlightTexture()
    local nativeHighlightPath = nativeHighlight and nativeHighlight:GetTexture()
    local nativeHighlightBlend = nativeHighlight and nativeHighlight:GetBlendMode()

    -- Native renders each row as two distinct card pieces rather than one
    -- flat background: MerchantItem1SlotTexture (the icon's own bordered
    -- frame) and MerchantItem1NameFrame (the separate panel behind the
    -- name/price text). Copy both — real texture, blend mode, position,
    -- and size, measured directly off the row — instead of guessing at a
    -- single flat overlay color.
    local nativeRow = _G["MerchantItem1"]
    local function CaptureRowPiece(regionName)
        local region = _G[regionName]
        if not (region and nativeRow and region:GetLeft() and nativeRow:GetLeft()) then return nil end
        return {
            texturePath = region:GetTexture(),
            blend = region:GetBlendMode(),
            width = region:GetWidth(),
            height = region:GetHeight(),
            offsetX = region:GetLeft() - nativeRow:GetLeft(),
            offsetY = region:GetTop() - nativeRow:GetTop(),
        }
    end
    local slotPiece = CaptureRowPiece("MerchantItem1SlotTexture")
    local nameFramePiece = CaptureRowPiece("MerchantItem1NameFrame")

    local function CreateRowPieceTexture(btn, piece)
        if not piece or not piece.texturePath then return nil end
        local tex = btn:CreateTexture(nil, "BACKGROUND")
        tex:SetTexture(piece.texturePath)
        if piece.blend then tex:SetBlendMode(piece.blend) end
        tex:SetSize(piece.width, piece.height)
        tex:SetPoint("TOPLEFT", btn, "TOPLEFT", piece.offsetX, piece.offsetY)
        return tex
    end

    for i = 1, MERCHANT_ITEMS_PER_PAGE do
        local slot = VendorItemFilter.SlotOffsets[i]
        local btn = CreateFrame("Button", "VendorItemFilterItem"..i, MerchantFrame)
        btn:SetSize((slot and slot.width) or 200, (slot and slot.height) or 40)
        btn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
        btn:EnableMouse(true)

        -- Solid dark base spanning the whole row, underneath the copied
        -- native pieces above — in case those don't fully cover the card
        -- background on their own.
        local cardBg = btn:CreateTexture(nil, "BACKGROUND")
        cardBg:SetAllPoints(btn)
        cardBg:SetColorTexture(0.04, 0.04, 0.04, 1)
        btn.cardBg = cardBg

        btn.slotBg = CreateRowPieceTexture(btn, slotPiece)
        btn.nameBg = CreateRowPieceTexture(btn, nameFramePiece)

        local iconW = (slot and slot.iconWidth) or 37
        local iconH = (slot and slot.iconHeight) or 37
        local iconX = (slot and slot.iconOffsetX) or 0
        local iconY = (slot and slot.iconOffsetY) or 0

        local icon = btn:CreateTexture(nil, "ARTWORK")
        icon:SetSize(iconW, iconH)
        icon:SetPoint("TOPLEFT", btn, "TOPLEFT", iconX, iconY)
        btn.icon = icon

        -- Native only glows the icon square on mouseover, not the whole
        -- row — constrain the highlight to exactly the icon's bounds
        -- rather than the full button.
        if nativeHighlightPath then
            btn:SetHighlightTexture(nativeHighlightPath, nativeHighlightBlend or "ADD")
        else
            btn:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
        end
        local highlight = btn:GetHighlightTexture()
        if highlight then
            highlight:ClearAllPoints()
            highlight:SetAllPoints(icon)
        end

        local countText = btn:CreateFontString(nil, "OVERLAY", "NumberFontNormal")
        countText:SetPoint("BOTTOMRIGHT", icon, "BOTTOMRIGHT", -6, 2)
        countText:SetTextColor(1, 1, 1)
        btn.countText = countText

        -- Stock-count badge (top-left "(N)") is yellow/gold natively,
        -- unlike the stack-count badge above which is white — different
        -- badges, different colors.
        local availText = btn:CreateFontString(nil, "OVERLAY", "NumberFontNormal")
        availText:SetPoint("TOPLEFT", icon, "TOPLEFT", 2, -2)
        availText:SetTextColor(1, 0.82, 0)
        btn.availText = availText

        -- Bound text to THIS row's own real width so it can never bleed into
        -- the next column (unlike a fixed guessed width), and stack price
        -- directly under wherever the name actually ends (however many
        -- lines it wraps to) instead of a fixed offset guess.
        local textWidth = math.max(90, ((slot and slot.width) or 200) - iconX - iconW - 8)

        local nameText = btn:CreateFontString(nil, "ARTWORK")
        if nativeFont then nameText:SetFontObject(nativeFont) else nameText:SetFontObject("GameFontNormal") end
        nameText:SetPoint("TOPLEFT", icon, "TOPRIGHT", 6, -2)
        nameText:SetWidth(textWidth)
        nameText:SetJustifyH("LEFT")
        nameText:SetJustifyV("TOP")
        nameText:SetWordWrap(true)
        -- Cap at 2 lines (with a "..." cutoff) so a very long name can never
        -- grow tall enough to run into the price line, which sits at a
        -- fixed spot at the bottom of the icon regardless of name length.
        -- Guarded in case this method isn't available on this client.
        if nameText.SetMaxLines then nameText:SetMaxLines(2) end
        btn.nameText = nameText

        local priceText = btn:CreateFontString(nil, "ARTWORK")
        if nativeFont then priceText:SetFontObject(nativeFont) else priceText:SetFontObject("GameFontNormal") end
        -- Copying the font object also copies its baked-in default color
        -- (gold, same as the name) — override to plain white to match how
        -- the native window actually shows prices.
        priceText:SetTextColor(1, 1, 1)
        -- One size level up from the name text, per feedback — adjusting
        -- the copied font's own size directly rather than guessing at a
        -- differently-named larger preset font object.
        do
            local fontPath, fontSize, fontFlags = priceText:GetFont()
            if fontPath and fontSize then
                priceText:SetFont(fontPath, fontSize + 2, fontFlags)
            end
        end
        -- Anchor to the bottom of the ROW (not just the icon, which is
        -- shorter than the full row height) so price sits at the true
        -- bottom of every card, regardless of icon height or how many
        -- lines the name wraps to.
        priceText:SetPoint("BOTTOMLEFT", btn, "BOTTOMLEFT", iconX + iconW + 6, 4)
        priceText:SetWidth(textWidth)
        priceText:SetJustifyH("LEFT")
        btn.priceText = priceText

        btn:SetScript("OnEnter", function(self)
            if not self.realIndex then return end
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetMerchantItem(self.realIndex)
            GameTooltip:Show()
        end)
        btn:SetScript("OnLeave", function(self) GameTooltip:Hide() end)
        btn:SetScript("OnClick", function(self)
            if not self.realIndex then return end
            if IsModifiedClick() then
                -- Standard WoW convention: Shift = chat link, Ctrl = try-on
                -- in the dressing room, etc. Handle it the same way every
                -- native item button does instead of attempting a purchase.
                local link = GetMerchantItemLink(self.realIndex)
                if link then HandleModifiedItemClick(link) end
                return
            end
            VendorItemFilter:BuyOverlayItem(self.realIndex)
        end)

        btn:Hide()
        overlayButtons[i] = btn
    end
end

local function ItemMatchesSearch(link)
    local search = VendorItemFilter.searchText
    if not search or search == "" then return true end
    local itemName = GetItemInfo(link)
    if not itemName then return false end
    return itemName:lower():find(search, 1, true) ~= nil
end

-- Checks whether the player currently DOESN'T have enough gold (or enough
-- of each required alt-currency item) to buy this item outright. Always
-- computes the real answer regardless of checkbox state — the "Affordable
-- only" checkbox gates whether this contributes to the red tint at render
-- time, rather than this function filtering items out of the list.
local function IsUnaffordable(idx)
    local _, _, price, _, _, _, extendedCost = GetMerchantItemInfo(idx)
    if price and price > 0 then
        if GetMoney and GetMoney() < price then return true end
    end

    if extendedCost and extendedCost ~= 0 then
        for costIdx = 1, 5 do
            local _, itemValue, itemLink = GetMerchantItemCostItem(idx, costIdx)
            if not itemValue or itemValue == 0 then break end
            if itemLink and GetItemCount then
                local id = tonumber(itemLink:match("item:(%d+)"))
                if id then
                    local have = GetItemCount(id) or 0
                    if have < itemValue then return true end
                end
            end
        end
    end

    return false
end

-- Reads the player's current skill level in a named profession/secondary
-- skill (Fishing, Cooking, etc.), checking every profession slot since the
-- exact set/order returned by GetProfessions() varies by client version.
local function GetPlayerSkillLevel(professionName)
    if not (GetProfessions and GetProfessionInfo) then return nil end
    local slots = { GetProfessions() }
    for _, profIndex in ipairs(slots) do
        if profIndex then
            local name, _, skillLevel = GetProfessionInfo(profIndex)
            if name and professionName and name:lower() == professionName:lower() then
                return skillLevel
            end
        end
    end
    return nil
end

-- Scans an item's real tooltip for a "Requires <Profession> (<skill>)" line
-- (e.g. "Requires Fishing (50)") — there's no plain data field for this like
-- there is for level requirements, so tooltip text is the only way to see it.
local function GetRequiredProfessionSkill(idx)
    scanTooltip:ClearLines()
    scanTooltip:SetMerchantItem(idx)
    for i = 1, scanTooltip:NumLines() do
        local fs = _G["VendorItemFilterScanTooltipTextLeft"..i]
        local text = fs and fs:GetText()
        if text then
            local profName, skillReq = text:match("^Requires ([%a ]+) %((%d+)%)$")
            if profName and skillReq then
                return profName, tonumber(skillReq)
            end
        end
    end
    return nil, nil
end

-- Scans the RIGHT column of an item's tooltip (weapon type, speed, etc. —
-- a column we'd never actually checked before, only the left/description
-- side) for text colored red — WoW's standard way of flagging a weapon or
-- armor type your class can't use (e.g. "Crossbow" shown in red for a
-- class with no crossbow proficiency), which isUsable doesn't reliably
-- catch on its own any more than it caught plain level requirements.
local function IsWeaponTypeRestricted(idx)
    scanTooltip:ClearLines()
    scanTooltip:SetMerchantItem(idx)
    for i = 1, scanTooltip:NumLines() do
        local fs = _G["VendorItemFilterScanTooltipTextRight"..i]
        if fs and fs:IsShown() then
            local text = fs:GetText()
            if text and text ~= "" then
                local r, g, b = fs:GetTextColor()
                if r and g and b and r > 0.8 and g < 0.3 and b < 0.3 then
                    return true
                end
            end
        end
    end
    return false
end

-- Single shared check for "can the player use this at all" — right class/
-- race/etc. per the merchant API's isUsable flag, meets its level
-- requirement, meets any profession skill requirement, AND isn't a weapon/
-- armor type flagged red for the player's class. Always evaluated (drives
-- the red icon tint even without any checkbox on).
local function IsItemUnusable(idx, link)
    local _, _, _, _, _, isUsable = GetMerchantItemInfo(idx)
    if isUsable == false then return true end

    if link then
        local _, _, _, _, itemMinLevel = GetItemInfo(link)
        if itemMinLevel and itemMinLevel > 0 then
            local playerLevel = UnitLevel and UnitLevel("player")
            if playerLevel and playerLevel < itemMinLevel then
                return true
            end
        end
    end

    local profName, requiredSkill = GetRequiredProfessionSkill(idx)
    if profName and requiredSkill then
        local playerSkill = GetPlayerSkillLevel(profName)
        if not playerSkill or playerSkill < requiredSkill then
            return true
        end
    end

    if IsWeaponTypeRestricted(idx) then
        return true
    end

    return false
end

-- Scans the tooltip for signs the player already owns this vanity
-- appearance ("You own this vanity item" / "You've collected this
-- appearance") — separate from IsItemUnusable, since "already collected"
-- isn't the same kind of restriction as being blocked from equipping
-- something, and only contributes to the tint when "Usable only" is on.
local function IsAlreadyCollected(idx)
    scanTooltip:ClearLines()
    scanTooltip:SetMerchantItem(idx)
    for i = 1, scanTooltip:NumLines() do
        local fs = _G["VendorItemFilterScanTooltipTextLeft"..i]
        local text = fs and fs:GetText()
        if text and (text:find("You own this vanity item") or text:find("You've collected this appearance")) then
            return true
        end
    end
    return false
end

-- Combined "should this render with the red tint" check for one button.
-- Level/class/profession restrictions always apply; "already collected"
-- and "can't afford" only contribute when their respective checkbox is on
-- — the grid itself never changes size based on any of this, only color.
local function ShouldTintRed(idx, link)
    if IsItemUnusable(idx, link) then return true end
    if VendorItemFilter.usableOnly and IsAlreadyCollected(idx) then return true end
    if VendorItemFilter.affordableOnly and IsUnaffordable(idx) then return true end
    return false
end

function VendorItemFilter:ComputeFilteredIndices()
    local result = {}
    local numItems = GetMerchantNumItems()
    for idx = 1, numItems do
        local link = GetMerchantItemLink(idx)
        if link and ShouldShowItem(link, idx) and ItemMatchesSearch(link) then
            result[#result+1] = idx
        end
    end
    return result
end

-- Scans the WHOLE vendor once (not just the current page) to see if it
-- charges an alt-currency anywhere at all. If it does, gold is treated as
-- irrelevant for the entire time this vendor is open — regardless of which
-- page or filter you're browsing — rather than flipping the display back
-- and forth per page. Vendors that only ever charge real gold never find
-- anything here, so they're completely unaffected.
function VendorItemFilter:DetectVendorCurrency()
    self.vendorCurrencyIDs = {}
    local numItems = GetMerchantNumItems()
    for idx = 1, numItems do
        local link = GetMerchantItemLink(idx)
        if link then
            local _, _, price, _, _, _, extendedCost = GetMerchantItemInfo(idx)
            if (not price or price == 0) and extendedCost and extendedCost ~= 0 then
                for costIdx = 1, 5 do
                    local _, itemValue, itemLink = GetMerchantItemCostItem(idx, costIdx)
                    if not itemValue or itemValue == 0 then break end
                    if itemLink then
                        local id = tonumber(itemLink:match("item:(%d+)"))
                        if id then self.vendorCurrencyIDs[id] = true end
                    end
                end
            end
        end
    end
end

-- Builds a simple sorted snapshot ("itemID,itemID,...") of everything this
-- vendor currently sells, used to detect when its stock has actually
-- changed between visits.
local function BuildVendorSnapshot()
    local ids = {}
    local numItems = GetMerchantNumItems()
    for idx = 1, numItems do
        local link = GetMerchantItemLink(idx)
        if link then
            local id = link:match("item:(%d+)")
            if id then ids[#ids+1] = id end
        end
    end
    table.sort(ids)
    return table.concat(ids, ",")
end

-- Compares this vendor's current stock against what we saw here last time
-- and announces via chat if it's different — keyed by the NPC's own GUID
-- (not name), so two different NPCs that happen to share a name (like
-- Tiraxis in different cities) never get compared against each other.
-- Only announces on a genuine change from a previously-recorded visit —
-- the very first time we ever see a given NPC, there's nothing to compare
-- against yet, so it just silently records the baseline.
function VendorItemFilter:CheckVendorStockChange()
    if not UnitGUID then return end
    local npcGUID = UnitGUID("npc")
    if not npcGUID then return end

    VendorItemFilterDB = VendorItemFilterDB or {}
    VendorItemFilterDB.vendorSnapshots = VendorItemFilterDB.vendorSnapshots or {}

    local currentSnapshot = BuildVendorSnapshot()
    local saved = VendorItemFilterDB.vendorSnapshots[npcGUID]

    if saved and saved.snapshot and saved.snapshot ~= currentSnapshot then
        local npcName = (UnitName and UnitName("npc")) or "This vendor"
        local sinceText = ""
        if saved.lastChanged then
            local minsAgo = math.floor((time() - saved.lastChanged) / 60)
            if minsAgo < 60 then
                sinceText = string.format(" (was last seen changing %d min ago)", minsAgo)
            else
                sinceText = string.format(" (was last seen changing %.1f hr ago)", minsAgo / 60)
            end
        end
        print("|cffffd200VendorItemFilter:|r "..npcName.."'s stock has changed since your last visit!"..sinceText)
        VendorItemFilterDB.vendorSnapshots[npcGUID] = { snapshot = currentSnapshot, lastChanged = time() }
    elseif not saved then
        VendorItemFilterDB.vendorSnapshots[npcGUID] = { snapshot = currentSnapshot, lastChanged = time() }
    end
    -- If saved and unchanged, leave lastChanged as-is — it should reflect
    -- the last time a real CHANGE was observed, not just the last visit.
end

-- Builds a native-style cost string for alt-currency items — e.g. "1100"
-- followed by the currency's own icon, no text label, matching how the
-- native window shows plain gold prices. Also returns the list of currency
-- item IDs used, so the caller can show how many the player currently has.
-- GetMerchantItemCostInfo's reported count has been confirmed unreliable on
-- this server (it returned 0 even when GetMerchantItemCostItem still had
-- real data at slot 1), so instead of trusting the count we just probe
-- slots directly and stop at the first one that comes back empty.
local function BuildExtendedCostText(idx)
    local parts = {}
    local currencyIDs = {}
    for costIdx = 1, 5 do
        local itemTexture, itemValue, itemLink, currencyName = GetMerchantItemCostItem(idx, costIdx)
        if not itemValue or itemValue == 0 then
            break
        end

        if itemTexture then
            parts[#parts+1] = string.format("%d |T%s:14:14:0:0|t", itemValue, itemTexture)
        else
            local label = currencyName
            if not label and itemLink then label = GetItemInfo(itemLink) end
            parts[#parts+1] = string.format("%d %s", itemValue, label or "?")
        end

        if itemLink then
            local id = tonumber(itemLink:match("item:(%d+)"))
            if id then currencyIDs[#currencyIDs+1] = id end
        end
    end

    if #parts == 0 then
        return "|cffff6060Special currency|r", currencyIDs
    end
    return table.concat(parts, ", "), currencyIDs
end

-- Shows how much of the given alt-currency the player currently holds, in
-- the same "number then icon" style as a normal price, replacing the
-- native gold display (MerchantMoneyFrame — a name confirmed directly from
-- this client, not a guess) since gold isn't relevant on an alt-currency
-- page. Restores the native gold display when there's nothing to show.
-- Used both by our filtered overlay and by native "All" browsing, since
-- most of this vendor's stock turns out to be alt-currency priced either way.
local function UpdateCurrencyDisplay(currencyIDs)
    if not overlayCurrencyLabel then return end

    local holdingsText = ""
    local firstID = next(currencyIDs)
    if firstID and GetItemCount then
        local icon = GetItemIcon and GetItemIcon(firstID)
        local count = GetItemCount(firstID) or 0
        if icon then
            holdingsText = string.format("%d |T%s:16:16:0:0|t", count, icon)
        else
            local currencyName = GetItemInfo(firstID)
            holdingsText = string.format("%s: %d", currencyName or "?", count)
        end
    end

    overlayCurrencyLabel:SetText(holdingsText)
    if holdingsText ~= "" then
        overlayCurrencyLabel:Show()
        if MerchantMoneyFrame then MerchantMoneyFrame:Hide() end
        moneyFrameHiddenByUs = true
    else
        overlayCurrencyLabel:Hide()
        if MerchantMoneyFrame and moneyFrameHiddenByUs then MerchantMoneyFrame:Show() end
        moneyFrameHiddenByUs = false
    end
end

function VendorItemFilter:RenderOverlayPage()
    EnsureOverlayButtons()
    if #overlayButtons == 0 then return end

    local indices = self.filteredIndices or {}
    local maxPage = math.max(1, math.ceil(#indices / MERCHANT_ITEMS_PER_PAGE))
    if self.virtualPage > maxPage then self.virtualPage = maxPage end
    if self.virtualPage < 1 then self.virtualPage = 1 end

    local startPos = (self.virtualPage - 1) * MERCHANT_ITEMS_PER_PAGE

    for i = 1, MERCHANT_ITEMS_PER_PAGE do
        local btn = overlayButtons[i]
        local slot = self.SlotOffsets[i]
        local realIndex = indices[startPos + i]

        if realIndex and slot then
            local name, texture, price, stackCount, numAvailable, isUsable, extendedCost = GetMerchantItemInfo(realIndex)
            btn.realIndex = realIndex
            btn.icon:SetTexture(texture)
            btn.nameText:SetText(name or "")

            local link = GetMerchantItemLink(realIndex)
            local unusable = ShouldTintRed(realIndex, link)

            if unusable then
                btn.icon:SetVertexColor(1, 0.1, 0.1)
                if btn.slotBg then btn.slotBg:SetVertexColor(1, 0.3, 0.3) end
                if btn.nameBg then btn.nameBg:SetVertexColor(1, 0.3, 0.3) end
            else
                btn.icon:SetVertexColor(1, 1, 1)
                if btn.slotBg then btn.slotBg:SetVertexColor(1, 1, 1) end
                if btn.nameBg then btn.nameBg:SetVertexColor(1, 1, 1) end
            end
            btn.nameText:SetTextColor(1, 0.82, 0)

            if price and price > 0 then
                btn.priceText:SetText(GetCoinTextureString(price))
            elseif extendedCost and extendedCost ~= 0 then
                btn.priceText:SetText((BuildExtendedCostText(realIndex)))
            else
                btn.priceText:SetText("")
            end

            if stackCount and stackCount > 1 then
                btn.countText:SetText(stackCount)
                btn.countText:Show()
            else
                btn.countText:SetText("")
                btn.countText:Hide()
            end

            if numAvailable and numAvailable > 0 then
                btn.availText:SetText("("..numAvailable..")")
                btn.availText:Show()
            else
                btn.availText:SetText("")
                btn.availText:Hide()
            end

            btn:ClearAllPoints()
            btn:SetPoint("TOPLEFT", MerchantFrame, "TOPLEFT", slot.x, slot.y)
            btn:Show()
        else
            btn.realIndex = nil
            btn:Hide()
        end
    end

    if overlayLabel then
        overlayLabel:SetText(string.format("Page %d of %d  (%d items)", self.virtualPage, maxPage, #indices))
    end

    UpdateCurrencyDisplay(self.vendorCurrencyIDs or {})

    if MerchantPrevPageButton then
        if self.virtualPage <= 1 then MerchantPrevPageButton:Disable() else MerchantPrevPageButton:Enable() end
    end
    if MerchantNextPageButton then
        if self.virtualPage >= maxPage then MerchantNextPageButton:Disable() else MerchantNextPageButton:Enable() end
    end
end

-- Repurpose the native Prev/Next buttons' clicks while a filter is active,
-- and fully restore their normal behavior for "All". HookScript would only
-- ADD a handler alongside the original, which would fire both — we need to
-- replace it conditionally instead, so we capture+restore the original.
local originalPrevClick, originalNextClick

local function HookPagingButtons()
    if pagingHooked then return end
    pagingHooked = true

    if MerchantPrevPageButton then
        originalPrevClick = MerchantPrevPageButton:GetScript("OnClick")
        MerchantPrevPageButton:SetScript("OnClick", function(self, ...)
            if not VendorItemFilter:IsOverlayActive() then
                if originalPrevClick then originalPrevClick(self, ...) end
            else
                VendorItemFilter.virtualPage = math.max(1, (VendorItemFilter.virtualPage or 1) - 1)
                VendorItemFilter:RenderOverlayPage()
            end
        end)
    end

    if MerchantNextPageButton then
        originalNextClick = MerchantNextPageButton:GetScript("OnClick")
        MerchantNextPageButton:SetScript("OnClick", function(self, ...)
            if not VendorItemFilter:IsOverlayActive() then
                if originalNextClick then originalNextClick(self, ...) end
            else
                VendorItemFilter.virtualPage = (VendorItemFilter.virtualPage or 1) + 1
                VendorItemFilter:RenderOverlayPage() -- clamps back down internally
            end
        end)
    end
end

-- APLICAR FILTRO
-- Single source of truth for "should our custom overlay be driving the
-- view right now" — used here AND by the Prev/Next button handlers below,
-- so they can never disagree about which mode is actually active the way
-- they briefly did (Next/Prev only checked currentFilter=="ALL" directly,
-- missing the case where category is "All" but search/a checkbox is
-- forcing the overlay anyway).
function VendorItemFilter:IsOverlayActive()
    local searchActive = self.searchText and self.searchText ~= ""
    return self.currentFilter ~= "ALL" or searchActive or self.affordableOnly or self.usableOnly
end

-- Tracks which mode we were in on the last ApplyFilter call, so we can
-- detect the MOMENT we transition between native and overlay rendering —
-- that's the only time page-syncing should happen; syncing on every call
-- would fight with the player's own Next/Prev clicks within a mode.
local wasOverlayActive = false
-- Guards the one operation here that's actually risky (writing to the
-- native MerchantFrame.page and forcing a repaint) — wrapped in pcall too,
-- learning from an earlier bug where an interrupted nested update call
-- left a similar guard stuck forever and the vendor permanently blank.
local isSyncingNativePage = false

function VendorItemFilter:ApplyFilter()
    if isSyncingNativePage then return end
    if not MerchantFrame then return end

    -- Our whole system only makes sense on the "Merchant" (buy) tab — the
    -- Buyback tab shows a completely different item list (GetBuybackItemInfo,
    -- not GetMerchantItemInfo/GetMerchantItemLink/etc.) that none of this
    -- code was built to understand. Disable entirely and hide our own UI
    -- rather than trying to filter/render data that doesn't mean what we
    -- think it means there.
    if MerchantFrame.selectedTab and MerchantFrame.selectedTab ~= 1 then
        for _, btn in ipairs(overlayButtons) do btn:Hide() end
        if overlayLabel then overlayLabel:Hide() end
        if overlayCurrencyLabel then overlayCurrencyLabel:Hide() end
        if MerchantMoneyFrame and moneyFrameHiddenByUs then
            MerchantMoneyFrame:Show()
            moneyFrameHiddenByUs = false
        end
        if VendorItemFilterDropdown then VendorItemFilterDropdown:Hide() end
        if VendorItemFilterSearchBox then VendorItemFilterSearchBox:Hide() end
        if VendorItemFilterAffordCheck then VendorItemFilterAffordCheck:Hide() end
        if VendorItemFilterUsableCheck then VendorItemFilterUsableCheck:Hide() end
        local nativeText = FindNativePageText()
        if nativeText then nativeText:Show() end
        -- Restore native item buttons in case our overlay left them hidden
        -- from an earlier visit to the Merchant tab — Blizzard's own
        -- buyback rendering correctly hides any slots beyond the real
        -- buyback item count once we stop interfering with them.
        for i = 1, MERCHANT_ITEMS_PER_PAGE do
            local nativeBtn = _G["MerchantItem"..i]
            if nativeBtn then nativeBtn:Show() end
        end
        return
    end
    if VendorItemFilterDropdown then VendorItemFilterDropdown:Show() end
    if VendorItemFilterSearchBox then VendorItemFilterSearchBox:Show() end
    if VendorItemFilterAffordCheck then VendorItemFilterAffordCheck:Show() end
    if VendorItemFilterUsableCheck then VendorItemFilterUsableCheck:Show() end

    CaptureSlotOffsets()
    HookPagingButtons()

    if not self:IsOverlayActive() then
        if wasOverlayActive then
            -- Just transitioned from overlay back to native — sync native's
            -- page to wherever we'd navigated to while browsing the
            -- overlay, so toggling a checkbox off doesn't silently jump you
            -- back to whatever native page was stale from before you
            -- turned it on. Done first, before anything below reads
            -- MerchantFrame.page, so that logic sees the corrected value.
            local targetPage = self.virtualPage or 1
            if MerchantFrame.page ~= targetPage then
                isSyncingNativePage = true
                MerchantFrame.page = targetPage
                pcall(MerchantFrame_Update)
                isSyncingNativePage = false
            end
        end
        wasOverlayActive = false

        for _, btn in ipairs(overlayButtons) do btn:Hide() end
        if overlayLabel then overlayLabel:Hide() end
        local nativeText = FindNativePageText()
        if nativeText then nativeText:Show() end

        -- Always correct each native slot's visibility to match whether it
        -- genuinely has an item on the current page — not just once right
        -- after leaving a filtered view. Blizzard's own update code appears
        -- to only ever call :Hide() on empty slots and assume already-shown
        -- ones stay shown, rather than re-asserting :Show() every time; that
        -- meant slots we'd hidden ourselves while a filter was active could
        -- stay stuck hidden on later native Next/Prev clicks, since nothing
        -- was correcting them anymore after the one-time fix. Doing this
        -- unconditionally (and cheaply — just Show/Hide, no repaint call)
        -- keeps every page correct regardless of what state things were
        -- left in.
        local numItems = GetMerchantNumItems()
        for i = 1, MERCHANT_ITEMS_PER_PAGE do
            local nativeBtn = _G["MerchantItem"..i]
            if nativeBtn then
                local idx = (MerchantFrame.page - 1) * MERCHANT_ITEMS_PER_PAGE + i
                if idx <= numItems then nativeBtn:Show() else nativeBtn:Hide() end
            end
        end

        -- Even in native "All" browsing, gold stays hidden for the whole
        -- visit if this vendor charges an alt-currency anywhere at all
        -- (detected once when the vendor opened), rather than toggling
        -- back and forth depending on what happens to be on this one page.
        EnsureOverlayLabel()
        UpdateCurrencyDisplay(self.vendorCurrencyIDs or {})

        -- Our own overlay pagination disables Prev/Next at ITS virtual page
        -- boundaries (e.g. disabling Prev on page 1 of search results). That
        -- disabled state doesn't automatically clear when we come back to
        -- normal "All" browsing, which could leave Prev/Next stuck disabled
        -- even on a real page where native navigation should work fine.
        -- Recompute the correct enabled state from the real native page here.
        local maxNativePage = math.max(1, math.ceil(numItems / MERCHANT_ITEMS_PER_PAGE))
        if MerchantPrevPageButton then
            if MerchantFrame.page and MerchantFrame.page > 1 then
                MerchantPrevPageButton:Enable()
            else
                MerchantPrevPageButton:Disable()
            end
        end
        if MerchantNextPageButton then
            if MerchantFrame.page and MerchantFrame.page < maxNativePage then
                MerchantNextPageButton:Enable()
            else
                MerchantNextPageButton:Disable()
            end
        end
        return
    end

    if not wasOverlayActive then
        -- Just transitioned from native to overlay — start on whatever
        -- native page we were just looking at, so toggling a checkbox on
        -- doesn't jump you to virtualPage's old, possibly stale value.
        self.virtualPage = MerchantFrame.page or 1
    end
    wasOverlayActive = true

    -- Custom overlay mode: gather every matching item across the ENTIRE
    -- vendor (not just the current native page), then render our own
    -- compacted grid built purely from that merged list.
    self.filteredIndices = self:ComputeFilteredIndices()

    SetNativeItemButtonsShown(false)
    local nativeText = FindNativePageText()
    if nativeText then nativeText:Hide() end
    EnsureOverlayLabel()
    if overlayLabel then overlayLabel:Show() end
    if overlayCurrencyLabel then overlayCurrencyLabel:Show() end

    self:RenderOverlayPage()
end

-- Wraps UIDropDownMenu_SetText to also re-apply the text region's real
-- width every time. UIDropDownMenu_SetText is called from three different
-- places (creation, every filter change, every vendor open) and any of
-- those could plausibly reset the text width back to its tiny 25px default
-- the same way InitDropdown was resetting the border width — reapplying it
-- here every time is cheap insurance against that.
local function SetDropdownText(text)
    UIDropDownMenu_SetText(VendorItemFilterDropdown, text)
    if VendorItemFilterDropdownText then
        VendorItemFilterDropdownText:SetWidth(100)
    end
end

-- CREAR DROPDOWN
local function CreateDropdown()
    if VendorItemFilterDropdown then return end
    local dropdown = CreateFrame("Frame", "VendorItemFilterDropdown", MerchantFrame, "UIDropDownMenuTemplate")

    if IsAddOnLoaded("ElvUI") then
        dropdown:SetPoint("BOTTOMLEFT", MerchantFrame, "BOTTOMLEFT", -19, 80)
    else
        dropdown:SetPoint("TOPLEFT", MerchantFrame, "TOPLEFT", 60, -30)
    end


    UIDropDownMenu_SetWidth(dropdown, 110)
    SetDropdownText(L.ALL)

    -- Search box: live-filters by item name, layered on top of whatever
    -- category is currently selected (or searches the whole vendor by name
    -- if the category is "All"). Anchored beside the (now narrower)
    -- dropdown using its confirmed real right edge — "LEFT"-to-"RIGHT"
    -- anchoring also auto-centers it vertically against the dropdown.
    local searchBox = CreateFrame("EditBox", "VendorItemFilterSearchBox", MerchantFrame, "InputBoxTemplate")
    searchBox:SetSize(90, 14)
    searchBox:SetAutoFocus(false)
    searchBox:SetPoint("LEFT", dropdown, "RIGHT", 5, 0)

    -- Small clear (x) button, shown only once there's text to clear.
    local clearBtn = CreateFrame("Button", "VendorItemFilterSearchClear", searchBox)
    clearBtn:SetSize(14, 14)
    clearBtn:SetPoint("RIGHT", searchBox, "RIGHT", -2, 0)
    local clearText = clearBtn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    clearText:SetAllPoints(clearBtn)
    clearText:SetText("x")
    clearText:SetTextColor(0.9, 0.3, 0.3)
    clearBtn:SetScript("OnClick", function()
        searchBox:SetText("")
        searchBox:ClearFocus()
    end)
    clearBtn:Hide()

    -- Grey placeholder hint (not real text — just a decorative label shown
    -- behind the input when it's empty and unfocused, hidden the moment
    -- you start typing or click into the box).
    local placeholder = searchBox:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    placeholder:SetPoint("LEFT", searchBox, "LEFT", 6, 0)
    placeholder:SetText("Search...")

    local function UpdatePlaceholder()
        if searchBox:GetText() == "" then
            placeholder:Show()
            clearBtn:Hide()
        else
            placeholder:Hide()
            clearBtn:Show()
        end
    end

    searchBox:SetScript("OnTextChanged", function(self)
        VendorItemFilter.searchText = self:GetText():lower()
        VendorItemFilter.virtualPage = 1
        VendorItemFilter:ApplyFilter()
        UpdatePlaceholder()
    end)
    searchBox:SetScript("OnEditFocusGained", function(self) placeholder:Hide() end)
    searchBox:SetScript("OnEditFocusLost", UpdatePlaceholder)
    searchBox:SetScript("OnEscapePressed", function(self)
        self:SetText("")
        self:ClearFocus()
    end)
    searchBox:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    UpdatePlaceholder()

    -- "Affordable only" checkbox: hides anything the player can't currently
    -- buy outright (gold or, for alt-currency items, the required item
    -- count), layered on top of whatever category/search filter is active —
    -- same idea as search, and forces our overlay even under "All".
    local affordCheck = CreateFrame("CheckButton", "VendorItemFilterAffordCheck", MerchantFrame, "UICheckButtonTemplate")
    affordCheck:SetSize(20, 20)
    affordCheck:SetPoint("TOPLEFT", searchBox, "BOTTOMLEFT", -4, -4)
    affordCheck:SetChecked(false)

    local affordLabel = affordCheck:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    affordLabel:SetPoint("LEFT", affordCheck, "RIGHT", 2, 0)
    affordLabel:SetText("Affordable only")

    affordCheck:SetScript("OnClick", function(self)
        VendorItemFilter.affordableOnly = self:GetChecked() and true or false
        SaveCheckboxState("affordableOnly", VendorItemFilter.affordableOnly)
        VendorItemFilter:ApplyFilter()
    end)

    -- "Usable only" checkbox: colors items red if you can't use them at
    -- all (wrong class/race/etc., too low level) or have already
    -- collected their appearance — same list, just highlighted, never
    -- removed from the grid.
    local usableCheck = CreateFrame("CheckButton", "VendorItemFilterUsableCheck", MerchantFrame, "UICheckButtonTemplate")
    usableCheck:SetSize(20, 20)
    usableCheck:SetPoint("LEFT", dropdown, "LEFT", 0, 0)
    usableCheck:SetPoint("TOP", affordCheck, "TOP", 0, 0)
    usableCheck:SetChecked(false)

    local usableLabel = usableCheck:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    usableLabel:SetPoint("LEFT", usableCheck, "RIGHT", 2, 0)
    usableLabel:SetText("Usable only")

    usableCheck:SetScript("OnClick", function(self)
        VendorItemFilter.usableOnly = self:GetChecked() and true or false
        SaveCheckboxState("usableOnly", VendorItemFilter.usableOnly)
        VendorItemFilter:ApplyFilter()
    end)
end

-- CAMBIAR FILTRO
function VendorItemFilter:SetFilter(filterKey)
    self.currentFilter = filterKey or "ALL"
    SaveFilter(self.currentFilter)  -- Guardamos el último filtro

    -- Always start back at the first page of results whenever the filter
    -- changes. This is now purely our own virtual page counter — we never
    -- touch MerchantFrame.page/native paging at all anymore.
    self.virtualPage = 1

    local displayText = L.ALL
    if filterKey and filterKey:find("_") and filterKey:match("^(%a+)_(%a+)$") and VendorItemFilter.ArmorSlots[filterKey:match("^(%a+)_")] then
        local typ, slot = filterKey:match("^(%a+)_(%a+)$")
        displayText = VendorItemFilter.ArmorSlots[typ].text .. " - " .. (ArmorSlotText[slot] or slot)
    elseif VendorItemFilter.ArmorSlots[filterKey] then
        displayText = VendorItemFilter.ArmorSlots[filterKey].text
    elseif VendorItemFilter.ArmorJewelry[filterKey] then
        displayText = VendorItemFilter.ArmorJewelry[filterKey].text
    elseif VendorItemFilter.ArmorOther[filterKey] then
        displayText = VendorItemFilter.ArmorOther[filterKey].text
    else
        local matchedCosmetic = false
        for _, cat in ipairs(VendorItemFilter.Cosmetics) do
            if filterKey == cat.filterKey then
                displayText = cat.text
                matchedCosmetic = true
                break
            end
        end
        if not matchedCosmetic then
            for _, catData in ipairs(VendorItemFilter.WeaponCategories) do
                if filterKey == catData.key then
                    displayText = catData.text
                else
                    for _, sub in ipairs(catData.subs) do
                        if filterKey == (catData.key.."_"..sub.key) then
                            displayText = sub.text
                        end
                    end
                end
            end
        end
    end

    SetDropdownText(displayText)
    self:ApplyFilter()

    -- Close the whole dropdown (all nested levels) once a choice is made,
    -- rather than leaving it open after picking a filter.
    CloseDropDownMenus()
end

-- INICIAR DROPDOWN
-- Counts how many items on the CURRENT vendor would match a given filter
-- key, without changing the actual active filter — powers live counts like
-- "Mounts (4)" in the dropdown, so a category shows whether it's worth
-- clicking into before you do.
local function CountMatchingItems(filterKey)
    local savedFilter = VendorItemFilter.currentFilter
    VendorItemFilter.currentFilter = filterKey
    local count = 0
    local numItems = GetMerchantNumItems()
    for idx = 1, numItems do
        local link = GetMerchantItemLink(idx)
        if link and ShouldShowItem(link, idx) then
            count = count + 1
        end
    end
    VendorItemFilter.currentFilter = savedFilter
    return count
end

local function WithCount(text, filterKey)
    return string.format("%s (%d)", text, CountMatchingItems(filterKey))
end

function VendorItemFilter:InitDropdown()
    local function OnClick(selfArg) VendorItemFilter:SetFilter(selfArg.value) end

    UIDropDownMenu_Initialize(VendorItemFilterDropdown,function(selfArg,level,menuList)
        local info = UIDropDownMenu_CreateInfo()
        if level==1 then
            info.text,info.value,info.func=L.ALL,"ALL",OnClick
            UIDropDownMenu_AddButton(info,level)

            info.text,info.hasArrow,info.menuList,info.notCheckable=L.Armors,true,"ARMOR",true
            UIDropDownMenu_AddButton(info,level)

            info.text,info.hasArrow,info.menuList,info.notCheckable=L.Weapons,true,"WEAPONS",true
            UIDropDownMenu_AddButton(info,level)

            info.text,info.hasArrow,info.menuList,info.notCheckable=TX("Cosmetics","Cosmetics"),true,"COSMETICS",true
            UIDropDownMenu_AddButton(info,level)

        elseif menuList=="ARMOR" then
            local ainfo=UIDropDownMenu_CreateInfo()
            ainfo.text=L.Types
            ainfo.hasArrow=true
            ainfo.menuList="ARMOR_TYPES"
            ainfo.notCheckable=true
            UIDropDownMenu_AddButton(ainfo,level)

            local jinfo=UIDropDownMenu_CreateInfo()
            jinfo.text=L.Jewelry
            jinfo.hasArrow=true
            jinfo.menuList="ARMOR_JEWELRY"
            jinfo.notCheckable=true
            UIDropDownMenu_AddButton(jinfo,level)

            local oinfo=UIDropDownMenu_CreateInfo()
            oinfo.text=L.Other
            oinfo.hasArrow=true
            oinfo.menuList="ARMOR_OTHER"
            oinfo.notCheckable=true
            UIDropDownMenu_AddButton(oinfo,level)

        elseif menuList=="ARMOR_TYPES" then
            for typ,data in pairs(VendorItemFilter.ArmorSlots) do
                local ainfo=UIDropDownMenu_CreateInfo()
                ainfo.text=WithCount(data.text, typ)
                ainfo.hasArrow=true
                ainfo.menuList=typ
                ainfo.notCheckable=true
                ainfo.func=function(self) VendorItemFilter:SetFilter(typ) end
                UIDropDownMenu_AddButton(ainfo,level)
            end
        elseif VendorItemFilter.ArmorSlots[menuList] then
            for _,slot in ipairs(VendorItemFilter.ArmorSlots[menuList].slots) do
                local sinfo=UIDropDownMenu_CreateInfo()
                local filterKey = menuList.."_"..slot
                sinfo.text=WithCount(ArmorSlotText[slot] or slot, filterKey)
                sinfo.value=filterKey
                sinfo.func=OnClick
                UIDropDownMenu_AddButton(sinfo,level)
            end
        elseif menuList=="ARMOR_JEWELRY" then
            for cat,v in pairs(VendorItemFilter.ArmorJewelry) do
                local jinfo=UIDropDownMenu_CreateInfo()
                jinfo.text=WithCount(v.text, cat)
                jinfo.value=cat
                jinfo.func=OnClick
                UIDropDownMenu_AddButton(jinfo,level)
            end
        elseif menuList=="ARMOR_OTHER" then
            for cat,v in pairs(VendorItemFilter.ArmorOther) do
                local oinfo=UIDropDownMenu_CreateInfo()
                oinfo.text=WithCount(v.text, cat)
                oinfo.value=cat
                oinfo.func=OnClick
                UIDropDownMenu_AddButton(oinfo,level)
            end
        elseif menuList=="COSMETICS" then
            for _, cat in ipairs(VendorItemFilter.Cosmetics) do
                local cinfo=UIDropDownMenu_CreateInfo()
                cinfo.text=WithCount(cat.text, cat.filterKey)
                cinfo.value=cat.filterKey
                cinfo.func=OnClick
                UIDropDownMenu_AddButton(cinfo,level)
            end
        elseif menuList=="WEAPONS" then
            for _, catData in ipairs(VendorItemFilter.WeaponCategories) do
                local winfo=UIDropDownMenu_CreateInfo()
                winfo.text=WithCount(catData.text, catData.key)
                if #catData.subs > 1 then
                    winfo.hasArrow=true
                    winfo.menuList="WEAPONCAT_"..catData.key
                    winfo.notCheckable=true
                    winfo.func=function(self) VendorItemFilter:SetFilter(catData.key) end
                else
                    -- Only one real sub-choice exists — no point drilling
                    -- into a submenu that would just repeat this same name
                    -- (e.g. "Ranged" > "Ranged"). Make it directly clickable.
                    winfo.value=catData.key
                    winfo.func=OnClick
                end
                UIDropDownMenu_AddButton(winfo,level)
            end
        elseif menuList and menuList:find("^WEAPONCAT_") then
            local catKey = menuList:sub(("WEAPONCAT_"):len()+1)
            for _, catData in ipairs(VendorItemFilter.WeaponCategories) do
                if catData.key == catKey then
                    for _, sub in ipairs(catData.subs) do
                        local sinfo=UIDropDownMenu_CreateInfo()
                        local filterKey = catData.key.."_"..sub.key
                        sinfo.text=WithCount(sub.text, filterKey)
                        sinfo.value=filterKey
                        sinfo.func=OnClick
                        UIDropDownMenu_AddButton(sinfo,level)
                    end
                end
            end
        end
    end)

    -- (Width is set once in CreateDropdown now — this used to reset it back
    -- to 180/140 on every vendor open, silently undoing any narrower size.)
    SetDropdownText(L.ALL)
end

-- Scanning the full vendor list (to build the merged overlay view) means
-- GET_ITEM_INFO_RECEIVED can fire dozens of times in quick succession as
-- each item's data streams in. Debounce those into a single re-filter
-- ~0.2s after the last one arrives, using a plain OnUpdate timer since
-- C_Timer doesn't exist on this client.
local refreshFrame = CreateFrame("Frame")
local refreshCountdown = nil
refreshFrame:Hide()
refreshFrame:SetScript("OnUpdate", function(self, elapsed)
    refreshCountdown = refreshCountdown - elapsed
    if refreshCountdown <= 0 then
        self:Hide()
        refreshCountdown = nil
        if MerchantFrame and MerchantFrame:IsShown() then
            VendorItemFilter:ApplyFilter()
        end
    end
end)

local function RequestDebouncedRefresh()
    refreshCountdown = 0.2
    refreshFrame:Show()
end

-- EVENTOS
local f=CreateFrame("Frame")
f:RegisterEvent("MERCHANT_SHOW")
f:RegisterEvent("MERCHANT_CLOSED")
f:RegisterEvent("GET_ITEM_INFO_RECEIVED")
f:RegisterEvent("PLAYER_MONEY")
f:RegisterEvent("BAG_UPDATE")
f:SetScript("OnEvent", function(self,event)
    if event=="MERCHANT_SHOW" then
        CreateDropdown()
        VendorItemFilter:InitDropdown()
        VendorItemFilter.searchText = ""
        if VendorItemFilterSearchBox then VendorItemFilterSearchBox:SetText("") end
        ResetSlotOffsetsCache()
        -- Checkboxes persist across vendors/sessions — unlike the category
        -- filter and search, which always reset to All/empty on purpose.
        VendorItemFilter.affordableOnly = LoadCheckboxState("affordableOnly")
        if VendorItemFilterAffordCheck then VendorItemFilterAffordCheck:SetChecked(VendorItemFilter.affordableOnly) end
        VendorItemFilter.usableOnly = LoadCheckboxState("usableOnly")
        if VendorItemFilterUsableCheck then VendorItemFilterUsableCheck:SetChecked(VendorItemFilter.usableOnly) end
        VendorItemFilter:DetectVendorCurrency()
        VendorItemFilter:CheckVendorStockChange()
        VendorItemFilter:SetFilter("ALL")
        -- One extra automatic pass shortly after opening, in case the very
        -- first render had anything settle wrong (e.g. this vendor's items
        -- were already cached from earlier this session, so our usual
        -- data-arrival refresh never gets triggered to catch it).
        RequestDebouncedRefresh()
    elseif event=="MERCHANT_CLOSED" then
        -- Reset to All on close rather than remembering the last filter
        -- for next time — every fresh vendor visit starts unfiltered.
        VendorItemFilter.currentFilter = "ALL"
        SaveFilter("ALL")
    elseif event=="GET_ITEM_INFO_RECEIVED" then
        -- An item's data just finished loading server-side (common the first
        -- time a vendor's cosmetic items are seen, and now common across the
        -- whole vendor since we scan every page to skip blank ones). Batch
        -- these up rather than re-filtering on every single one.
        if MerchantFrame and MerchantFrame:IsShown() then
            RequestDebouncedRefresh()
        end
    elseif event=="PLAYER_MONEY" or event=="BAG_UPDATE" then
        -- Only worth refreshing for this if "affordable only" is actually
        -- on — otherwise gold/bag changes don't affect what's shown at all.
        if VendorItemFilter.affordableOnly and MerchantFrame and MerchantFrame:IsShown() then
            RequestDebouncedRefresh()
        end
    end
end)

hooksecurefunc("MerchantFrame_Update",function() VendorItemFilter:ApplyFilter() end)
hooksecurefunc("MerchantFrame_UpdateMerchantInfo",function() VendorItemFilter:ApplyFilter() end)