-- The mod's settings, on the "Grouped Sort" page of the settings menu's "Andy's Mods" tab:
-- whether the hand is grouped, and whether seals split the groups before enhancements do. The
-- hand's Chips/Seals button (in grouped_sort.lua) saves its mode here too.

do
  local SETTINGS_FILE = "config/grouped-sort.jkr"

  local function load_settings()
    local ok, saved = pcall(function()
      local file = love.filesystem.read(SETTINGS_FILE)
      return file and STR_UNPACK(file)
    end)
    local settings = ok and type(saved) == "table" and saved or {}
    if type(settings.enabled) ~= "boolean" then settings.enabled = true end
    if type(settings.seals_first) ~= "boolean" then settings.seals_first = false end
    if type(settings.chips_first) ~= "boolean" then settings.chips_first = false end
    return settings
  end

  function GroupedSort.save_settings()
    if not love.filesystem.getInfo("config") then love.filesystem.createDirectory("config") end
    love.filesystem.write(SETTINGS_FILE, STR_PACK(GroupedSort.settings))
  end

  GroupedSort.settings = load_settings()

  local function changed()
    GroupedSort.save_settings()
    GroupedSort.resort()
  end

  local function note(text)
    return {
      n = G.UIT.R,
      config = { align = "cm", padding = 0.05 },
      nodes = { { n = G.UIT.T, config = { text = text, scale = 0.32, colour = G.C.UI.TEXT_INACTIVE } } },
    }
  end

  local function settings_tab_contents()
    return { n = G.UIT.ROOT, config = { align = "cm", padding = 0.05, colour = G.C.CLEAR }, nodes = {
      create_toggle({
        label = "Group the same cards",
        ref_table = GroupedSort.settings,
        ref_value = "enabled",
        callback = changed,
      }),
      note("Cards with the same rank and suit sit together by enhancement, seal and edition."),
      create_toggle({
        label = "Seals before enhancements",
        ref_table = GroupedSort.settings,
        ref_value = "seals_first",
        callback = changed,
      }),
      note("Off: Steel cards together, split by seal. On: Red Seals together, split by enhancement."),
    } }
  end

  -- lovely.toml adds the page to the "Andy's Mods" tab of the game's settings menu (see
  -- andys_mods.lua).
  function GroupedSort.add_settings_tab(tabs)
    AndysMods.add_page(tabs, { key = "grouped_sort", label = "Grouped Sort", contents = settings_tab_contents })
  end
end
