--!nonstrict
-- Aare Guru panel: the details behind the bar widget as a few cards, one per
-- enabled section, in the shell's palette.

local A = require("./lib/aareguru.luau")

local state = noctalia.state.get("aare")

local function muted(text, props)
  props = props or {}
  props.text = text
  props.color = "on_surface_variant"
  return ui.label(props)
end

local function card(props, children)
  props.padding = 12
  props.radius = 12
  props.fill = "surface_container/0.5"
  return ui.column(props, children)
end

-- A small titled value: glyph + title, the value, and an optional note.
local function stat(key, glyph, title, value, note, color)
  local children = {
    ui.row({ gap = 6, align = "center" }, {
      ui.glyph({ name = glyph, size = 16, color = "primary" }),
      muted(title),
    }),
    ui.label({ text = value, fontSize = 18, fontWeight = "bold", color = color or "on_surface" }),
  }
  if note then
    table.insert(children, muted(note, { maxLines = 2 }))
  end
  return card({ key = key, gap = 4, flexGrow = 1 }, children)
end

local function header(aare)
  return ui.row({ align = "center", gap = 10 }, {
    ui.glyph({ name = "ripple", size = 22, color = "primary" }),
    ui.column({ gap = 2, flexGrow = 1 }, {
      ui.label({ text = aare.location_long or aare.location or "Aare", fontSize = 16, fontWeight = "bold" }),
      muted(`Z lescht Öpdeited: {state and state.updated or "--"}`, { fontSize = 12 }),
    }),
    ui.button({
      glyph = "external-link",
      variant = "ghost",
      tooltip = "aare.guru",
      onClick = function()
        noctalia.runAsync({ "xdg-open", "https://aare.guru" })
        panel.close()
      end,
    }),
    ui.button({
      glyph = "settings",
      variant = "ghost",
      tooltip = "Iistellige",
      onClick = function()
        noctalia.openSettings()
      end,
    }),
  })
end

local function temperatureCard(aare)
  local temp = aare.temperature
  local outlook = `I 2 Stung: {A.degrees(aare.forecast2h)}`
  if aare.forecast2h_text then
    outlook ..= ` · {aare.forecast2h_text}`
  end
  return card({ key = "temperature", gap = 4 }, {
    ui.row({ align = "center", gap = 14 }, {
      ui.label({
        text = A.degrees(temp),
        fontSize = 40,
        fontWeight = "bold",
        color = temp ~= nil and A.tempColor(temp) or "outline_variant",
      }),
      ui.column({ gap = 2, flexGrow = 1 }, {
        muted("Wassertemperatur"),
        ui.label({ text = aare.temperature_text or "--", fontWeight = "medium", maxLines = 2 }),
      }),
    }),
    muted(outlook, { maxLines = 2 }),
  })
end

local function forecastRow(name, part)
  part = part or {}
  local children = {
    ui.glyph({ name = A.weatherGlyph(part.symt), size = 18, color = "primary" }),
    ui.label({ text = name, width = 52 }),
    muted(part.syt or "--", { flexGrow = 1 }),
  }
  if part.rrisk and part.rrisk > 0 then
    table.insert(children, ui.glyph({ name = "umbrella", size = 14, color = "on_surface_variant" }))
    table.insert(children, muted(`{part.rrisk}%`))
  end
  table.insert(children, ui.label({ text = A.degrees(part.tt), fontWeight = "bold", width = 44, textAlign = "end" }))
  return ui.row({ key = name, align = "center", gap = 8 }, children)
end

local function weatherCard(weather)
  local today = weather.today or {}
  return card({ key = "weather", gap = 8 }, {
    ui.row({ align = "center", gap = 6 }, {
      ui.glyph({ name = "temperature", size = 16, color = "primary" }),
      muted("Lufttemp", { flexGrow = 1 }),
      ui.label({ text = A.degrees(weather.current and weather.current.tt), fontWeight = "bold" }),
    }),
    ui.separator({}),
    forecastRow("Morge", today.v),
    forecastRow("Nami", today.n),
    forecastRow("Abe", today.a),
  })
end

local function render()
  local data = state or {}
  local aare = data.aare or {}
  local children = { header(aare) }

  if data.error then
    table.insert(children, card({ key = "error" }, {
      ui.row({ align = "center", gap = 8 }, {
        ui.glyph({ name = "alert-triangle", size = 18, color = "error" }),
        ui.label({ text = data.error, color = "error", flexGrow = 1 }),
      }),
    }))
  end
  if noctalia.getConfig("show_temperature_section") then
    table.insert(children, temperatureCard(aare))
  end

  local stats = {}
  if noctalia.getConfig("show_flow_section") then
    local flow = aare.flow ~= nil and `{aare.flow} m³/s` or "--"
    table.insert(stats, stat("flow", "droplet", "Wassermängi", flow, aare.flow_text))
  end
  if noctalia.getConfig("show_schwimmkanal_section") then
    local value, color = "--", nil
    if data.bueber then
      local open = data.bueber.state_open_flag
      value, color = open and "Offe" or "Zue", open and "primary" or "error"
    end
    table.insert(stats, stat("schwimmkanal", "swimming", "Schwimmkanal", value, nil, color))
  end
  if #stats > 0 then
    table.insert(children, ui.row({ gap = 10 }, stats))
  end

  if noctalia.getConfig("show_weather_section") then
    table.insert(children, weatherCard(data.weather or {}))
  end
  panel.render(ui.column({ gap = 10 }, children))
end

noctalia.state.watch("aare", function(value)
  state = value
  render()
end)

function onOpen(_context)
  state = noctalia.state.get("aare")
  render()
end
