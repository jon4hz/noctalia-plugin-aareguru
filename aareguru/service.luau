--!nonstrict
-- Aare Guru service - the headless [[service]] entry. It polls the aare.guru
-- API and publishes the fields the widget and the panel show as the `aare`
-- state key:
--
--   { aare, bueber, weather = { current, today }, updated }   or   { error }
--
-- IPC: noctalia msg plugin jon4hz/aareguru:service all refresh

local API = "https://aareguru.existenz.ch/v2018/current"
local RETRY_SECONDS = 60

local nextFetch = 0

noctalia.setUpdateInterval(30000)

local function fetch()
  local now = os.time()
  nextFetch = now + noctalia.getConfig("update_interval") * 60
  local city = noctalia.string.urlEncode(noctalia.getConfig("city"))
  -- The API asks clients to identify themselves with app and version.
  local url = `{API}?city={city}&app=noctalia-plugin-aareguru&version=0.1.0`
  local accepted = noctalia.http({ url = url }, function(res)
    local data = res.status == 200 and noctalia.json.decode(res.body)
    if type(data) ~= "table" or type(data.aare) ~= "table" then
      -- Do not wait a whole interval after a failure, e.g. right after resume.
      nextFetch = os.time() + RETRY_SECONDS
      noctalia.state.set("aare", { error = res.status == 0 and "Network error" or `API Error: {res.status}` })
      return
    end
    local aare, weather = data.aare, data.weather or {}
    noctalia.state.set("aare", {
      aare = {
        temperature = aare.temperature,
        temperature_text = aare.temperature_text,
        forecast2h = aare.forecast2h,
        forecast2h_text = aare.forecast2h_text,
        flow = aare.flow,
        flow_text = aare.flow_text,
        location = aare.location,
        location_long = aare.location_long,
      },
      bueber = data.bueber and { state_open_flag = data.bueber.state_open_flag },
      weather = { current = weather.current, today = weather.today },
      updated = os.date("%H:%M:%S"),
    })
  end)
  if not accepted then
    nextFetch = now + RETRY_SECONDS
  end
end

function update()
  if os.time() >= nextFetch then
    fetch()
  end
end

-- Defined so a settings change refetches (new city or interval) instead of
-- restarting the service.
function onConfigChanged()
  fetch()
end

function onResume()
  nextFetch = 0
end

function onIpc(event)
  if event == "refresh" then
    fetch()
  end
end

fetch()
