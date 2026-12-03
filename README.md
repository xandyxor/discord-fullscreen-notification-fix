# Discord Fullscreen Notification Fix

[繁體中文](README.zh-TW.md)

Ever heard a Discord message notification while playing a game, but nothing showed up in the bottom-right corner? Switch back to the desktop, and everything works again.

At first, I thought it was an issue with Windows 11, NVIDIA, or the game's fullscreen mode. After trying a bunch of different fixes, I found out that Discord itself was suppressing the notifications.

This tool removes that restriction without enabling Discord Overlay or changing your game resolution.

## Installation

1. Click Code → Download ZIP and extract the files.
2. <img width="492" height="430" alt="image" src="https://github.com/user-attachments/assets/daaf0a66-7752-4d13-af1d-110fd6f1b7ba" />

3. Completely exit Discord from the system tray.
4. Run `install.cmd`.
5. Restart Discord.

No administrator privileges or additional dependencies required.

- `install.cmd` — Apply the patch
- `uninstall.cmd` — Restore the original file
- `status.cmd` — Check patch status

You may need to reinstall the patch after a Discord update.

<img width="825" height="606" alt="Discord notification in fullscreen game" src="https://github.com/user-attachments/assets/3b27e96d-fd5a-4c6e-b5c0-33f67e278a0d" />

## What Causes the Issue?

I started by testing native Windows notifications using BurntToast and found that they could still appear above the game without any issues.

Using `SHQueryUserNotificationState()`, I noticed that Windows returned `QUNS_BUSY (2)` whenever the game occupied the entire screen.

After digging through Discord's native modules, I found the following function inside `discord_utils.node`:

```js
shouldDisplayNotifications()
```

## How It Works

```mermaid
flowchart TD
    A["Windows Shell API<br/>SHQueryUserNotificationState()"]
    B["discord_utils.node<br/>shouldDisplayNotifications()"]

    A --> B

    subgraph BEFORE["Before Patch"]
        C["Return false"]
        D["sendNotification() not called"]
        E["Notification suppressed"]
        C --> D --> E
    end

    subgraph AFTER["After Patch"]
        F["discord_utils/index.js<br/>JavaScript Wrapper"]
        G["false → true"]
        H["sendNotification()"]
        I["Electron Notification.show()"]
        J["Windows Native Toast"]
        F --> G --> H --> I --> J
    end

    B --> C
    B --> F

    style C fill:#450a0a,stroke:#ef4444,color:#fecaca
    style E fill:#450a0a,stroke:#ef4444,color:#fecaca
    style F fill:#312e81,stroke:#818cf8,color:#e0e7ff
    style G fill:#052e16,stroke:#22c55e,color:#bbf7d0
    style J fill:#052e16,stroke:#22c55e,color:#bbf7d0
```

Logging the function's return value confirmed the following behavior:

```text
Desktop          → true
Fullscreen game  → false
Back to desktop  → true
```

Discord never even called `sendNotification()` while the fullscreen game was in focus.

The notification wasn't hidden behind the game. Discord simply never sent it.

The fix is pretty straightforward: wrap `shouldDisplayNotifications()` in `discord_utils/index.js` and change its `false` return value to `true`, allowing Discord to continue through its original notification pipeline.

No DLL patching, no game injection, and no extra background processes.

## Tested Environment

| Item | Environment |
|---|---|
| OS | Windows 11 |
| Discord | Stable 1.0.9271 |
| Game | Where Winds Meet |
| Resolution | 2560 × 1440 |
| Test Date | 2026-12-03 |

The manual patch has been tested and confirmed working. The one-click installer and other Discord versions still need further testing.

If you're experiencing the same issue in another game, feel free to try it and report your results.

## Notes

- The current patch overrides all `false` return values from `shouldDisplayNotifications()`, not just those caused by fullscreen games. This may also affect system Do Not Disturb or presentation mode.
- The original file is backed up before patching and can be restored using `uninstall.cmd`.
- Discord updates may overwrite the patch.
- Modifying the Discord client may violate its [Terms of Service](https://discord.com/terms). Use at your own risk.

## License

MIT

This project is not affiliated with Discord or Where Winds Meet and does not distribute any original Discord application files.
