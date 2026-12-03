# Discord 全螢幕通知修復工具

[English](README.md)

解決 Windows 上 Discord 玩全螢幕或無邊框遊戲時，有訊息聲音但沒有右下角原生通知的問題。不需開啟 Overlay 或調整遊戲解析度。

> 非官方實驗工具：會修改本機 Discord JavaScript。Discord [服務條款](https://discord.com/terms) 限制未經授權的客戶端修改，存在帳號及相容性風險。此版本並非僅針對遊戲，會將原生通知判定的所有 false 改為 true，可能影響系統勿擾、簡報等抑制情境。請自行評估。

## 安裝

1. 在 GitHub 點 Code → Download ZIP，解壓縮。先檢閱 `Fix.ps1` 和 `patch.js`。
2. 從系統匣完整退出 Discord。
3. 執行 `install.cmd`（不需管理員權限），再重新開啟 Discord。
4. 在遊戲最前景請朋友傳送私訊測試。

`status.cmd` 可查詢狀態；完全退出 Discord 後執行 `uninstall.cmd` 即可還原原始檔案。備份保留於本機，不應上傳。更新 Discord 可能使修補失效，請重新檢查。若腳本拒絕未知版本，不要強行修改。

也可在 PowerShell 執行 `powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Fix.ps1 -Action Install`。Bypass 只影響新啟動的程序，不會修改全域執行原則。無須額外套件，也不會自動下載任何檔案。

## 原理與測試

Windows API 在遊戲前景回傳 BUSY (2)，但獨立的原生通知測試成功。紀錄顯示 Discord 沒有呼叫 `sendNotification()`，並觀察到 `discord_utils.shouldDisplayNotifications()` 在 true/false 間切換。包裝該函式保留原始呼叫，僅將布林 false 改為 true，不修改遊戲、DLL 或 Windows API。

原始手動修補已由使用者回報成功：Windows 11、Discord Stable 1.0.9271、燕雲十六聲 2560×1440，2026-12-03。重新封裝的安裝腳本尚未在 Windows 實機驗證。JavaScript 有模擬測試，其他版本需自行驗證。

本專案只發布自己的程式碼，不包含 Discord 的原始檔、聊天記錄或登入資料。MIT 授權僅涵蓋本專案自己的程式及文件。與 Discord 或燕雲十六聲官方無關。
