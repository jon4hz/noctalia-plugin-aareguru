--!nonstrict
-- Pure helpers shared by the widget and the panel. No host calls, so
-- tests/run.sh can run this file under a plain Luau interpreter.

local M = {}

-- Colour of the water temperature, from freezing blue to very hot red.
function M.tempColor(temp)
  if temp < 8 then
    return "#1565C0"
  elseif temp < 12 then
    return "#2196F3"
  elseif temp < 18 then
    return "#4CAF50"
  elseif temp < 22 then
    return "#FF9800"
  elseif temp < 24 then
    return "#F44336"
  end
  return "#D32F2F"
end

-- "7.8°", or "--" while there is no value.
function M.degrees(value)
  return value ~= nil and `{value}°` or "--"
end

-- MeteoTest icon set values to glyph names.
local WEATHER = {
  [1] = "sun", -- sunny
  [2] = "cloud-sun", -- mostly sunny
  [3] = "cloud", -- cloudy
  [4] = "cloud", -- heavily cloudy
  [5] = "cloud-storm", -- thunderstorm (heat)
  [6] = "cloud-rain", -- heavy rain
  [7] = "snowflake", -- snowfall
  [8] = "mist", -- fog
  [9] = "cloud-snow", -- sleet
  [10] = "cloud-snow", -- sleet
  [11] = "cloud-rain", -- light rain
  [12] = "cloud-snow", -- snow shower
  [13] = "cloud-storm", -- thunderstorm
  [14] = "cloud-fog", -- low stratus
  [15] = "cloud-snow", -- sleet shower
}

function M.weatherGlyph(symt)
  return WEATHER[symt] or "cloud-sun"
end

return M
