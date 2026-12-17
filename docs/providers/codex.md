# Codex

![Codex dashboard in the 25-degree desk stand](images/codex.png)

*Sample display. Five-hour and weekly allowance remaining, reset countdowns and recent usage.*

Complete the [shared build and setup](../../README.md#build-and-setup) once before connecting a provider.

## Connect Codex

1. Install the [Codex desktop app](https://openai.com/codex/) for Windows. Sign in with an account that has five-hour and weekly limits.
2. Open Codex and check your remaining allowance and reset times in **Settings > Usage**.
3. Right-click the Pico tray icon, select **Codex**, then **Refresh now**.

## Check the display

The left gauge shows the five-hour allowance remaining. The right gauge shows the weekly allowance remaining. Each bar includes a countdown and a local reset time. The small graph groups recent usage into five-minute intervals. The hourly estimate appears after five minutes of samples.

If readings stop, check that Codex is signed in and that this command finds its executable.

~~~powershell
Get-ChildItem "$env:LOCALAPPDATA\OpenAI\Codex\bin" -Recurse -Filter codex.exe
~~~

The updater calls account/rateLimits/read on the local Codex app server. The current header reads **CODEX / PLUS** for every Codex account. The percentages come from the signed-in account.

## Display connection

Allow up to 30 seconds for the next update. If the screen stays on the weather clock, check %LOCALAPPDATA%\EinkDisplay\status.txt and the [Wi-Fi troubleshooting steps](../../README.md#operation-and-troubleshooting).

[All six dashboards](../../README.md#usage-sources) | [Parts list](../../PARTS.md)
