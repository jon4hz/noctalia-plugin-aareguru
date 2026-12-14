--!nonstrict
-- Aare Guru bar widget: the current water temperature, coloured by how warm
-- it is. Click opens the panel.

local A = require("./lib/aareguru.luau")

local state = noctalia.state.get("aare")

local function render()
  local aare = state and state.aare or {}
  local temp = aare.temperature
  local text, color, tooltip = "--°C", "#4A90E2", nil
  if state and state.error then
    text, color, tooltip = "ERR", "error", state.error
  elseif temp ~= nil then
    text, color = `{temp}°C`, A.tempColor(temp)
    tooltip = {
      { aare.location_long or aare.location or "Aare", aare.temperature_text or "" },
    }
  end
  barWidget.setGlyph("ripple")
  barWidget.setText(text)
  barWidget.setColor(color)
  barWidget.setGlyphColor(color)
  barWidget.setTooltip(tooltip)
end

noctalia.state.watch("aare", function(value)
  state = value
  render()
end)

-- The service pushes changes; this only draws the initial state.
function update()
  noctalia.setUpdateInterval(3600000)
  render()
end

function onClick()
  noctalia.togglePanel("jon4hz/aareguru:panel")
end
