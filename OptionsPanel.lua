--[[
Written by: Simca@Malfurion-US

Thanks to Hugh@Burning-Blade, a co-author for the first few versions of the AddOn.

Special thanks to Ro for inspiration for the overall structure of this options panel (and the title/version/description code)

Page breakout reformatting originally by NoctusMirus@Proudmoore-US

Pages:
    Main            title, version, author, description, Set Defaults
    Access Options  title only (to be filled in later)
    Breed Options   format dropdown, "Show BreedIDs in the Name line..."
    Tool Tips       tooltip toggles and tooltip contents
]]--

--GLOBALS: BPBID_Options

-- Get folder path and set addon namespace
local addonname, internal = ...
local properName = "Battle Pet BreedID"

---------------------------------------------------------------------------
-- Default settings
---------------------------------------------------------------------------
local DEFAULTS = {
    format = 3,
    Access = {
        AddOnsCompartment = true,   -- Show in Blizzard's AddOns Compartment
        --uncomment next line and remove this if a minimap button is added
        --MiniMapButton     = true,   -- Show on Blizzard's MiniMap
    },
    Breedtip = {
        AllStats           = false, -- All breeds' base stats (level 1 Poor)
        AllStats25         = true,  -- All breeds' stats at level 25
        AllStats25Rare     = true,  -- Assume Rare at level 25
        Collected          = true,  -- Current pet's collected breeds
        Current            = true,  -- Current pet's breed
        CurrentStats       = false, -- Current breed's base stats (level 1 Poor)
        CurrentStats25     = true,  -- Current breed's stats at level 25
        CurrentStats25Rare = true,  -- Assume Rare at level 25
        Possible           = true,  -- Current pet's possible breeds
        SpeciesBase        = false, -- Species' base stats
    },
    Names = {
        BattleTooltip      = true,  -- In-battle tooltip headers
        BPT                = true,  -- Item tooltip headers
        FBPT               = true,  -- Chat link tooltip headers
        HSFUpdate          = true,  -- Pet Journal scrolling frame
        HSFUpdateRarity    = true,  -- Color scrolling frame by rarity
        PJT                = true,  -- Pet Journal tooltip header
        PJTRarity          = false, -- Color Pet Journal tooltip headers by rarity
        PrimaryBattle      = true,  -- In Battle (on primary pets for both owners)
    },
    Tooltips = {
        BattleTooltip      = true,  -- Show In Battle
        BPT                = true,  -- Show On Items
        Enabled            = true,  -- Master switch
        FBPT               = true,  -- Show On Chat Links
        PJT                = true,  -- Show In the Pet Journal
    },
}

---------------------------------------------------------------------------
-- Widget helpers
---------------------------------------------------------------------------
local function CreatePage(titleText)
    local page = CreateFrame("Frame")
    page:Hide() -- so that OnShow fires the first time the page is displayed

    page.title = page:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    page.title:SetPoint("TOPLEFT", 16, -16)
    page.title:SetText(titleText)
    return page
end

local function CreateText(parent, fontName, text)
    local font = parent:CreateFontString(nil, "ARTWORK", fontName)
    font:SetJustifyH("LEFT")
    font:SetJustifyV("TOP")
    font:SetText(text)
    return font
end

local function CreateHeading(parent, text)
    local font = CreateText(parent, "GameFontNormal", text)
    font:SetTextColor(1, 1, 1, 1)
    return font
end

---------------------------------------------------------------------------
-- Pages
---------------------------------------------------------------------------
local mainPage = CreatePage(properName)
local accessPage = CreatePage("Access Options")
local breedPage = CreatePage("Breed Options")
local tooltipPage = CreatePage("Tool Tips")

---------------------------------------------------------------------------
-- Checkbox column builder
---------------------------------------------------------------------------
local checkboxes = {} -- every checkbox, in creation order
local OnCheckboxClick -- defined further down

