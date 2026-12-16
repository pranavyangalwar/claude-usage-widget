# Claude Usage Widget

A tiny always-on-top Windows widget that shows your Claude plan usage: the 5-hour limit and the weekly limit, with percentages, bars and reset times.

Windows only. Uses PowerShell and WPF, so nothing needs to be installed.

A small, borderless Windows widget that stays on top of your desktop and shows your Claude plan usage: the 5-hour limit and the weekly limit, each with a percentage, a colour-coded bar (amber at 70%, red at 90%) and the time until it resets. It's written in PowerShell with WPF, so there's nothing to install. It reads a plain `usage.json` file, so you can feed it from any script or scheduled task. It makes no network calls and never touches your credentials.

## Install

Run this one command in PowerShell. It needs nothing else installed. It downloads the widget, adds it to Startup so it runs at every login, and starts it:

```powershell
irm https://raw.githubusercontent.com/pranavyangalwar/claude-usage-widget/main/install.ps1 | iex
```

The widget shows "no data yet" until a `usage.json` file exists in `%LOCALAPPDATA%\ClaudeUsageWidget` (see *Feeding the data* below).

## Reopen after closing

Closing the widget with ✕ hides it until the next login. To open it again, run this in PowerShell:

```powershell
irm https://raw.githubusercontent.com/pranavyangalwar/claude-usage-widget/main/install.ps1 | iex
```

It's safe to run again: it updates the files, keeps your `usage.json`, and starts the widget.

Or, without internet, double-click `ClaudeUsageWidget.vbs` in `%LOCALAPPDATA%\ClaudeUsageWidget`.

## Uninstall

Run this one command in PowerShell. It stops the widget, removes it from Startup, and deletes its folder:

```powershell
irm https://raw.githubusercontent.com/pranavyangalwar/claude-usage-widget/main/uninstall.ps1 | iex
```

If you also set up the refresh task in Claude, delete "Refresh Claude usage widget" in the Scheduled section of the Claude app.

## Controls

- Drag anywhere to move it.
- ⟳ re-reads `usage.json` immediately.
- ✕ closes it.

## Feeding the data

The widget only reads `usage.json`. It is not connected to Claude itself, so something has to write that file. The file looks like this:

```json
{"updated":"2026-12-16T10:00:00Z","rate_limits":{"five_hour":{"used_percentage":25,"resets_at":"2026-12-15T19:50:00Z"},"seven_day":{"used_percentage":22,"resets_at":"2026-12-20T17:00:00Z"}}}
```

- `used_percentage` is a number from 0 to 100.
- `resets_at` is an ISO-8601 time, or a Unix timestamp in seconds.
- `updated` drives the "updated X min ago" line at the bottom.

Any script or scheduled task that writes this file in the same format will work. Update it every few minutes. The widget checks the file every 5 seconds.

## Notes

- Colour changes at 70% (amber) and 90% (red).
- The widget never touches your credentials and makes no network calls.
- `usage.json` is git-ignored, since it contains your personal usage.
