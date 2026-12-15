-- Showcase.app controller (Kahlua Lua 5.5)

local interactions = 0
local current_page = 0
local pages = { "page-controls", "page-inputs", "page-typography", "page-icons" }
local nav_ids = { "nav-controls", "nav-inputs", "nav-typography", "nav-icons" }
local section_names = { "Controls", "Inputs", "Layout", "Icons" }
local densities = { "Compact", "Comfortable", "Spacious" }

local all_cards = {
    "card-buttons",
    "card-toggles",
    "card-range",
    "card-dialogs",
    "card-materials",
    "card-text-inputs",
    "card-navigation",
    "card-feedback",
    "card-placeholder",
    "card-typography",
    "card-vector",
    "card-cursors",
    "card-icon-pack"
}

local section_keywords = {
    { page = 0, keywords = "controls widget widgets" },
    { page = 1, keywords = "inputs input navigation feedback" },
    { page = 2, keywords = "layout typography type" },
    { page = 3, keywords = "icons icon" }
}

local card_catalog = {
    { id = "card-buttons",     page = 0, keywords = "button buttons flat suggested destructive disabled linked align save back icon-btn" },
    { id = "card-toggles",     page = 0, keywords = "switch toggle toggles checkbox check radio selection retina disabled" },
    { id = "card-range",       page = 0, keywords = "slider range progress indeterminate spin spinner toast popover feedback" },
    { id = "card-dialogs",     page = 0, keywords = "dialog dialogs menu menus context chooser file clipboard copy paste" },
    { id = "card-materials",   page = 0, keywords = "material surface view well backdrop filter blur saturate glass frosted translucent window" },
    { id = "card-text-inputs", page = 1, keywords = "text entry entries field search validation mode segmented density compact spacious" },
    { id = "card-navigation",  page = 1, keywords = "tab tabs tabbar list listbox selectable row navigation overview details activity" },
    { id = "card-feedback",    page = 1, keywords = "infobar info success warning error badge badges keycap shortcut keyboard" },
    { id = "card-placeholder", page = 1, keywords = "placeholder empty state blank zero" },
    { id = "card-typography",  page = 2, keywords = "font inter mono monospace title caption badge code glyf accent heading body hig spacing" },
    { id = "card-vector",      page = 3, keywords = "vex vector artwork linear svg" },
    { id = "card-cursors",     page = 3, keywords = "cursor cursors animated progress wait pointer text grab grabbing crosshair zoom help not-allowed" },
    { id = "card-icon-pack",   page = 3, keywords = "pack vpk symbolic grid folder terminal files settings network" }
}

local function trim_lower(s)
    if s == nil then
        return ""
    end
    local n = string.len(s)
    local a = 1
    while a <= n and string.sub(s, a, a) == " " do
        a = a + 1
    end
    local b = n
    while b >= a and string.sub(s, b, b) == " " do
        b = b - 1
    end
    if a > b then
        return ""
    end
    return string.lower(string.sub(s, a, b))
end

local function show_all_cards()
    for i = 1, #all_cards do
        ui_remove_class(all_cards[i], "hidden")
    end
end

local function record_event(msg)
    interactions = interactions + 1
    ui_set_text("status-event", msg)
    ui_set_text("status-count", tostring(interactions) .. " interactions")
end

local function select_page(idx)
    local page = pages[idx + 1]
    if page == nil then
        return
    end
    current_page = idx
    ui_set_active("main-stack", page)
    ui_set_value("section-tabs", idx)
    for i = 1, 4 do
        ui_set_checked(nav_ids[i], (i - 1) == idx)
    end
end

function on_back_demo()
    show_all_cards()
    local prev = (current_page + 3) % 4
    select_page(prev)
    record_event("Back -> " .. (section_names[prev + 1] or tostring(prev + 1)))
end

function on_back_card()
    record_event("Back button specimen")
    ui_show_toast("Navigated back to Settings")
