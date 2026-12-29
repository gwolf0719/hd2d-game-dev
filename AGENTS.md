# 維護指南

本倉庫發行一個獨立技能。從 [README.md](README.md) 看安裝方式，從 [SKILL.md](skills/hd2d-game-dev/SKILL.md) 找到各份指南與元件。內容以繁體中文撰寫，程式名稱沿用 Godot API。

## 變更範圍

- 使用者安裝的是 `skills/hd2d-game-dev/`。技能內文件與腳本須能獨立執行，以相對路徑連到隨附檔案。兩份 LICENSE 保持相同。
- 修改 GDScript 時，先確認相容版本和呼叫端。將具體行為案例加入 `scripts/verify.gd`，同步更新 `scripts/verify.py` 的檢查總數與 README。
- 更新教學時核對原始連結、時間點和實作版本。保留外部資產的授權界線，避免混入個人設定、錄影、專案素材或引擎執行檔。
- `install.sh` 僅安裝所選工具的技能副本。測試時用暫存目錄設定 `HOME`、`CODEX_HOME`、`CLAUDE_CONFIG_DIR` 和 `GEMINI_CLI_HOME`，避免改到自己的安裝。

## 驗證與發布

1. 在根目錄跑 `sh -n install.sh` 與 `git diff --check`。修改安裝程序時測試初次安裝、重複安裝和既有內容保護。
2. 執行 `python3 skills/hd2d-game-dev/scripts/verify.py`。可用 `--godot` 指定版本。若涉及視覺表現，再附實際場景驗收資料。
3. [GitHub Actions](.github/workflows/verify.yml) 在主分支與合併請求驗證兩版引擎。更新版本時先核對官方發布檔及 SHA-256。
4. 發行時同步更新 `.antigravity-plugin/plugin.json` 版本。從通過測試的提交打標籤，用 `python3 tools/package.py --out dist` 產生完整包、對話包與 Gemini 根目錄版。檢查每個壓縮檔的入口與授權內容後再上傳。