-- Returns a function that stacks headings and checkboxes under "anchor"
local function NewColumn(page, anchor, x, y)
    local last, lastIndent = anchor, 0
    local column = {}

    local function Place(widget, indent, gap)
        local point = (last == anchor) and "TOPLEFT" or "BOTTOMLEFT"
        local dx = (last == anchor) and x or (indent - lastIndent)
        local dy = (last == anchor) and y or -gap
        widget:SetPoint("TOPLEFT", last, point, dx, dy)
        last, lastIndent = widget, indent
    end

    function column.Heading(text)
        Place(CreateHeading(page, text), 0, 12)
    end

    -- isChild makes a small, indented checkbox
    function column.Checkbox(group, key, text, isChild)
        local box = CreateFrame("CheckButton", nil, page, "UICheckButtonTemplate")
        local size = isChild and 16 or 32
        box:SetSize(size, size)
        box.text:SetFontObject(isChild and "GameFontNormalSmall" or "GameFontNormal")
        box.text:SetText(" " .. text)
        box.group, box.key = group, key
        box:SetScript("OnClick", function(self) OnCheckboxClick(self) end)
        Place(box, isChild and 32 or 0, 0)
        table.insert(checkboxes, box)
    end

    return column
end

---------------------------------------------------------------------------
-- Main page
---------------------------------------------------------------------------
local version = CreateText(mainPage, "GameFontNormalSmall",
    "version " .. C_AddOns.GetAddOnMetadata(addonname, "Version"))
version:SetPoint("TOPLEFT", mainPage.title, "BOTTOMLEFT", 0, -8)

local author = CreateText(mainPage, "GameFontNormalSmall",
    "created by " .. C_AddOns.GetAddOnMetadata(addonname, "Author"))
author:SetPoint("TOPLEFT", version, "BOTTOMLEFT", 0, -4)

local description = CreateText(mainPage, "GameFontHighlight",
    "Battle Pet BreedID displays the BreedID of pets in your journal, in battle, in chat links, and in item tooltips.")
description:SetWidth(580)
description:SetPoint("TOPLEFT", author, "BOTTOMLEFT", 0, -12)

local defaultButton = CreateFrame("Button", nil, mainPage, "UIPanelButtonTemplate")
defaultButton:SetSize(110, 24)
defaultButton:SetText("Set Defaults")
defaultButton:SetPoint("TOPLEFT", description, "BOTTOMLEFT", 0, -16)

local shoutOuts = "Shoutout to the following for their various assists!\n" ..
                  "- Adal4\n" ..
                  "- GurliGebis\n" ..
                  "- icbat\n" ..
                  "- KyrosKrane\n" ..
                  "- NoctusMirus-Proudmoore (Americas & Oceanic)\n" ..
                  "- olescheller\n" ..
                  "- Ro\n" ..
                  "- skupfer"
local shoutOut = CreateText(mainPage, "GameFontWhite", shoutOuts)
shoutOut:SetPoint("TOPLEFT", defaultButton, "BOTTOMLEFT", 0, -32)

---------------------------------------------------------------------------
-- Access Options page
---------------------------------------------------------------------------
local baoc = NewColumn(accessPage, accessPage.title, 0, -40)
baoc.Heading("Show in Blizzard's AddOns Compartment")
baoc.Checkbox("Access", "AddOnsCompartment", "Show in Blizzard's AddOns Compartment (Changes take effect with UI Reload)")

--[[ prepared for if the minimap idea is added
local miniMap = NewColumn(accessPage, accessPage.title, 0, -100)
miniMap.Heading("Show on your MiniMap")
miniMap.Checkbox("Access", "MiniMapButton", "Show on MiniMap")
--]]

---------------------------------------------------------------------------
-- Breed Options page
---------------------------------------------------------------------------
local formats = {
    "Number (3)",
    "Dual numbers (3/13)",
    "Letters (B/B)",
}

local formatTexts = {
    "The number system was created by Blizzard developers and is used internally (it was discovered via the Web API). As such, it is fairly arbitrary (why does it start at 3?), but it was all we had at first. However, some people have learned the system by numbers, and a few older resources and addons use it.",
    "Same as numbers but for people who like a reminder that we cannot figure out the sex of pets in-game. Male pets are the first number (3 - 12) and female pets are the second number (13 - 22). Remember that not all pets can be both sexes. For example, all (?) Elemental type pets are exclusively male.",
    "The letter system was developed as a way to more quickly tell breeds apart from each other. Each letter represents one half of the stat contribution that makes up a breed. A few examples: S/S (#5) is a pure Speed breed. S/B (#11) is half Speed with the other half Balanced between all three stats. H/P (#7) is half Health and half Power.",
}

local formatMenu = BPBID_OptionsFormatMenu
    or CreateFrame("Button", "BPBID_OptionsFormatMenu", breedPage, "UIDropDownMenuTemplate")