end

function on_tab_change(idx)
    show_all_cards()
    select_page(idx)
    record_event("Tab: " .. (section_names[idx + 1] or tostring(idx + 1)))
end

function on_nav_controls()
    show_all_cards()
    select_page(0)
    record_event("Page: Controls")
end

function on_nav_inputs()
    show_all_cards()
    select_page(1)
    record_event("Page: Inputs")
end

function on_nav_typography()
    show_all_cards()
    select_page(2)
    record_event("Page: Layout")
end

function on_nav_icons()
    show_all_cards()
    select_page(3)
    record_event("Page: Icons")
end

function on_search(text)
    local q = trim_lower(text)
    if q == "" then
        show_all_cards()
        record_event("Filter cleared")
        return
    end

    -- 1. Direct section-name match jumps to that section with all its cards visible
    for i = 1, #section_keywords do
        if string.find(section_keywords[i].keywords, q, 1, true) ~= nil then
            local target_page = section_keywords[i].page
            show_all_cards()
            select_page(target_page)
            record_event("Filter: " .. section_names[target_page + 1])
            return
        end
    end

    -- 2. Widget/card keyword match filters matching cards and jumps to first matching section
    local first_page = nil
    for i = 1, #card_catalog do
        local c = card_catalog[i]
        if string.find(c.keywords, q, 1, true) ~= nil then
            ui_remove_class(c.id, "hidden")
            if first_page == nil then
                first_page = c.page
            end
        else
            ui_add_class(c.id, "hidden")
        end
    end

    if first_page ~= nil then
        select_page(first_page)
        record_event("Filter: " .. text .. " (" .. section_names[first_page + 1] .. ")")
    else
        show_all_cards()
        record_event("No match: " .. text)
    end
end

function on_show_toast(id)
    record_event("Toast shown")
    if id == "btn-toast-hdr" then
        ui_show_toast("Notification shown at top right", { placement = "top-end", offset = { 0, 52 }, duration_ms = 2500 })
    else
        ui_show_toast("Sample notification")
    end
end

function on_btn_standard()
    record_event("Standard button")
end

function on_btn_flat()
    record_event("Flat button")
end

function on_btn_suggested()
    record_event("Suggested action")
    ui_show_toast("Suggested primary action triggered")
end

function on_btn_destructive()
    record_event("Destructive action")
    ui_show_toast("Destructive action requires confirmation")
end

function on_btn_icon_only()
    record_event("Icon-only button")
    ui_show_toast("Starred specimen")
end

function on_btn_save()
    record_event("Saved copy")
    ui_show_toast("Copy saved cleanly")
end

local function set_align(which)
    ui_set_checked("btn-align-left", which == "Left")
    ui_set_checked("btn-align-center", which == "Center")
    ui_set_checked("btn-align-right", which == "Right")
    ui_set_text("align-status", "Aligned: " .. which)
    record_event("Align " .. which)
end

function on_align_left()
    set_align("Left")
end

function on_align_center()
    set_align("Center")
end

function on_align_right()
    set_align("Right")
end

function on_switch_toggle(checked)
    if checked then
        ui_set_text("switch-status", "ON")
        ui_remove_class("switch-status", "neutral")
        ui_add_class("switch-status", "success")
        record_event("Switch ON")
    else
        ui_set_text("switch-status", "OFF")
        ui_remove_class("switch-status", "success")
        ui_add_class("switch-status", "neutral")
        record_event("Switch OFF")
    end
end

local check_labels = {
    ["chk-a"] = "Retina scaling",
    ["chk-b"] = "Mixed selection",
    ["chk-c"] = "Layout guides"
}

local radio_labels = {
    ["rad-1"] = "Balanced",
    ["rad-2"] = "High performance",
    ["rad-3"] = "Power saver"
}

local _showcase_live_toasts = true
local _showcase_density = 1
local _showcase_layout_guides = false
local _pref_toasts = nil
local _pref_density = nil
local _pref_guides = nil

