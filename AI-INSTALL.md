# QuotaInk installation guide for AI assistants

Help the owner install the Windows tray app and Pico firmware, select one usage provider and verify a live Wi-Fi update. This file can be handed to an assistant on its own. The project is at [IPandral/QuotaInk](https://github.com/IPandral/QuotaInk). Use the [source ZIP](https://github.com/IPandral/QuotaInk/archive/refs/heads/main.zip) if the owner has no checkout.

If you can run commands on the owner's Windows PC, perform the steps there. If you only have chat access, give one step at a time and wait for the result. An online sandbox cannot access the owner's USB port. Distinguish completed checks from steps the owner still needs to do.

## 1. Check the setup

- Use Windows PowerShell 5.1 as the signed-in user. Extract the source and work in the directory containing Install.ps1, windows and firmware. Read README.md, PARTS.md and Install.ps1 from this same version.
- Confirm a Raspberry Pi Pico 2 WH, Waveshare Pico-ePaper-2.9 monochrome 19408 (296 x 128) and a Micro-USB **data** cable. Check the assembly against [PARTS.md](PARTS.md) with power disconnected. The B V4 three-colour panel needs a different driver. Stop if the hardware differs.
- Check for an existing installation on both devices. Ask which usage provider the owner wants and whether there is anything to preserve. Before updating Windows, exit Pico Usage and back up the installed folder and Startup shortcut privately. The installer replaces scripts and the shortcut. Preserve local customisations and the existing pairing key.
- Use a trusted LAN where the PC can reach the Pico on 2.4 GHz Wi-Fi. The PC can use Ethernet. Internet access is needed for network time and weather.
- Never ask for passwords, keys, tokens or login files in chat. Keep backups outside the project in a private local folder. Do not print private file contents, upload them or commit them.

## 2. Prepare Windows

Check for Python 3 with **py --version**. If missing, help the owner install [Python for Windows](https://www.python.org/downloads/windows/) with the launcher. If only python is available, verify it runs Python 3 and substitute python for py throughout. Run commands one at a time and stop on errors.

~~~powershell
py -m pip install mpremote
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Install.ps1
$display = Join-Path $env:LOCALAPPDATA 'EinkDisplay'
$shortcut = Join-Path ([Environment]::GetFolderPath('Startup')) 'Pico Usage.lnk'
if ((Get-Item "$display\pair.bin" -ErrorAction Stop).Length -ne 32) { throw 'Check the pairing key' }
if ((Get-Item "$display\glyphs.txt" -ErrorAction Stop).Length -eq 0) { throw 'Missing font data' }
Test-Path "$display\Monitor.ps1"
Test-Path $shortcut
~~~

Both checks should return True. The installer creates a random key on first use and keeps it on upgrades. Never generate a second key for the Pico. If a check fails, resolve it before continuing.

## 3. Let the owner enter private settings

~~~powershell
if (!(Test-Path .\firmware\settings.py)) { Copy-Item .\firmware\settings.example.py .\firmware\settings.py }
notepad.exe .\firmware\settings.py
~~~

Pause while the owner edits and saves the file locally. Explain the fields using settings.example.py only. Enter SSID and PASSWORD as valid quoted Python strings, LOCATION as up to 15 ASCII characters, LATITUDE and LONGITUDE as decimal degrees, TIMEZONE as an IANA name and UTC_OFFSET in seconds. Perth is an example. Match the PC time zone and adjust the fixed offset when daylight saving changes. Leave the pair.bin loading code intact. On upgrades, preserve the working device settings if the project has no local copy.

## 4. Identify and protect the Pico

Connect normally without BOOTSEL. List ports before and after connecting if needed.

~~~powershell
py -m mpremote connect list
$port = Read-Host 'Enter the confirmed Pico port, for example COM3'
py -m mpremote connect $port fs ls
~~~

Use the actual port. If busy, close serial monitors such as Thonny and reconnect normally. If no port appears, try a known data cable and a direct USB port. A busy port alone does not mean the Pico needs flashing.

**Existing MicroPython installation:** Back up existing files before overwriting them. For example, use the following commands in a fresh private directory. Verify the backup against the device listing, including subdirectories. Do not display settings or keys. Get confirmation before replacing existing files.

~~~powershell
$backup = Join-Path $env:LOCALAPPDATA ("QuotaInk-backup-" + (Get-Date -Format yyyyMMdd-HHmmss))
New-Item -ItemType Directory -Path $backup -ErrorAction Stop
py -m mpremote connect $port fs cp -r :/ "$backup"
~~~

**New board or missing MicroPython:** If unknown firmware or data is present, stop and arrange a backup before replacing it. With the owner's confirmation, use the [official Pico 2 W MicroPython UF2](https://micropython.org/download/RPI_PICO2_W/). Hold BOOTSEL while plugging in, release it, and copy the UF2 to the Pico boot drive. After it restarts, repeat port discovery and the filesystem check. Skip flashing when compatible MicroPython already works.

## 5. Pair and install the display

From the project root in the same PowerShell session, copy the Windows key and font alongside the firmware. Install main.py last. The trailing colon means the Pico filesystem root. Do not copy the Python scripts onto the BOOTSEL drive.

~~~powershell
py -m mpremote connect $port fs cp "$display\pair.bin" "$display\glyphs.txt" firmware\settings.py firmware\epd_mono.py firmware\offline.py firmware\localclock.py firmware\main.py :
if ($LASTEXITCODE -ne 0) { throw 'Transfer failed. Check the USB connection before retrying.' }
py -m mpremote connect $port fs ls
~~~

Confirm all seven files are present, including a 32-byte pair.bin. Then restart the Pico and launch the tray app. The shortcut also launches it at Windows sign-in.

~~~powershell
py -m mpremote connect $port reset
Start-Process -FilePath $shortcut
~~~

## 6. Choose a provider and verify

Follow just the selected setup guide. Let the owner complete any account sign-in locally.

- [Codex](docs/providers/codex.md)
- [Claude Code](docs/providers/claude.md)
- [Gemini CLI](docs/providers/gemini.md)
- [Google Antigravity](docs/providers/antigravity.md)
- [GitHub CLI](docs/providers/github.md)
- [GitHub Copilot](docs/providers/copilot.md)

Right-click the Pico tray icon, choose the provider and select **Refresh now**. Allow time for the Pico to join Wi-Fi. Check the following locally.

1. Look for a fresh timestamp in the installed folder's status.txt and a successful Wi-Fi response. SKIP can mean the image is unchanged. Ask the owner to confirm the selected provider and readings on the physical display. A preview alone does not confirm delivery.
2. If disconnected, check 2.4 GHz credentials locally, guest network isolation, UDP discovery and TCP traffic on LAN port 48296. Keep the firewall enabled and the port private. For authentication errors, verify the device was paired from this PC. If only the provider data is missing, revisit that provider's guide.
3. Once working, the owner can switch to a USB wall supply. Verify updates resume. To test offline mode, exit the tray app for over 90 seconds and check for the weather clock, then relaunch the shortcut and confirm the usage view returns.

Finish with a short report covering Windows installation, Pico transfer, provider, Wi-Fi delivery and any unverified steps. Omit private details.
