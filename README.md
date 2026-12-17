# Pico Ink AI Dashboard

A Wi-Fi desk display for Codex and Claude Code. The Windows tray app sends allowance readings every 30 seconds. The Pico keeps time, draws the reset countdowns, and switches to a weather clock after 90 seconds without a PC update.

![Illustration of the enclosure with the original dashboard layout](Case/Preview.png)

[Parts and wiring](PARTS.md) | [Normal and slim cases](#enclosure) | [Normal print guide](Case/Print-guide.md) | [Slim print guide](Case-Slim/Print-guide.md)

## Build and setup

Use Windows PowerShell 5.1, a Pico 2 WH and the black-and-white Waveshare 19408 panel. The computer and Pico need access to each other on the same trusted LAN. The Pico uses 2.4 GHz Wi-Fi. Its clock and weather use internet access.

1. Download this repository and open PowerShell in its root folder. Install Python 3 and Git if needed. Run the following commands.

~~~powershell
py -m pip install mpremote
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Install.ps1
Copy-Item firmware\settings.example.py firmware\settings.py
~~~

2. Edit the local firmware/settings.py. Enter your Wi-Fi details, coordinates, location label, time zone and UTC offset in seconds. The example uses Perth, Western Australia. The offset is fixed, so update it for daylight saving where applicable. Set the PC to the same time zone.
3. Install [MicroPython for Pico 2 W](https://micropython.org/download/RPI_PICO2_W/) if needed. Back up existing files before replacing them. Reconnect normally and check the port with the first command below. Replace COM3 with the Pico port. Run from the repository root.

~~~powershell
py -m mpremote connect list
$display = "$env:LOCALAPPDATA\EinkDisplay"
py -m mpremote connect COM3 fs cp "$display\pair.bin" "$display\glyphs.txt" firmware\settings.py firmware\epd_mono.py firmware\offline.py firmware\localclock.py firmware\main.py :
py -m mpremote connect COM3 reset
~~~

4. Open the Windows Startup folder with Win+R and **shell:startup**. Launch **Pico Usage**. It also starts at sign-in. Right-click the Pico e-ink dashboard tray icon to select a provider. Once Wi-Fi is working, the Pico can run on wall power.

The installer keeps an existing key or creates a random 32-byte key. Use that same key on the Pico. Running the installer again updates the Windows scripts. Exit the tray app before upgrading.

## Usage sources

**Codex** uses the Windows Codex desktop installation under %LOCALAPPDATA%\OpenAI\Codex\bin and a signed-in account with five-hour and weekly limits. It reads account/rateLimits/read from the local app server.

**Claude Code** uses the [status line](https://code.claude.com/docs/en/statusline). Merge this entry into your user settings at ~/.claude/settings.json. Replace USER with your Windows profile directory name. If you already use a status line, integrate the script into that command so both receive the JSON input.

~~~json
{
  "statusLine": {
    "type": "command",
    "command": "powershell.exe -NoProfile -ExecutionPolicy Bypass -File \"C:/Users/USER/AppData/Local/EinkDisplay/ClaudeStatus.ps1\"",
    "refreshInterval": 30
  }
}
~~~

Eligible sessions report limits after the first response. A missing window shows a waiting message. The bridge stores usage percentages, reset times and a timestamp locally. Readings older than two minutes show STALE. The Claude integration was tested with sample data. Live account verification is pending.

## On the desk

<img src="docs/display-on-desk.png" width="560" alt="Working e-ink dashboard in a black bezel lying flat on a desk, showing 21% remaining for five hours and 82% for the week">

*The 2.9-inch display lying flat on the desk with the stand removed. The top row shows the date, current temperature, forecast high and local time.*

## Operation and troubleshooting

- The Pico checks for minute changes locally, syncs time using NTP every six hours and fetches [Open-Meteo](https://open-meteo.com/) weather every 15 minutes. The header shows current temperature and today's maximum in Celsius.
- The display skips identical frames and performs a full refresh after five partial updates to reduce ghosting. The usage graph uses five-minute buckets over the preceding hour.
- Check %LOCALAPPDATA%\EinkDisplay\status.txt for the last transfer. If broadcast discovery fails, put the Pico's LAN IPv4 address on one line in ip.txt in that folder. Allow local TCP and UDP port 48296 between the devices.
- The Pico stores Wi-Fi settings and its pairing key in flash. Display messages use HMAC-SHA256 authentication and travel in plaintext. Keep the service on a trusted network. Keep settings, pairing keys, flash backups and local logs private.

## Enclosure

Both cases fit the same 90 x 46 mm footprint on the front and have a 2 mm front lip. Choose the depth that fits your assembled electronics. **Print the bezel and back from the same column.** The normal back leaves only 1 mm at the screen supports if fitted to the slim bezel.

| | Normal | Slim |
| --- | --- | --- |
| Preview | ![Normal enclosure](Case/Preview.png) | ![Slim enclosure](Case-Slim/Preview.png) |
| Complete package | [Download normal ZIP](downloads/Pico-Desk-Case-Normal.zip?raw=true) | [Download slim ZIP](downloads/Pico-Desk-Case-Slim.zip?raw=true) |
| Overall depth | 27.2 mm | 22.2 mm |
| Internal depth | 23 mm | 18 mm |
| Clearance at screen supports | 6 mm | 4 mm |
| Assembly | [Print guide](Case/Print-guide.md) | [Print guide](Case-Slim/Print-guide.md) |
| Shell | [Bezel](Case/01-Bezel.stl) + [back](Case/02-Back.stl) | [Bezel](Case-Slim/01-Slim-Bezel.stl) + [back](Case-Slim/02-Slim-Back.stl) |
| Stand tilt from vertical | [15°](Case/03-Stand-15deg.stl) · [25°](Case/03-Stand-25deg.stl) · [35°](Case/03-Stand-35deg.stl) | [15°](Case-Slim/03-Slim-Stand-15deg.stl) · [25°](Case-Slim/03-Slim-Stand-25deg.stl) · [35°](Case-Slim/03-Slim-Stand-35deg.stl) |
| Editable assembly | [Normal STEP](Case/Desk-display.step) | [Slim STEP](Case-Slim/Slim-display.step) |

Already printed the normal stand? Place the [5 mm spacer](Case-Slim/Original-stand-spacer.stl) behind the slim case to reuse it. The dedicated slim stands accept the case directly.

The [fit check](Case/Fit-check.stl) tests the shared front opening and board pocket. Check the rear clearance separately before closing the lid. The slim version has passed digital clearance checks and still needs a physical test print.

## Licensing and credits

Original software, including Python CAD scripts, is under the [MIT License](LICENSE). The enclosure designs, their geometry, STL and STEP files and render are [CC BY 4.0](Case/LICENSE.txt). Credit "Pico Ink Dashboard case by IPandral", link to [this repository](https://github.com/IPandral/pico-ink-dashboard) and [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/), and indicate changes.

[Waveshare's monochrome MicroPython driver](https://github.com/waveshareteam/Pico_ePaper_Code/blob/main/python/Pico_ePaper-2.9.py) retains its license in firmware/epd_mono.py. Weather data by [Open-Meteo](https://open-meteo.com/), [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Font bitmaps are generated locally using Windows fonts.

## Contributing

Include the board model, firmware version, steps to reproduce and redacted errors with a bug report. For a hardware change, include dimensions and fit-test results. For a new provider, test missing and expired windows as well as a successful response.