function on_check_toggle(checked, id)
    local on = (checked == true)
    if id == "chk-c" then
        _showcase_layout_guides = on
        if _pref_guides then _pref_guides.value = on end
    end
    local state = on and "checked" or "unchecked"
    record_event((check_labels[id] or id) .. ": " .. state)
end

function on_radio_toggle(checked, id)
    record_event("Mode: " .. (radio_labels[id] or id))
end

function on_slider_change(val)
    ui_set_text("slider-readout", tostring(val) .. "%")
    ui_set_value("demo-progress", val * 10)
    record_event("Slider " .. tostring(val) .. "%")
end

function on_spin_change(val)
    record_event("Spin " .. tostring(val))
end

function on_demo_popover()
    if ui_is_popover_open ~= nil and ui_is_popover_open() then
        ui_hide_popover()
        record_event("Closed Popover")
    else
        ui_show_popover("demo-popover", "btn-popover-demo", { placement = "top-end", offset = { 0, 6 } })
        record_event("Opened Popover")
    end
end

function on_close_popover()
    if ui_hide_popover ~= nil then
        ui_hide_popover()
    end
    record_event("Dismissed Popover")
end

function on_text_input(text)
    if text == "" then
        ui_set_text("text-echo", "Live value: (empty)")
    else
        ui_set_text("text-echo", "Live value: " .. text)
    end
    record_event("Typing...")
end

function on_text_submit(text)
    record_event("Submitted text")
    ui_show_toast("Submitted: " .. text)
end

function on_density_change(idx)
    if idx == nil or idx < 0 or idx > 2 then idx = 1 end
    _showcase_density = idx
    if _pref_density then _pref_density.value = idx end
    local name = densities[idx + 1] or "Comfortable"
    ui_set_text("density-label", "Layout density: " .. name)
    record_event("Density: " .. name)
end

local function select_demo_tab(active_id, label)
    local tabs = { "tab-overview", "tab-details", "tab-activity" }
    for i = 1, #tabs do
        if tabs[i] == active_id then
            ui_add_class(tabs[i], "active")
        else
            ui_remove_class(tabs[i], "active")
        end
    end
    ui_set_text("tab-bar-status", "Active tab: " .. label)
    record_event("TabBar: " .. label)
end

function on_tab_overview()
    select_demo_tab("tab-overview", "Overview")
end

function on_tab_details()
    select_demo_tab("tab-details", "Details")
end

function on_tab_activity()
    select_demo_tab("tab-activity", "Activity")
end

function on_list_item_1()
    ui_set_checked("list-item-1", true)
    ui_set_checked("list-item-2", false)
    record_event("List: Selected row")
end

function on_list_item_2()
    ui_set_checked("list-item-1", false)
    ui_set_checked("list-item-2", true)
    record_event("List: Standard row")
end

function on_demo_menu(nid, x, y)
    record_event("Opened Context Menu")
    ui_show_menu({
        anchor = (x ~= nil and y ~= nil) and { x = x, y = y } or "cursor",
        placement = "bottom-start",
        offset = { 2, 2 },
        flip = true,
        shift = true,
        items = {
            { id = "open", label = "Open File...", icon = "document-open-symbolic", accel = "Ctrl+O" },
            { id = "copy", label = "Copy Sample Text", icon = "edit-copy-symbolic", accel = "Ctrl+C" },
            { separator = true },
            { id = "disabled", label = "Unavailable Action", disabled = true },
            { id = "reset", label = "Reset Counter", icon = "window-close-symbolic", accel = "Del", destructive = true }
        },
        on_select = "on_menu_choice"
    })
end

function on_menu_choice(id)
    if id == "open" then
        on_demo_chooser()
    elseif id == "copy" then
        on_demo_copy()
    elseif id == "reset" then
        on_demo_dialog()
    else
        ui_set_text("dialog-status", "Menu selected: " .. tostring(id))
        record_event("Menu: " .. tostring(id))
    end
