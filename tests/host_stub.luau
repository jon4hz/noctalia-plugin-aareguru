-- A fake Noctalia host for tests/run.sh: a controllable clock, one canned HTTP
-- response and the shared state store.

local realOs = os
local host = {
  now = realOs.time(),
  config = { city = "bern", update_interval = 15 },
  requests = {},
  response = { status = 200, body = {} },
  state = {},
}

-- Shadows the global for the service bundled below.
local os = {
  time = function()
    return host.now
  end,
  date = function(format)
    return realOs.date(format, host.now)
  end,
}

noctalia = {
  setUpdateInterval = function() end,
  getConfig = function(key)
    return host.config[key]
  end,
  http = function(req, cb)
    table.insert(host.requests, req.url)
    cb(host.response)
    return true
  end,
  -- Bodies stay tables, so "JSON" decoding is the identity.
  json = {
    decode = function(value)
      return value
    end,
  },
  string = { urlEncode = tostring },
  state = {
    set = function(key, value)
      host.state[key] = value
    end,
  },
}
