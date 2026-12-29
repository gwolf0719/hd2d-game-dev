#!/bin/sh
set -eu

base=$(CDPATH= cd -P "$(dirname "$0")" && pwd)
source_dir="$base/skills/hd2d-game-dev"
usage() {
    echo '用法  ./install.sh [--codex | --claude | --gemini | --antigravity | --all | --help]'
}
if [ "$#" -gt 1 ]; then usage >&2; exit 2; fi
case "${1:---codex}" in
    --codex) set -- codex ;;
    --claude) set -- claude ;;
    --gemini) set -- gemini ;;
    --antigravity) set -- antigravity ;;
    --all) set -- codex claude gemini antigravity ;;
    -h|--help) usage; exit 0 ;;
    *) usage >&2; exit 2 ;;
esac

for part in SKILL.md LICENSE agents/openai.yaml \
    assets/hd2d_facing.gd assets/hd2d_rig.gd assets/hd2d_cutaway.gd \
    references/actor.md references/world.md references/look.md \
    references/learning.md references/playtest.md scripts/verify.gd scripts/verify.py; do
    if [ ! -f "$source_dir/$part" ] || [ ! -s "$source_dir/$part" ]; then
        printf '缺少必要檔案 %s，請重新下載完整版本。\n' "$part" >&2
        exit 1
    fi
done

# 多工具安裝先一起檢查目標，再寫入新目錄。既有內容一律保留。
for phase in check install; do
    for tool in "$@"; do
        case "$tool" in
            codex) root="${CODEX_HOME:-${HOME:?}/.codex}/skills" ;;
            claude) root="${CLAUDE_CONFIG_DIR:-${HOME:?}/.claude}/skills" ;;
            gemini) root="${GEMINI_CLI_HOME:-${HOME:?}}/.gemini/skills" ;;
            antigravity) root="${HOME:?}/.gemini/config/skills" ;;
        esac
        case "$root" in
            /*) ;;
            *) echo '請為設定目錄指定絕對路徑。' >&2; exit 2 ;;
        esac
        target="$root/hd2d-game-dev"
        if [ -L "$target" ]; then
            printf '目標是符號連結，保留原狀 %s\n' "$target" >&2
            exit 1
        fi
        if [ -e "$target" ]; then
            if [ -d "$target" ] && diff -qr "$source_dir" "$target" >/dev/null; then
                if [ "$phase" = install ]; then printf '此版本已安裝於 %s\n' "$target"; fi
                continue
            fi
            printf '已有不同內容，未覆寫 %s。請先將舊版備份至技能目錄外。\n' "$target" >&2
            exit 1
        fi
        if [ "$phase" = check ]; then continue; fi
        mkdir -p "$root"
        mkdir "$target"
        if ! cp -R "$source_dir/." "$target/" || ! diff -qr "$source_dir" "$target"; then
            printf '複製未完成，請先將 %s 移至技能目錄外，再重試。\n' "$target" >&2
            exit 1
        fi
        printf '已安裝於 %s\n' "$target"
    done
done