end

function on_demo_dialog()
    record_event("Opened dialog")
    ui_show_dialog({
        title = "Reset Showcase Counter?",
        body = "This will reset the interaction counter back to zero.",
        icon = "dialog-warning-symbolic",
        cancel_label = "Cancel",
        confirm_label = "Reset Counter",
        destructive = true,
        on_confirm = "on_dialog_confirmed"
    })
end

function on_dialog_confirmed()
    interactions = 0
    ui_set_text("status-event", "Counter reset")
    ui_set_text("status-count", "0 interactions")
    ui_set_text("dialog-status", "Confirmed: counter reset to 0")
    ui_show_toast("Interaction counter reset")
end

function on_demo_chooser()
    record_event("Opened File Chooser")
    ui_show_file_chooser("open", "/", "notes.txt", "on_file_chosen")
end

function on_file_chosen(path)
    if path ~= nil then
        ui_set_text("dialog-status", "Chosen file: " .. tostring(path))
        record_event("File: " .. tostring(path))
        ui_show_toast("Selected: " .. tostring(path))
    else
        ui_set_text("dialog-status", "File chooser cancelled")
        record_event("Chooser cancelled")
    end
end

function on_demo_copy()
    ui_clipboard_copy("Hello from Milotic Showcase!")
    ui_set_text("dialog-status", "Copied sample text to clipboard")
    record_event("Clipboard Copy")
    ui_show_toast("Copied to system clipboard", { anchor = "btn-demo-copy", placement = "top", offset = { 0, 8 }, duration_ms = 2000 })
end

function on_demo_paste()
    ui_clipboard_paste()
    record_event("Clipboard Paste")
end

function on_clipboard_data(text)
    if text == nil or text == "" then
        ui_set_text("dialog-status", "Clipboard is empty")
    else
        ui_set_text("dialog-status", "Clipboard: " .. tostring(text))
        ui_show_toast("Pasted: " .. tostring(text))
    end
end

function on_open_glass_window()
    record_event("Opened Glass Window")
    if not (app and app.new_window) then
        ui_show_toast("Multi-window preview unavailable")
        return
    end
    local uiml = '<window id="glass_win" title="Frosted Glass Preview" width="440" height="270" min-width="300" min-height="200">'
        .. '<header-bar title="Frosted Glass Preview" />'
        .. '<overlay><box class="col glass-body">'
        .. '<box class="col glass glass-card">'
        .. '<label class="glass-title">Opt-In Flat Vibrant Glass</label>'
        .. '<label class="glass-copy">This secondary window opts into backdrop-filter: blur(22pt) saturate(128%) brightness(96%) with a flat .glass card while Showcase keeps default matte chrome.</label>'
        .. '<box class="row tight"><label class="badge">blur(22pt) saturate(128%)</label><label class="badge success">Flat .glass</label></box>'
        .. '</box>'
        .. '</box></overlay></window>'
    local css = "window { backdrop-filter: blur(22pt) saturate(128%) brightness(96%); background: @glass-bg; }\n"
        .. "header-bar { background: @glass-bg; color: @text-primary; border-bottom: 1pt @glass-border; }\n"
        .. ".glass-body { padding: 16pt; gap: 10pt; grow: 1; }\n"
        .. ".glass-card { padding: 14pt; gap: 8pt; }\n"
        .. ".glass-title { font-size: 15pt; font-weight: semibold; color: @text-primary; }\n"
        .. ".glass-copy { font-size: 13pt; color: @text-secondary; text-overflow: wrap; }\n"
    local w = app:new_window({
        title = "Frosted Glass Preview",
        uiml = uiml,
        css = css,
        width = 440,
        height = 270,
    })
    if w and _showcase_live_toasts then
        w:toast("Opt-in frosted glass window opened")
    end
end

