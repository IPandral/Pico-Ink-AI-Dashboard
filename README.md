# Pico Ink AI Dashboard

A Wi-Fi desk display for Codex, Claude Code, Gemini CLI, Antigravity, GitHub CLI and GitHub Copilot. The Windows tray app sends the selected view every 30 seconds. The Pico keeps time, draws the reset countdowns, and switches to a weather clock after 90 seconds without a PC update.

[![Codex dashboard on the 25-degree stand](docs/providers/images/codex.png)](docs/providers/codex.md)

[Dashboard gallery](#usage-sources) | [Parts and wiring](PARTS.md) | [Normal and slim cases](#enclosure) | [Normal print guide](Case/Print-guide.md) | [Slim print guide](Case-Slim/Print-guide.md)

## Build and setup

**Fast install with AI** · [Open the AI installation guide](AI-INSTALL.md) or [download the Markdown file](https://raw.githubusercontent.com/IPandral/QuotaInk/main/AI-INSTALL.md). Attach the Markdown file to a chat. It includes the project link. For hands-on setup, extract the [repository ZIP](https://github.com/IPandral/QuotaInk/archive/refs/heads/main.zip) and open the folder in a coding assistant on your Windows PC. Paste this prompt.

> Follow AI-INSTALL.md to set up QuotaInk on my Windows PC and Pico. Check what is already installed, help me choose a provider, and verify the display receives a Wi-Fi update. Pause for me to enter private settings locally and confirm before replacing anything on the Pico.

An assistant with local terminal access can run the commands. In a regular chat, ask it to walk you through them. Keep passwords, pairing keys and account tokens out of chat. Only share a fresh project download.

**Prefer to install it yourself?** Follow the [manual steps below](#manual-install). Both paths use the same installer and firmware.

### Manual install

Use Windows PowerShell 5.1, a Pico 2 WH and the black-and-white Waveshare 19408 panel. The computer and Pico need access to each other on the same trusted LAN. The Pico uses 2.4 GHz Wi-Fi. Its clock and weather use internet access.

1. Download this repository and open PowerShell in its root folder. Install Python 3 with the Windows launcher if needed. Git is optional when using the ZIP. Run the following commands.

~~~powershell
py -m pip install mpremote
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Install.ps1
if (!(Test-Path firmware\settings.py)) { Copy-Item firmware\settings.example.py firmware\settings.py }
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

Choose a dashboard to open its setup guide. The renders use sample readings. Right-click the tray icon to switch views or select **Refresh now**.

<table>
  <tr>
    <th width="50%" align="center"><a href="docs/providers/codex.md">Codex</a></th>
    <th width="50%" align="center"><a href="docs/providers/claude.md">Claude Code</a></th>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <a href="docs/providers/codex.md"><img src="docs/providers/images/codex.png" width="100%" alt="Codex dashboard"></a><br>
      Five-hour and weekly allowance remaining, reset countdowns and recent usage.
    </td>
    <td width="50%" valign="top">
      <a href="docs/providers/claude.md"><img src="docs/providers/images/claude.png" width="100%" alt="Claude Code dashboard"></a><br>
      Five-hour and weekly limits from the Claude Code status line.
    </td>
  </tr>
  <tr>
    <th width="50%" align="center"><a href="docs/providers/gemini.md">Gemini CLI</a></th>
    <th width="50%" align="center"><a href="docs/providers/antigravity.md">Google Antigravity</a></th>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <a href="docs/providers/gemini.md"><img src="docs/providers/images/gemini.png" width="100%" alt="Gemini CLI dashboard"></a><br>
      Model calls and total tokens recorded on this PC since local midnight.
    </td>
    <td width="50%" valign="top">
      <a href="docs/providers/antigravity.md"><img src="docs/providers/images/antigravity.png" width="100%" alt="Google Antigravity dashboard"></a><br>
      Five-hour and weekly limits for Gemini and Claude/GPT on one screen.
    </td>
  </tr>
  <tr>
    <th width="50%" align="center"><a href="docs/providers/github.md">GitHub CLI</a></th>
    <th width="50%" align="center"><a href="docs/providers/copilot.md">GitHub Copilot</a></th>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <a href="docs/providers/github.md"><img src="docs/providers/images/github.png" width="100%" alt="GitHub CLI dashboard"></a><br>
      Remaining REST requests and GraphQL points for the active GitHub account.
    </td>
    <td width="50%" valign="top">
      <a href="docs/providers/copilot.md"><img src="docs/providers/images/copilot.png" width="100%" alt="GitHub Copilot dashboard"></a><br>
      Up to two metered Copilot allowances, selected from the active plan.
    </td>
  </tr>
</table>

## On the desk

<img src="docs/display-on-desk.png" width="560" alt="Working e-ink dashboard in a black bezel lying flat on a desk, showing 21% remaining for five hours and 82% for the week">

*The 2.9-inch display lying flat on the desk with the stand removed. The top row shows the date, current temperature, forecast high and local time.*

## Operation and troubleshooting

- The Pico checks for minute changes locally, syncs time using NTP every six hours and fetches [Open-Meteo](https://open-meteo.com/) weather every 15 minutes. The header shows current temperature and today's maximum in Celsius.
- The display skips identical frames and performs a full refresh after five partial updates to reduce ghosting. The usage graph uses five-minute buckets over the preceding hour.
- Check %LOCALAPPDATA%\EinkDisplay\status.txt for the last transfer. If broadcast discovery fails, put the Pico's LAN IPv4 address on one line in ip.txt in that folder. Allow local TCP and UDP port 48296 between the devices.
- The Pico stores Wi-Fi settings and its pairing key in flash. Display messages use HMAC-SHA256 authentication and travel in plaintext. Keep the service on a trusted network. Keep settings, pairing keys, flash backups and local logs private.

## Enclosure

**Recommended for compact USB plugs: Slim Snap-Fit.** In our test build, a medium-sized USB cable pushed the original Slim back away from the frame. The four clips kept the Slim Snap-Fit back seated flush with the same cable.

Choose the depth by looking at the rubber or plastic housing around the Micro-USB plug.

- **Slim** suits smaller plug housings and flexible cables.
- **Normal** gives you 5 mm more depth for a bulky housing or stiff strain relief. If the back bows or the plug presses against it, use Normal or a smaller plug. Never force the clips shut.

Both sizes have a 90 × 46 mm front and a 2 mm lip. **Print the bezel and back from the same ZIP.** The original slip-fit versions have no locking tabs. The stand works with either closure of the same size.

| | Normal | Slim |
| --- | --- | --- |
| Preview | ![Normal enclosure](Case/Preview.png) | ![Slim enclosure](Case-Slim/Preview.png) |
| **Snap-fit ZIP** | [Normal Snap-Fit](downloads/Pico-Desk-Case-Normal-Snap-Fit.zip?raw=true) | [Slim Snap-Fit ★](downloads/Pico-Desk-Case-Slim-Snap-Fit.zip?raw=true) |
| **Original ZIP (no clips)** | [Normal Slip-Fit](downloads/Pico-Desk-Case-Normal.zip?raw=true) | [Slim Slip-Fit](downloads/Pico-Desk-Case-Slim.zip?raw=true) |
| Overall depth | 27.2 mm | 22.2 mm |
| Internal depth | 23 mm | 18 mm |
| Clearance at screen supports | 6 mm | 4 mm |
| Snap-fit assembly | [Print guide](Case/Print-guide.md) | [Print guide](Case-Slim/Print-guide.md) |
| Snap-fit shell | [Bezel](Case/01-Bezel.stl) + [back](Case/02-Back.stl) | [Bezel](Case-Slim/01-Slim-Bezel.stl) + [back](Case-Slim/02-Slim-Back.stl) |
| Stand tilt from vertical | [15°](Case/03-Stand-15deg.stl) · [25°](Case/03-Stand-25deg.stl) · [35°](Case/03-Stand-35deg.stl) | [15°](Case-Slim/03-Slim-Stand-15deg.stl) · [25°](Case-Slim/03-Slim-Stand-25deg.stl) · [35°](Case-Slim/03-Slim-Stand-35deg.stl) |
| Snap-fit editable assembly | [Normal STEP](Case/Desk-display.step) | [Slim STEP](Case-Slim/Slim-display.step) |

For snap-fit builds, try the [two-piece clip test](Case/Snap-test.stl) in PETG first. Each ZIP includes its own print guide, STLs, STEP assembly and build scripts.

Already printed the normal stand? Place the [5 mm spacer](Case-Slim/Original-stand-spacer.stl) behind the slim case to reuse it. The dedicated slim stands accept the case directly.

The [fit check](Case/Fit-check.stl) tests the shared front opening and board pocket. Check the rear clearance separately before closing the lid.

## Licensing and credits

Original software, including Python CAD scripts, is under the [MIT License](LICENSE). The enclosure designs, their geometry, STL and STEP files and render are [CC BY 4.0](Case/LICENSE.txt). Credit "Pico Ink Dashboard case by IPandral", link to [this repository](https://github.com/IPandral/Pico-Ink-AI-Dashboard) and [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/), and indicate changes.

[Waveshare's monochrome MicroPython driver](https://github.com/waveshareteam/Pico_ePaper_Code/blob/main/python/Pico_ePaper-2.9.py) retains its license in firmware/epd_mono.py. Weather data by [Open-Meteo](https://open-meteo.com/), [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Font bitmaps are generated locally using Windows fonts.

## Contributing

Include the board model, firmware version, steps to reproduce and redacted errors with a bug report. For a hardware change, include dimensions and fit-test results. For a new provider, test missing and expired windows as well as a successful response.