formatMenu:ClearAllPoints()
formatMenu:SetPoint("TOPLEFT", breedPage.title, "BOTTOMLEFT", -16, -12)

local formatBlurb = CreateText(breedPage, "GameFontHighlight", "")
formatBlurb:SetSize(580, 70)
formatBlurb:SetPoint("TOPLEFT", formatMenu, "BOTTOMLEFT", 16, -8)

local names = NewColumn(breedPage, formatBlurb, 0, -82)
names.Heading("Show BreedIDs in the Name line...")
names.Checkbox("Names", "PrimaryBattle", "In Battle (on primary pets)")
names.Checkbox("Names", "BattleTooltip", "On in-battle tooltips")
names.Checkbox("Names", "BPT", "In Item tooltips")
names.Checkbox("Names", "FBPT", "In Chat Link tooltips")
names.Checkbox("Names", "HSFUpdate", "In the Pet Journal scrolling frame")
names.Checkbox("Names", "HSFUpdateRarity", "Color Pet Journal scrolling frame by rarity", true)
names.Checkbox("Names", "PJT", "In the Pet Journal description tooltip")
names.Checkbox("Names", "PJTRarity", "Color Pet Journal tooltip headers by rarity", true)

---------------------------------------------------------------------------
-- Tool Tips page (two columns, so it fits without scrolling)
---------------------------------------------------------------------------
local where = NewColumn(tooltipPage, tooltipPage.title, 0, -40)
where.Checkbox("Tooltips", "Enabled", "Enable Battle Pet BreedID Tooltips")
where.Heading("Show Battle Pet BreedID Tooltips...")
where.Checkbox("Tooltips", "BattleTooltip", "In Battle")
where.Checkbox("Tooltips", "BPT", "On Items")
where.Checkbox("Tooltips", "FBPT", "On Chat Links")
where.Checkbox("Tooltips", "PJT", "In the Pet Journal")

local what = NewColumn(tooltipPage, tooltipPage.title, 300, -40)
what.Heading("In Tooltips, show...")
what.Checkbox("Breedtip", "Current", "Current pet's breed")
what.Checkbox("Breedtip", "Possible", "Current pet's possible breeds")
what.Checkbox("Breedtip", "Collected", "Current pet's collected breeds")
what.Checkbox("Breedtip", "SpeciesBase", "Pet species' base stats")
what.Checkbox("Breedtip", "CurrentStats", "Current breed's base stats")
what.Checkbox("Breedtip", "AllStats", "All breeds' base stats")
what.Checkbox("Breedtip", "CurrentStats25", "Current breed's stats at level 25")
what.Checkbox("Breedtip", "CurrentStats25Rare", "Always assume pet will be Rare at level 25", true)
what.Checkbox("Breedtip", "AllStats25", "All breeds' stats at level 25")
what.Checkbox("Breedtip", "AllStats25Rare", "Always assume pet will be Rare at level 25", true)

---------------------------------------------------------------------------
-- Behaviour
---------------------------------------------------------------------------
-- Child setting -> the setting in the same group that it depends on
local PARENT = {
    HSFUpdateRarity = "HSFUpdate",
    PJTRarity = "PJT",
    CurrentStats25Rare = "CurrentStats25",
    AllStats25Rare = "AllStats25",
}

-- Value a child takes when its parent is ticked (unticking always clears it)
local CHILD_ON_CHECK = {
    HSFUpdate = { "HSFUpdateRarity", true },
    PJT = { "PJTRarity", false },
    CurrentStats25 = { "CurrentStats25Rare", true },
    AllStats25 = { "AllStats25Rare", true },
}

-- Add any settings that older saved data doesn't have yet
local function FillMissingSettings()
    for group, values in pairs(DEFAULTS) do
        if type(values) == "table" then
            BPBID_Options[group] = BPBID_Options[group] or {}
            for key, default in pairs(values) do
                if BPBID_Options[group][key] == nil then
                    BPBID_Options[group][key] = default
                end
            end
        end
    end
end