-- ---- macOS Global Menu Bar & Same-Process Multi-Window Showcase ----

local _showcase_note_count = 0

local function set_live_toasts(enabled)
    _showcase_live_toasts = (enabled == true)
    if _pref_toasts then _pref_toasts.value = _showcase_live_toasts end
    if app and app.menu_set then
        app:menu_set("demo.toasts", { checked = _showcase_live_toasts })
    end
end

local function apply_density_from_prefs(idx)
    if idx == nil or idx < 0 or idx > 2 then idx = 1 end
    _showcase_density = idx
    if _pref_density then _pref_density.value = idx end
    local name = densities[idx + 1] or "Comfortable"
    local mw = (app and app.window) and app:window(1) or nil
    if mw then
        mw:get("density-mode"):value(idx)
        mw:get("density-label"):text("Layout density: " .. name)
        interactions = interactions + 1
        mw:get("status-event"):text("Density: " .. name)
        mw:get("status-count"):text(tostring(interactions) .. " interactions")
    else
        on_density_change(idx)
    end
end

local function apply_layout_guides_from_prefs(checked)
    local on = (checked == true)
    _showcase_layout_guides = on
    if _pref_guides then _pref_guides.value = on end
    local state = on and "checked" or "unchecked"
    local mw = (app and app.window) and app:window(1) or nil
    if mw then
        mw:get("chk-c"):checked(on)
        interactions = interactions + 1
        mw:get("status-event"):text("Layout guides: " .. state)
        mw:get("status-count"):text(tostring(interactions) .. " interactions")
    else
        ui_set_checked("chk-c", on)
        record_event("Layout guides: " .. state)
    end
end

local function jump_showcase_page(idx)
    local page = pages[idx + 1]
    if page == nil then return end
    current_page = idx
    local mw = (app and app.window) and app:window(1) or nil
    if mw then
        for i = 1, #all_cards do
            mw:get(all_cards[i]):remove_class("hidden")
        end
        mw:get("main-stack"):active(page)
        mw:get("section-tabs"):value(idx)
        for i = 1, 4 do
            mw:get(nav_ids[i]):checked((i - 1) == idx)
        end
        interactions = interactions + 1
        mw:get("status-event"):text("Page: " .. (section_names[idx + 1] or tostring(idx + 1)))
        mw:get("status-count"):text(tostring(interactions) .. " interactions")
    else
        show_all_cards()
        select_page(idx)
        record_event("Page: " .. (section_names[idx + 1] or tostring(idx + 1)))
    end
end

local function focus_showcase_search()
    local mw = (app and app.window) and app:window(1) or nil
    if mw then
        mw:get("search-box"):focus()
    else
        ui_focus("search-box")
    end
end

