# Google Antigravity

![Google Antigravity dashboard in the 25-degree desk stand](images/antigravity.png)

*Sample display. Five-hour and weekly limits for Gemini and Claude/GPT on one screen.*

Complete the [shared build and setup](../../README.md#build-and-setup) once before connecting a provider.

## Connect Antigravity

1. Install and sign in to the [Antigravity desktop app](https://antigravity.google/). Keep it running on the same Windows PC as the tray app.
2. Select **Antigravity**. Use **Refresh now** to request an immediate update.
3. Compare the four readings with the Usage panel in Antigravity. A missing bucket shows dashes. If the app is closed or the quota service is unavailable, the dashboard displays a message.

## Check the display

The Gemini column is on the left and the shared Claude and GPT column is on the right. Each percentage shows how much of the named window remains.

The updater reads the local desktop quota summary every 30 seconds using an undocumented interface tested on Antigravity 2.41.2. Updates to Antigravity may change this interface. The loopback request uses the active daemon's session header in memory. Only display pixels and timing data go to the Pico.

If upgrading from the activity counter, remove only the pico-usage entry from ~/.gemini/config/hooks.json. The quota view uses the desktop app directly.

## Display connection

Allow up to 30 seconds for the next update. If the screen stays on the weather clock, check %LOCALAPPDATA%\EinkDisplay\status.txt and the [Wi-Fi troubleshooting steps](../../README.md#operation-and-troubleshooting).

[All six dashboards](../../README.md#usage-sources) | [Parts list](../../PARTS.md)
