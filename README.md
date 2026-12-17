# bracket-wrap

macOS 上的 [Hammerspoon](https://www.hammerspoon.org/) 小工具：選取一段文字後按左括號，就把那段字包起來；按右括號，就把括號解開。

沒有選字時，按這些鍵就跟平常打字一樣，不受影響。

## 效果

| 輸入法 | 選字後按 | 包起來 | 解包 |
|---|---|---|---|
| 注音 | `[` | 「那段字」 | `]` |
| 注音 | `Shift` + `[` | 『那段字』 | `Shift` + `]` |
| 注音 | `Shift` + `'` | "那段字" | 再按一次 `Shift` + `'` |
| 英文（ABC） | `[` | [那段字] | `]` |
| 英文（ABC） | `Shift` + `[` | {那段字} | `Shift` + `]` |
| 英文（ABC） | `Shift` + `'` | "那段字" | 再按一次 `Shift` + `'` |

- 解包時，選取範圍要連頭尾的括號一起選進去。
- `"` 的開頭結尾是同一個字元，所以同一顆鍵來回切換：已經包了就解開，沒包就包起來。
- 過程中會暫時借用剪貼簿，完成後還原，原本複製的內容不會被洗掉。

## 安裝

1. 安裝 Hammerspoon：

   ```bash
   brew install --cask hammerspoon
   ```

2. 把這個 repo clone 到 Hammerspoon 的設定資料夾：

   ```bash
   git clone https://github.com/yue99520/bracket-wrap.git ~/.hammerspoon/bracket-wrap
   ```

3. 在 `~/.hammerspoon/init.lua` 加上一行：

   ```lua
   require("bracket-wrap")
   ```

4. 打開「系統設定」→「隱私權與安全性」→「輔助使用」，把 Hammerspoon 打開。
5. 重新啟動 Hammerspoon，或從選單列的鐵鎚圖示選「Reload Config」。

## 自訂

括號規則都在 `init.lua` 最上面的 `RULES` 表格。每一列是一條規則：

| 欄位 | 意思 |
|---|---|
| `source` | 在哪個輸入法下生效 |
| `key` / `shift` | 按哪顆鍵、要不要按著 Shift |
| `action` | `wrap` 包起來、`unwrap` 解包、`toggle` 已包就解、沒包就包 |
| `open` / `close` | 左右括號 |

輸入法的識別碼可以在 Hammerspoon Console 執行 `hs.keycodes.currentSourceID()` 查詢。

## 已知限制

- 靠 macOS 的輔助使用功能讀取「選了哪段字」。少數 App 讀不到選取狀態，這時按鍵會照常打字，不會包起來。
- Electron 類 App（例如 Claude 桌面版）預設不公開輔助使用介面，這個工具會在切換到 App 時自動幫它打開，App 可能因此多用一點點資源。
