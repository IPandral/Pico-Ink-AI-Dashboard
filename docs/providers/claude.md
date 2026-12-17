# Claude Code

![Claude Code dashboard in the 25-degree desk stand](images/claude.png)

*Sample display. Five-hour and weekly limits from the Claude Code status line.*

Complete the [shared build and setup](../../README.md#build-and-setup) once before connecting a provider.

## Connect Claude Code

1. Install [Claude Code](https://code.claude.com/docs/en/overview) and sign in with a subscription that exposes rate limits.
2. Merge the example below into ~/.claude/settings.json. Replace USER with your Windows profile folder. If you have an existing status line, use a wrapper that sends the same JSON input to both scripts.
3. Start a session and get the first response. Select **Claude Code** from the Pico tray menu.

~~~json
{
  "statusLine": {
    "type": "command",
    "command": "powershell.exe -NoProfile -ExecutionPolicy Bypass -File \"C:/Users/USER/AppData/Local/EinkDisplay/ClaudeStatus.ps1\"",
    "refreshInterval": 30
  }
}
~~~

## Check the display

The two gauges show remaining allowance. Claude reports the percentage used, so 20% used appears as 80% remaining. A window can be absent until a response supplies it. Readings older than two minutes show **STALE**.

Check the timestamp on %LOCALAPPDATA%\EinkDisplay\claude-usage.json after a response. If it does not update, check the script path and the status line configuration. The bridge saves only the percentages, reset times and a timestamp.

The bridge has been tested with sample events. Live subscription verification is pending. [Claude status line reference](https://code.claude.com/docs/en/statusline#rate-limit-usage)

## Display connection

Allow up to 30 seconds for the next update. If the screen stays on the weather clock, check %LOCALAPPDATA%\EinkDisplay\status.txt and the [Wi-Fi troubleshooting steps](../../README.md#operation-and-troubleshooting).

[All six dashboards](../../README.md#usage-sources) | [Parts list](../../PARTS.md)
