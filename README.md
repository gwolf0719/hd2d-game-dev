# HD-2D 遊戲製作 Skill

以 Godot 4 製作像素角色與立體場景。這套繁體中文 Agent Skill 提供製作指引、三個可獨立使用的 GDScript 元件，以及可在本機執行的測試。

試著讓主角走進一家店。鏡頭轉了 90°，他仍得面朝櫃檯。穿過門口時，屋頂要讓開。走出店外，原本的牆面和碰撞都要留在正確的位置。可以從這一小段路開始，檢查自己的遊戲。

[技能入口](skills/hd2d-game-dev/SKILL.md) · [9 支影片與 3 個開源專案](skills/hd2d-game-dev/references/learning.md) · [自動測試](https://github.com/gwolf0719/hd2d-game-dev/actions/workflows/verify.yml) · [MIT 授權](LICENSE)

## 安裝

在 Codex 對話中貼上這段指令即可指定要裝的技能。

```text
請使用 $skill-installer 安裝 https://github.com/gwolf0719/hd2d-game-dev/tree/main/skills/hd2d-game-dev
```

也可以在 macOS、Linux 或 WSL 的終端機操作。

```sh
git clone https://github.com/gwolf0719/hd2d-game-dev.git
cd hd2d-game-dev
./install.sh --codex
```

使用 Claude Code 時，把最後一行改為 `./install.sh --claude`。安裝程式只複製技能目錄，不下載引擎、不改動遊戲。Codex 預設安裝至 `~/.codex/skills/hd2d-game-dev`，Claude Code 預設安裝至 `~/.claude/skills/hd2d-game-dev`。如果已設定 `CODEX_HOME` 或 `CLAUDE_CONFIG_DIR`，會採用對應的設定目錄。

同一版本可以重複安裝。若內容不同，程式會保留原檔並停止。更新前，先把舊版移到技能目錄以外備份，再安裝新版。手動安裝時，將 [hd2d-game-dev](skills/hd2d-game-dev) 整個資料夾放入工具的技能目錄。開啟新對話後使用。

## 在自己的遊戲裡試一次

**做一個可玩的場景**

> 用 $hd2d-game-dev 在 Godot 4 做一段原創漁港街道。讓玩家走過橋、進屋拿到信號燈，再回碼頭點亮它。先確認路走得通，再處理日夜光線。

**找出轉鏡時的問題**

> 用 $hd2d-game-dev 檢查角色朝向。主角右手持刀，只有五個方向的圖。我轉動鏡頭時刀會換手，請找出原因並驗證修正。

**檢查畫面層次**

> 用 $hd2d-game-dev 比較同一鏡位關閉景深、只模糊遠景、同時模糊遠近景的效果。角色走到畫面角落時，觀察招式範圍是否仍清楚。

## 按問題找元件

| 你想處理的問題 | Godot 元件 | 使用方式 |
|---|---|---|
| 旋轉鏡頭後方向錯、換向時腳步重置 | [hd2d_facing.gd](skills/hd2d-game-dev/assets/hd2d_facing.gd) | [八向動畫與非對稱持物](skills/hd2d-game-dev/references/actor.md) |
| 鏡頭跟隨、地圖邊界及離中心追焦 | [hd2d_rig.gd](skills/hd2d-game-dev/assets/hd2d_rig.gd) | [場景尺度與鏡位](skills/hd2d-game-dev/references/world.md) |
| 角色被前牆遮住、相鄰房間共用屋頂 | [hd2d_cutaway.gd](skills/hd2d-game-dev/assets/hd2d_cutaway.gd) | [區域與遮擋](skills/hd2d-game-dev/references/world.md#遮擋依空間用途分流) |

每個元件都能單獨放入 Godot 專案。已有移動器或鏡頭控制器時，先確認由誰更新每個屬性。完整的製作步驟收錄於[光影與戰鬥演出](skills/hd2d-game-dev/references/look.md)和[可玩片段驗收](skills/hd2d-game-dev/references/playtest.md)。

## 驗證

閱讀教學不需要安裝 Godot。執行檢查需要 Python 3 和 Godot 標準版。測試涵蓋 Godot 4.7.2 與 4.8，使用 Python 標準函式庫。在倉庫根目錄執行以下指令。

```sh
python3 skills/hd2d-game-dev/scripts/verify.py
```

若執行檔不在 PATH，使用 `--godot` 指定完整路徑。以 macOS 為例。

```sh
python3 skills/hd2d-game-dev/scripts/verify.py --godot /Applications/Godot.app/Contents/MacOS/Godot
```

驗證器會建立暫存專案，檢查 78 項行為，包括八向選圖、鏡射例外、變更鏡頭邊界與重疊區域。成功時回傳 `"passed": true` 和退出碼 0。這些檢查在無畫面模式執行。整合後仍需用自己的角色素材和目標裝置檢查實際光影、動畫、操作及效能。

## 貢獻與授權

回報問題時，請附 Godot 版本、渲染器、重現步驟、預期行為與實際結果。提交修正前請先跑相關測試。詳細規則見[維護指南](AGENTS.md)。

本倉庫的原創程式與文件採用 [MIT License](LICENSE)。外部影片、範例專案和遊戲素材依各自的授權條件使用。倉庫未收錄第三方美術、音樂或影片。
