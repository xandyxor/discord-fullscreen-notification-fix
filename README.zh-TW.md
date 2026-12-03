# Discord 全螢幕通知修復

[English](README.md)

玩遊戲時 Discord 明明有訊息聲音，右下角卻沒有跳出通知，切回桌面又一切正常。

原本以為是 Windows 11、NVIDIA 或遊戲全螢幕的問題，試了不少方法，最後發現是 Discord 自己把通知擋掉了。

這個工具就是用來解除這個限制，不用開 Overlay，也不用改遊戲解析度。

## 使用方式
<img width="492" height="430" alt="image" src="https://github.com/user-attachments/assets/68bdd444-f7d3-4080-a498-d2b6d7d29153" />

1. 點擊 Code → Download ZIP 並解壓縮。
2. 從系統匣完全退出 Discord。
3. 執行 `install.cmd`。
4. 重新開啟 Discord。

不需要管理員權限，也不需要安裝其他套件。

- `install.cmd` — 安裝修補
- `uninstall.cmd` — 還原
- `status.cmd` — 查看修補狀態

Discord 更新後可能需要重新執行一次。
<img width="825" height="606" alt="image" src="https://github.com/user-attachments/assets/3b27e96d-fd5a-4c6e-b5c0-33f67e278a0d" />

## 問題原因

一開始用 BurntToast 測試，發現 Windows 原生通知其實可以正常顯示在遊戲上方。

接著透過 `SHQueryUserNotificationState()` 發現，當遊戲填滿整個螢幕時，Windows 會回傳 `QUNS_BUSY (2)`。

後來一路追到 Discord 的 `discord_utils.node`，找到以下函式：

```js
shouldDisplayNotifications()
```
## 運作原理

```mermaid
flowchart TD
    A["Windows Shell API<br/>SHQueryUserNotificationState()"]
    B["discord_utils.node<br/>shouldDisplayNotifications()"]

    A --> B

    subgraph BEFORE["修補前 Before Patch"]
        C["Return false"]
        D["sendNotification() 未執行"]
        E["通知遭到抑制"]
        C --> D --> E
    end

    subgraph AFTER["修補後 After Patch"]
        F["discord_utils/index.js<br/>JavaScript Wrapper"]
        G["false → true"]
        H["sendNotification()"]
        I["Electron Notification.show()"]
        J["Windows 原生通知"]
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

    
實際記錄函式的回傳值：

```text
桌面         → true
全螢幕遊戲   → false
切回桌面     → true
```

Discord 在全螢幕時甚至沒有呼叫 `sendNotification()`，所以問題並不是通知被遊戲畫面蓋住，而是 Discord 根本沒有送出通知。

修補方式很簡單，在 `discord_utils/index.js` 包裝這個函式，將回傳的 `false` 改為 `true`，讓 Discord 繼續走原本的通知流程。

不用修改 DLL、不用注入遊戲，也不用額外的常駐程式。

## 測試環境

| 項目 | 環境 |
|---|---|
| OS | Windows 11 |
| Discord | Stable 1.0.9271 |
| 遊戲 | 燕雲十六聲 (Where Winds Meet) |
| 解析度 | 2560 × 1440 |
| 測試日期 | 2026/12/03 |

手動修補已測試成功。一鍵安裝腳本及其他 Discord 版本尚待測試。

如果你在其他遊戲上也遇到相同問題，歡迎測試並回報。

## 注意事項

- 目前會解除 `shouldDisplayNotifications()` 的所有通知限制，因此也可能影響系統勿擾或簡報模式。
- 修改前會備份原始檔案，隨時可以還原。
- 修改 Discord 客戶端可能違反其[服務條款](https://discord.com/terms)，請自行評估風險。

## License

MIT

本專案與 Discord 官方無關，不包含任何 Discord 原始程式檔案。