local function open_showcase_note_window()
    _showcase_note_count = _showcase_note_count + 1
    local n = _showcase_note_count
    local uiml = '<window id="note_win" title="Showcase Note #' .. tostring(n) .. '" width="420" height="280" min-width="300" min-height="200">'
        .. '<header-bar title="Showcase Note #' .. tostring(n) .. '" />'
        .. '<overlay><box class="col note-body">'
        .. '<label class="title-3">Same-Process Multi-Window #' .. tostring(n) .. '</label>'
        .. '<label class="dim-label wrap-text">This independent OS window runs inside Showcase.app with full move, resize, focus, clipboard, and global menu support.</label>'
        .. '<text-field id="note_input" placeholder="Try Edit -> Cut / Copy / Paste here..." />'
        .. '<label id="note_status" class="dim-label">Open windows in process: ' .. tostring(#app:windows() + 1) .. '</label>'
        .. '</box></overlay></window>'
    local w = app:new_window({
        title = "Showcase Note #" .. tostring(n),
        uiml = uiml,
        css = ".note-body { padding: 16pt; gap: 10pt; grow: 1; }\n",
        width = 420,
        height = 280,
    })
    if w and _showcase_live_toasts then
        w:toast("Opened Note #" .. tostring(n))
    end
end

if app and app.menu then
    _pref_toasts = {
        section = "Behavior",
        key = "live_toasts",
        label = "Show Action Toasts",
        description = "Display confirmation toasts when opening demo windows or running menu actions",
        type = "switch",
        value = _showcase_live_toasts,
        on_change = function(v)
            set_live_toasts(v)
        end,
    }
    _pref_density = {
        section = "Layout",
        key = "density",
        label = "Layout Density",
        description = "Live-synced with the Inputs section density control",
        type = "choice",
        options = { "Compact", "Comfortable", "Spacious" },
        value = _showcase_density,
        on_change = function(idx)
            apply_density_from_prefs(idx)
        end,
    }
    _pref_guides = {
        key = "layout_guides",
        label = "Show Layout Guides",
        description = "Live-synced with the Controls section layout guides checkbox",
        type = "switch",
        value = _showcase_layout_guides,
        on_change = function(v)
            apply_layout_guides_from_prefs(v)
        end,
    }

    app:menu({
        preferences = {
            title = "Showcase Preferences",
            width = 480,
            height = 380,
            items = {
                _pref_toasts,
                _pref_density,
                _pref_guides,
            },
        },
        help = {
            title = "Showcase Help",
            sections = {
                { heading = "Multi-Window Support", body = "Use File -> New Window (Ctrl+N) or Demo -> Open Note Window (Ctrl+Shift+N) to create independent OS windows inside the same Milotic process." },
                { heading = "Global Menu Bar & Preferences", body = "Use the top bar menus to open Preferences (Ctrl+,), jump between widget sections (Ctrl+1..4), filter widgets (Ctrl+F), or toggle live menu checkmarks." },
            },
        },
        standard = {
            new_window = open_showcase_note_window,
            edit = {
                find = {
                    label = "Find...",
                    shortcut = "Ctrl+F",
                    on_action = focus_showcase_search,
                },
            },
            view = {
                refresh = function()
                    if _showcase_live_toasts then app:toast("Showcase refreshed") end
                end,
            },
        },
        menus = {
            {
                id = "demo",
                title = "Demo",
                items = {
                    { id = "note", label = "Open Note Window", shortcut = "Ctrl+Shift+N", on_action = open_showcase_note_window },
                    { id = "glass", label = "Preview Glass Window", on_action = on_open_glass_window },
                    { separator = true },
                    { id = "sec_controls", label = "Controls",      shortcut = "Ctrl+1", on_action = function() jump_showcase_page(0) end },
                    { id = "sec_inputs",   label = "Inputs",        shortcut = "Ctrl+2", on_action = function() jump_showcase_page(1) end },
                    { id = "sec_layout",   label = "Layout & Type", shortcut = "Ctrl+3", on_action = function() jump_showcase_page(2) end },
                    { id = "sec_icons",    label = "Icons & VEX",   shortcut = "Ctrl+4", on_action = function() jump_showcase_page(3) end },
                    { separator = true },
                    {
                        id = "toasts",
                        label = "Show Action Toasts",
                        checked = true,
                        on_action = function()
                            set_live_toasts(not _showcase_live_toasts)
                        end,
                    },
                    {
                        id = "reset_counter",
                        label = "Reset Interaction Counter",
                        destructive = true,
                        on_action = function()
                            local mw = (app and app.window) and app:window(1) or nil
                            if mw then
                                mw:dialog({
                                    title = "Reset Showcase Counter?",
                                    body = "This will reset the interaction counter back to zero.",
                                    icon = "dialog-warning-symbolic",
                                    cancel_label = "Cancel",
                                    confirm_label = "Reset Counter",
                                    destructive = true,
                                    on_confirm = "on_dialog_confirmed",
                                })
                            else
                                on_demo_dialog()
                            end
                        end,
                    },
                },
            },
        },
    })
end
