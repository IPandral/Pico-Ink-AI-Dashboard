# GitHub Copilot

![GitHub Copilot dashboard in the 25-degree desk stand](images/copilot.png)

*Sample display. Up to two metered Copilot allowances, selected from the active plan.*

Complete the [shared build and setup](../../README.md#build-and-setup) once before connecting a provider.

## Connect GitHub Copilot

1. Install [GitHub CLI](https://cli.github.com/). After installation, restart **Pico Usage** so it can find gh.exe.
2. Open PowerShell and sign in to GitHub.com with the account you want to monitor.
3. Choose the account with your Copilot subscription and select **GitHub Copilot** in the Pico tray menu.

~~~powershell
gh auth login --hostname github.com
gh auth status --hostname github.com
~~~

## Check the display

The dashboard shows the first two available metered allowances in this order — premium interactions, chat, completions. Each column shows the remaining amount, plan total and countdown when GitHub supplies the reset time. The mockup shows a plan with chat and completion allowances.

If a column reads **Unavailable**, check the active account and plan. Unlimited and missing allowances are skipped. The tray app uses the undocumented copilot_internal/user endpoint through gh. GitHub may change its fields or restrict access.

For REST and GraphQL limits, see the [GitHub CLI guide](github.md).

## Display connection

Allow up to 30 seconds for the next update. If the screen stays on the weather clock, check %LOCALAPPDATA%\EinkDisplay\status.txt and the [Wi-Fi troubleshooting steps](../../README.md#operation-and-troubleshooting).

[All six dashboards](../../README.md#usage-sources) | [Parts list](../../PARTS.md)
