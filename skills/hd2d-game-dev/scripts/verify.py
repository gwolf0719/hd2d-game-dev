"""在暫存專案測試隨附 GDScript，不匯入使用者專案。"""
import argparse
import json
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile


EXPECTED_CHECKS = 78


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--godot", default="godot", help="Godot 4 執行檔的路徑")
    args = parser.parse_args()
    engine = shutil.which(args.godot)
    if not engine:
        parser.error("找不到執行檔，請用 --godot 指定完整路徑。")
    engine = str(Path(engine).resolve())
    root = Path(__file__).resolve().parent.parent
    with tempfile.TemporaryDirectory(prefix="hd2d-") as folder:
        project = Path(folder)
        (project / "project.godot").write_text(
            'config_version=5\n[application]\nconfig/name="HD2D Check"\n'
            '[rendering]\nrenderer/rendering_method="gl_compatibility"\n', encoding="utf-8")
        for source in (root / "assets").glob("*.gd"):
            shutil.copyfile(source, project / source.name)
        shutil.copyfile(root / "scripts" / "verify.gd", project / "verify.gd")
        log = project / "check.log"
        try:
            done = subprocess.run([engine, "--headless", "--path", folder,
                                   "--log-file", str(log), "--script", "res://verify.gd"],
                                  timeout=25, capture_output=True, encoding="utf-8", errors="replace")
        except (OSError, subprocess.TimeoutExpired) as err:
            print(err, file=sys.stderr)
            return 2
        output = done.stdout + "\n" + done.stderr
        messages = output + "\n" + (log.read_text(encoding="utf-8", errors="replace") if log.is_file() else "")
        found = re.findall(r"^HD2D_RESULT:(.+)$", output, flags=re.M)
        try:
            report = json.loads(found[0]) if len(found) == 1 else {}
        except ValueError:
            report = {}
        if (done.returncode or not log.is_file() or not isinstance(report, dict) or
                report.get("passed") is not True or report.get("failed") != [] or
                report.get("checks") != EXPECTED_CHECKS or
                re.search(r"(?im)^\s*(?:SCRIPT |USER |SHADER )?ERROR:|leaked at exit", messages)):
            print(messages.strip(), file=sys.stderr)
            print(f"驗證失敗，預期完整執行 {EXPECTED_CHECKS} 項檢查且無錯誤。", file=sys.stderr)
            return 1
        print(json.dumps(report, ensure_ascii=False))
        return 0


if __name__ == "__main__":
    sys.exit(main())
