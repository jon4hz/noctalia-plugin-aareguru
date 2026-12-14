# noctalia-plugin-aareguru

Water temperature and flow of the Aare from [aare.guru](https://aare.guru) for
the [Noctalia](https://noctalia.dev) shell (v5), ported from
[gnome-shell-extension-aareguru](https://github.com/jon4hz/gnome-shell-extension-aareguru).

## Features

- **Bar widget**: the current water temperature, coloured by how warm it is
- **Panel**: click the widget for
  - water temperature and the 2 hour forecast, with aare.guru's comments
  - water flow
  - Schwimmkanal status
  - air temperature and today's weather forecast
  - location and the time of the last update
- Choose the measurement station, the update interval and which sections to show

## Requirements

- Noctalia with plugin API 42 or newer
- `xdg-open` (for the link to aare.guru)

## Installation

```sh
noctalia msg plugins source add jon4hz-aareguru git https://github.com/jon4hz/noctalia-plugin-aareguru
noctalia msg plugins enable jon4hz/aareguru
```

For development, add the checkout as a path source instead:

```sh
noctalia msg plugins source add aareguru-dev path ~/path/to/noctalia-plugin-aareguru
```

Enabling the plugin does not put anything on the bar. Add the **Aare Guru**
widget from the bar settings, or in `config.toml`:

```toml
[widget.aareguru]
type = "jon4hz/aareguru:widget"

[bar.default]
end = ["aareguru"]
```

## Configuration

Open **Settings → Plugins → Aare Guru** (the gear on the plugin's row).

| Setting | Default | |
| --- | --- | --- |
| City | Bern | Any station of the aare.guru API |
| Update interval | 15 minutes | 1 to 300 |
| Water temperature, Water flow, Schwimmkanal, Weather | on | Sections shown in the panel |

## Commands

```sh
noctalia msg panel-toggle jon4hz/aareguru:panel
noctalia msg plugin jon4hz/aareguru:service all refresh
```

## Development

```sh
noctalia plugins lint .
tests/run.sh   # needs luau
```

## Data

Data comes from the [aare.guru API](https://aareguru.existenz.ch/). The plugin
identifies itself to the API with its name and version; nothing else is sent.

## License

GPL-3.0-or-later, see [LICENSE](LICENSE).
