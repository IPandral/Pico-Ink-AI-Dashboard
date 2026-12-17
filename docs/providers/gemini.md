# Gemini CLI

![Gemini CLI dashboard in the 25-degree desk stand](images/gemini.png)

*Sample display. Model calls and total tokens recorded on this PC since local midnight.*

Complete the [shared build and setup](../../README.md#build-and-setup) once before connecting a provider.

## Connect Gemini CLI

1. Install [Node.js](https://nodejs.org/) and [Gemini CLI](https://geminicli.com/). Sign in through the CLI. Check that **node --version** works in a new terminal.
2. Merge this entry into ~/.gemini/settings.json. Replace USER with your Windows profile folder. If AfterModel already exists, append the handler to its list.
3. Open a new Gemini CLI session and complete a request. Select **Gemini CLI** in the Pico tray menu.

~~~json
{
  "hooks": {
    "AfterModel": [
      {
        "hooks": [
          {
            "name": "pico-usage",
            "type": "command",
            "command": "node \"C:/Users/USER/AppData/Local/EinkDisplay/GeminiStatus.cjs\"",
            "timeout": 5000
          }
        ]
      }
    ]
  }
}
~~~

## Check the display

One prompt can cause several model calls. The left counter increments for each response with a positive token total. The right counter sums those totals. Both reset at local midnight. Use **/stats model** inside Gemini CLI to check the account quota separately.

The hook records timestamps and token counts in daily CSV files under %LOCALAPPDATA%\EinkDisplay\gemini. If both counters stay at zero, check for today's file after a response and confirm the path to GeminiStatus.cjs.

The hook has been tested with sample events. Live session verification is pending. [Gemini CLI hook reference](https://geminicli.com/docs/hooks/reference/)

## Display connection

Allow up to 30 seconds for the next update. If the screen stays on the weather clock, check %LOCALAPPDATA%\EinkDisplay\status.txt and the [Wi-Fi troubleshooting steps](../../README.md#operation-and-troubleshooting).

[All six dashboards](../../README.md#usage-sources) | [Parts list](../../PARTS.md)
