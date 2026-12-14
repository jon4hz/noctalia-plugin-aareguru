-- Scenarios for lib/aareguru.luau and service.luau, appended to both by
-- tests/run.sh so `A`, `host` and the service callbacks are in scope.

local function eq(actual, expected, what)
  if actual ~= expected then
    error(`{what}: expected {tostring(expected)}, got {tostring(actual)}`, 2)
  end
end

---- library

eq(A.tempColor(7.8), "#1565C0", "freezing colour")
eq(A.tempColor(17.9), "#4CAF50", "cool colour")
eq(A.tempColor(24), "#D32F2F", "very hot colour")
eq(A.degrees(7.8), "7.8°", "degrees")
eq(A.degrees(0), "0°", "zero degrees is a value")
eq(A.degrees(nil), "--", "missing degrees")
eq(A.weatherGlyph(6), "cloud-rain", "heavy rain glyph")
eq(A.weatherGlyph(1), "sun", "sunny glyph")
eq(A.weatherGlyph(nil), "cloud-sun", "unknown weather falls back")

---- service: first fetch at load

local body = {
  aare = {
    temperature = 7.8,
    temperature_text = "Iglu boue bringts meh",
    forecast2h = 7.9,
    forecast2h_text = "Blibt öpe glich",
    flow = 92,
    flow_text = "nid viu",
    location = "Bärn",
    location_long = "Bern, Schönau",
    temperature_scale = { "dropped" },
  },
  bueber = { state_open_flag = false, source = "badmeister" },
  weather = {
    current = { tt = 3.1 },
    today = { v = { syt = "bewöukt", symt = 3, tt = 1, rrisk = 30 } },
    forecast = { "dropped" },
  },
}

eq(#host.requests, 1, "fetches when the service loads")
eq(host.state.aare.error, "API Error: 200", "an empty body is an error")

host.response = { status = 200, body = body }
host.now += 59
update()
eq(#host.requests, 1, "no retry before a minute has passed")
host.now += 1
update()
eq(#host.requests, 2, "retries a minute after a failure")
eq(host.requests[2], "https://aareguru.existenz.ch/v2018/current?city=bern&app=noctalia-plugin-aareguru&version=0.1.0", "request url")

local state = host.state.aare
eq(state.error, nil, "no error after a good response")
eq(state.aare.temperature, 7.8, "temperature is published")
eq(state.aare.temperature_scale, nil, "unused fields are dropped")
eq(state.weather.forecast, nil, "unused weather fields are dropped")
eq(state.bueber.state_open_flag, false, "schwimmkanal state is published")

---- service: schedule and settings

host.now += 14 * 60
update()
eq(#host.requests, 2, "waits for the update interval")
host.now += 60
update()
eq(#host.requests, 3, "fetches again after the interval")

host.config.city = "thun"
onConfigChanged()
eq(string.find(host.requests[4], "city=thun", 1, true) ~= nil, true, "a settings change refetches the new city")

host.response = { status = 0, body = "" }
onIpc("refresh")
eq(host.state.aare.error, "Network error", "network failures are reported")

print("ok")
