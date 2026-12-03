# Discord Fullscreen Notification Fix

Restore native Discord desktop notification banners while playing fullscreen or borderless games on Windows.

[繁體中文](README.zh-TW.md) · [MIT license](LICENSE)

> **Unofficial / experimental:** This tool modifies a locally installed Discord JavaScript module. Discord's [Terms of Service](https://discord.com/terms) restrict unauthorized client modifications. Use at your own discretion; there is no guarantee of account safety or compatibility. The fix also overrides any other suppression represented by the same boolean, potentially including system do-not-disturb or presentation states. It is not game-specific.

## What it fixes

Discord plays a message sound, but no Windows notification banner appears when a game fills the screen. The desired result is a native notification (not an in-game overlay), without changing the game resolution or graphics settings.

The original manual patch was reported working on Windows 11, Discord Stable **1.0.9271**, and Where Winds Meet (2560×1440), on 2026-12-03. The packaged installer and other versions have not been validated on Windows. The JavaScript wrapper has mock-based tests.

## Install

1. Download the repository ZIP (Code → Download ZIP), or clone the repository. Extract it to a normal folder.
2. Read `Fix.ps1` and `patch.js` before running them. Fully quit Discord from the system tray.
3. Run `install.cmd` (no administrator rights required). Alternatively, from PowerShell in the extracted directory:

   ```powershell
   powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Fix.ps1 -Action Install
   ```

4. Restart Discord. Ask someone to send a DM while the game is in the foreground. Check that your existing notification settings allow it.

`ExecutionPolicy Bypass` applies only to the launched PowerShell process. The script does not change global execution policy. There are no downloads, runtime dependencies, or telemetry in the installer or wrapper.

## Status / uninstall

Run `status.cmd` to see the selected module and patch status. Fully quit Discord, then run `uninstall.cmd` to restore the original file from the local `.dfnf.bak` backup. Restart Discord. Keep that backup on your computer; do not publish it.

The script selects the newest installed Stable app version with a `discord_utils/index.js` module. If necessary, select a specific version:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Fix.ps1 -Action Status -AppVersion 1.0.9271
```

The installer also recognizes the previous experimental index.js patch and can migrate it using its `.notification-debug.bak` original. It does not modify or restore any earlier experimental notification logging in other files. If a Discord update replaces the module, rerun status and install only if the module is still compatible. Do not force a patch if the script refuses an unfamiliar layout. If restoration fails, reinstall Discord using its official installer.

## How it works

The observed Windows `SHQueryUserNotificationState` result changed from 5 (accepting notifications) to 2 (busy) with the game in the foreground. A separate native toast test still displayed a banner. Instrumentation showed Discord's `sendNotification()` was not reached in the affected state, and the native `shouldDisplayNotifications()` result changed between `true` and `false`.

This wrapper preserves the native function call, receiver and arguments, and converts only a boolean `false` result to `true` (including asynchronous results). It does not hook Windows APIs, inject into games, modify native binaries, access messages or tokens, or add a background process. The exact internal native suppression criteria are not established. Other Discord-side notification controls are not directly modified, but broader suppression can be overridden.

## Development

Node.js 18+ is needed only for the optional mock tests:

```sh
node --test tests/patch.test.cjs
```

No original Discord source or binaries are distributed. The MIT license covers only this project's own code and documentation. Discord and Where Winds Meet are not affiliated with this project.
