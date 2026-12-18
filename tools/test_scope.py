"""python3 tools/test_scope.py · 在一次性仓库中测试，团队工作树不会被修改。"""
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest

SCRIPT = Path(__file__).resolve().with_name("check_scope.py")
CARD = "03-assets/library/limin/rain/v001/"
META = """---
owner: "limin"
asset_id: "rain"
version: "v001"
source: "studio"
license: "CC0"
usage: "project"
file: "{}rain.ogg"
---
""".format(CARD)


class ScopeTest(unittest.TestCase):
    def setUp(self):
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        self.root = Path(folder.name)
        self.env = dict(os.environ, GIT_CONFIG_GLOBAL=os.devnull, GIT_CONFIG_NOSYSTEM="1")
        for key in ("GIT_DIR", "GIT_WORK_TREE", "GIT_INDEX_FILE", "GIT_COMMON_DIR"):
            self.env.pop(key, None)
        self.git("init", "-q")
        self.write("05-demo/keep")
        self.write("team/shuran/base")
        self.commit()
        self.git("tag", "base")

    def git(self, *args):
        subprocess.check_call(["git", "-c", "user.name=Test", "-c", "user.email=ci@example.invalid",
                               *args], cwd=self.root, env=self.env)

    def commit(self):
        self.git("add", "-f", ".")
        self.git("commit", "-qm", "sample")

    def write(self, name, body="sample"):
        path = self.root / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(body, encoding="utf-8")
        return path

    def check(self, branch, code=0, ci=False, base="base"):
        args = [sys.executable, "-I", str(SCRIPT), "--branch", branch, "--base", base]
        if ci:
            args.extend(["--head", "HEAD"])
        result = subprocess.run(args, cwd=self.root, env=self.env, capture_output=True, text=True)
        self.assertEqual(code, result.returncode, result.stdout + result.stderr)
        return result.stdout

    def test_role_boundaries(self):
        for name, module in (("world", "player"), ("gameplay", "ui"),
                             ("models", "props"), ("audio", "details")):
            path = self.write(f"06-game/{module}/one")
            self.check("feature/" + name)
            self.check("feature/gameplay" if name == "world" else "feature/world", 1)
            path.unlink()
        self.write("02-docs/xueyu/design.md")
        self.check("task/xueyu/first")
        self.check("feature/models", 1)
        self.check("develop", 2)

    def test_no_ownership_transfer_by_rename(self):
        target = self.write("team/xueyu/base")
        target.unlink()
        (self.root / "team/shuran/base").rename(target)
        self.commit()
        self.check("feature/gameplay", 1, ci=True)

    def test_preserve_demo_and_staging(self):
        self.write("05-demo/keep", "changed")
        self.git("add", "05-demo/keep")
        self.write("05-demo/keep")
        self.check("feature/world", 1)
        self.check("feature/world", ci=True)

    def test_credentials_local_and_size(self):
        self.write("06-game/audio/.env", "HIDDEN")
        self.write("06-game/audio/creds", "-----BEGIN " + "PRIVATE KEY-----HIDDEN")
        self.write("06-game/audio/temp", "/" + "Users/HIDDEN/file")
        with self.write("06-game/audio/big").open("wb") as file:
            file.truncate(20 * 1024 * 1024 + 1)
        self.commit()
        result = self.check("feature/audio", 1, ci=True)
        self.assertNotIn("HIDDEN", result)
        for path in (".env", "creds", "temp", "big"):
            self.assertIn(path, result)

    def test_assets(self):
        self.write(CARD + "rain.ogg")
        self.check("feature/audio", 1)
        self.write(CARD + "ASSET.md", META.replace("limin", "shuran"))
        self.check("feature/audio", 1)
        self.write(CARD + "ASSET.md", META)
        self.commit()
        self.check("feature/audio", ci=True)
        self.write(CARD + "rain.ogg", "replacement")
        self.check("feature/audio", 1, base="HEAD")

    def test_private_no_media(self):
        self.write(CARD + "ASSET.md", META.replace("project", "private")
                   .replace('"' + CARD + 'rain.ogg"', "null"))
        self.check("feature/audio")
        self.write(CARD + "raw.wav")
        self.check("feature/audio", 1)


if __name__ == "__main__":
    unittest.main()