-- Make every widget match the saved settings
local function Refresh()
    FillMissingSettings()
    UIDropDownMenu_SetText(formatMenu, formats[BPBID_Options.format])
    formatBlurb:SetText(formatTexts[BPBID_Options.format])

    for _, box in ipairs(checkboxes) do
        local settings = BPBID_Options[box.group]
        box:SetChecked(settings[box.key])

        local enabled = true
        if box.group == "Breedtip" or (box.group == "Tooltips" and box.key ~= "Enabled") then
            enabled = BPBID_Options.Tooltips.Enabled
        end
        if PARENT[box.key] then
            enabled = enabled and settings[PARENT[box.key]]
        end
        box:SetEnabled(enabled and true or false)
    end
end

-- Undo font/width changes made to Blizzard tooltips when a name option is off
local function RestoreBlizzardTooltips()
    if (not BPBID_Options.Names.BattleTooltip) and internal.BattleFontSize then
        PetBattlePrimaryUnitTooltip.Name:SetFont(unpack(internal.BattleFontSize, 1, 3))
    end

    if (not BPBID_Options.Names.BPT) and internal.BPTFontSize then
        BattlePetTooltip.Name:SetFont(unpack(internal.BPTFontSize, 1, 3))
    end

    if not BPBID_Options.Names.FBPT then
        local tip = FloatingBattlePetTooltip
        tip:SetWidth(260)
        tip.Name:SetWidth(238)
        tip.BattlePet:SetWidth(238)
        tip.PetType:SetPoint("TOP", tip.Name, "BOTTOM", 0, -5)
        tip.Level:SetWidth(238)
        tip.Delimiter:SetWidth(251)
        tip.JournalClick:SetWidth(238)
    end
end

-- Record a manual change (added in v1.0.8 to help update values added in new versions)
local function MarkChanged()
    BPBID_Options.ManualChange = C_AddOns.GetAddOnMetadata(addonname, "Version")
end

function OnCheckboxClick(box)
    local checked = box:GetChecked() and true or false
    BPBID_Options[box.group][box.key] = checked

    local child = box.group ~= "Tooltips" and CHILD_ON_CHECK[box.key] -- PJT exists in both
    if child then
        BPBID_Options[box.group][child[1]] = checked and child[2]
    end

    -- The master switch resets (on) or clears (off) all tooltip settings
    if box.group == "Tooltips" and box.key == "Enabled" then
        for _, group in ipairs({ "Tooltips", "Breedtip" }) do
            for key, default in pairs(DEFAULTS[group]) do
                BPBID_Options[group][key] = checked and default
            end
        end
        BPBID_Options.Tooltips.Enabled = checked
    end

    RestoreBlizzardTooltips()
    MarkChanged()
    Refresh()
end

local function SetDefaults()
    BPBID_Options = CopyTable(DEFAULTS)
    Refresh()
end

defaultButton:SetScript("OnClick", SetDefaults)

---------------------------------------------------------------------------
-- Dropdown
---------------------------------------------------------------------------
local function FormatMenu_OnClick(self, choice)
    BPBID_Options.format = choice
    MarkChanged()
    Refresh()
end

UIDropDownMenu_Initialize(formatMenu, function()
    for index, label in ipairs(formats) do
        local info = UIDropDownMenu_CreateInfo()
        info.text, info.arg1 = label, index
        info.func = FormatMenu_OnClick
        info.checked = BPBID_Options and BPBID_Options.format == index -- not loaded yet on the first run
        UIDropDownMenu_AddButton(info)
    end
end)
UIDropDownMenu_SetWidth(formatMenu, 148)
UIDropDownMenu_SetButtonWidth(formatMenu, 124)
UIDropDownMenu_JustifyText(formatMenu, "LEFT")

---------------------------------------------------------------------------
-- Register with the Blizzard settings list
---------------------------------------------------------------------------
for _, page in ipairs({ mainPage, breedPage, tooltipPage }) do
    page:SetScript("OnShow", Refresh)
    page.OnRefresh = Refresh
end
mainPage.OnDefault = SetDefaults

local category = Settings.RegisterCanvasLayoutCategory(mainPage, properName, properName)
Settings.RegisterCanvasLayoutSubcategory(category, accessPage, "Access Options")
Settings.RegisterCanvasLayoutSubcategory(category, breedPage, "Breed Options")
Settings.RegisterCanvasLayoutSubcategory(category, tooltipPage, "Tool Tips")
if not (WOW_PROJECT_ID == WOW_PROJECT_MAINLINE) then category.ID = addonname end
Settings.RegisterAddOnCategory(category)

function GetBPBIDOptionsID()
    return category.ID
end