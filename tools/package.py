"""從單一技能目錄建立完整包及兩種網頁上傳格式。只使用 Python 標準函式庫。"""
import argparse
from pathlib import Path
import posixpath
import re
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo

REPO = Path(__file__).resolve().parents[1]
NAME = "hd2d-game-dev"
SOURCE = REPO / "skills" / NAME
FILES = ("SKILL.md", "LICENSE", "agents/openai.yaml",
         "assets/hd2d_facing.gd", "assets/hd2d_rig.gd", "assets/hd2d_cutaway.gd",
         "references/actor.md", "references/world.md", "references/look.md",
         "references/learning.md", "references/playtest.md", "scripts/verify.gd", "scripts/verify.py")


def web_files(source):
    """網頁版只放可閱讀的 Markdown，將元件原始碼列為參考範例。"""
    result = {"LICENSE.md": source["LICENSE"]}
    for name, text in source.items():
        if name.endswith(".md"):
            if name == "SKILL.md":
                text = text.replace("license: MIT\n", "")
                text, count = re.subn(
                    r"^核對範本時，.*$", "這份網頁版提供設計建議、教學與可閱讀的 GDScript 範例。"
                    "如無法操作本機專案，提供可套用的修改、操作步驟與驗收方法，清楚標記未驗證部分。"
                    "要在本機執行測試，可使用[完整開發版](https://github.com/gwolf0719/hd2d-game-dev)。",
                    text, flags=re.M)
                if count != 1:
                    raise ValueError("請同步檢查網頁版的測試說明")
            text = text.replace("只跑 `scripts/verify.py`", "只跑完整開發版的無畫面測試")
            result[name] = re.sub(r"(\]\((?:\.\./)?assets/hd2d_[a-z]+\.gd)\)", r"\1.md)", text)
        elif name.startswith("assets/") and name.endswith(".gd"):
            result[name + ".md"] = f"# {Path(name).name}\n\n```gdscript\n{text.rstrip()}\n```\n"
    return result


def archive(path, files, prefix):
    if path.is_symlink():
        raise ValueError(f"拒絕寫入符號連結 {path}")
    entry = files["SKILL.md"]
    if not entry.startswith(f"---\nname: {NAME}\n") or not re.search(r"^description: .{1,1024}$", entry, re.M):
        raise ValueError("技能名稱或描述錯誤")
    for name, content in files.items():
        if not content.strip():
            raise ValueError(f"檔案為空 {name}")
        if name.endswith(".md"):
            for link in re.findall(r"\]\(([^)]+)\)", content):
                if link.startswith(("https://", "#")):
                    continue
                dest = posixpath.normpath(posixpath.join(posixpath.dirname(name), link.split("#")[0]))
                if dest not in files:
                    raise ValueError(f"{name} 指向不存在的檔案 {dest}")
    with ZipFile(path, "w") as z:
        for name, text in sorted(files.items()):
            item = ZipInfo(prefix + name, date_time=(2026, 12, 29, 0, 0, 0))
            item.external_attr = 0o100644 << 16
            z.writestr(item, text.encode("utf-8"), compress_type=ZIP_DEFLATED)
    with ZipFile(path) as z:
        if z.testzip() or set(z.namelist()) != {prefix + n for n in files}:
            raise ValueError(f"壓縮檔驗證失敗 {path}")
        if any(z.read(prefix + n).decode("utf-8") != s for n, s in files.items()):
            raise ValueError(f"內容不符 {path}")
    print(f"{path.name}  {len(files)} files  {path.stat().st_size} bytes")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", required=True, type=Path, help="輸出目錄")
    out = parser.parse_args().out
    out.mkdir(parents=True, exist_ok=True)
    if any((SOURCE / n).is_symlink() for n in FILES):
        raise ValueError("發行檔案不可為符號連結")
    source = {n: (SOURCE / n).read_text(encoding="utf-8") for n in FILES}
    web = web_files(source)
    archive(out / (NAME + ".zip"), source, NAME + "/")
    archive(out / (NAME + "-chat.zip"), web, NAME + "/")
    archive(out / (NAME + "-gemini.zip"), web, "")


if __name__ == "__main__":
    main()
