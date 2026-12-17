# GitHub CLI

![GitHub CLI dashboard in the 25-degree desk stand](images/github.png)

*Sample display. Remaining REST requests and GraphQL points for the active GitHub account.*

Complete the [shared build and setup](../../README.md#build-and-setup) once before connecting a provider.

## Connect GitHub CLI

1. Install [GitHub CLI](https://cli.github.com/). After installation, restart **Pico Usage** so it can find gh.exe.
2. Open PowerShell and sign in to GitHub.com with the account you want to monitor.
3. Select **GitHub CLI (API limits)** in the Pico tray menu.

~~~powershell
gh auth login --hostname github.com
gh auth status --hostname github.com
gh api rate_limit --jq .resources.core
~~~

## Check the display

Compare the REST count to the remaining field from the last command. For the right-hand counter run the command below.

~~~powershell
gh api rate_limit --jq .resources.graphql
~~~

REST counts requests and GraphQL counts points. Other tools that share the same account limits can affect both readings. If the wrong account is active, run **gh auth switch --hostname github.com** and select **Refresh now**.

For AI allowances, see the [GitHub Copilot guide](copilot.md). [GitHub API rate limits](https://docs.github.com/en/rest/rate-limit/rate-limit)

## Display connection

Allow up to 30 seconds for the next update. If the screen stays on the weather clock, check %LOCALAPPDATA%\EinkDisplay\status.txt and the [Wi-Fi troubleshooting steps](../../README.md#operation-and-troubleshooting).

[All six dashboards](../../README.md#usage-sources) | [Parts list](../../PARTS.md)
