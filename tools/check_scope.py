#!/usr/bin/env python3
"""检查分支、改动范围和公开资产。只读取 Git 对象，本地也检查暂存区与工作区。"""
import argparse
import os
import re
import stat
import subprocess
import sys
from pathlib import Path

ROLES = {
    "world": ("hangchi", ("world", "player", "integration")),
    "gameplay": ("xueyu", ("gameplay", "ui")),
    "models": ("shuran", ("models", "props")),
    "audio": ("limin", ("audio", "details")),
}
PERSONAL = ("team", "02-docs", "03-assets/library", "00-inbox", "04-pitch")
LIMIT = 20 * 1024 * 1024
LOCAL = re.compile(rb"(?i)(?:[a-z]:[\\/]|/)(?:Users|home)[\\/][^\s\\/]+[\\/]|"
                   rb"file:///(?:Users|home|private)/|/var/folders/[a-z0-9_-]{2}/")
KEY = re.compile(rb"-----BEGIN (?:[A-Z0-9 ]+ )?PRIVATE KEY-----")
ASSET = re.compile(r"03-assets/library/([^/]+)/([a-z0-9]+(?:-[a-z0-9]+)*)/(v[0-9]{3})/.+")


def git(*args):
    return subprocess.check_output(["git", *args], stderr=subprocess.PIPE)


def records(*args):
    return [os.fsdecode(s) for s in git(*args).split(b"\0") if s]


def owner(branch):
    for feature, (role, _) in ROLES.items():
        if branch == "feature/" + feature or re.fullmatch("task/" + role + r"/[^/]+", branch):
            return role
    raise ValueError("请使用个人 feature 分支或 task/<英文名>/<任务名>")


def allowed(role, path):
    if any(path.startswith(f"{root}/{role}/") for root in PERSONAL):
        return True
    if path.startswith("06-game/"):
        directories = next(d for r, d in ROLES.values() if r == role)
        return (path.split("/")[1] in directories or
                (role == "hangchi" and path.count("/") == 1))
    return role == "hangchi" and (
        "/" not in path or path.startswith((".github/", "01-admin/", "tools/"))
        or (path.startswith(("00-inbox/", "02-docs/", "03-assets/", "04-pitch/"))
            and path.count("/") == 1))


def snapshot(ref):
    """ref 为 None 时返回暂存区中的文件。拒绝未解决的冲突。"""
    rows = records("ls-tree", "-r", "-z", ref) if ref else records("ls-files", "-s", "-z")
    result = {}
    for item in rows:
        meta, name = item.split("\t", 1)
        mode, middle, last = meta.split()
        if not ref and last != "0":
            raise ValueError("存在未解决的合并冲突")
        result[name] = (mode, last if ref else middle)
    return result


def read_file(name, tree):
    if tree is not None:
        if name not in tree:
            return None
        mode, blob = tree[name]
        if mode not in ("100644", "100755"):
            raise ValueError("不能提交符号链接或子模块")
        if int(git("cat-file", "-s", blob)) > LIMIT:
            raise ValueError("文件超过 20 MiB")
        return git("cat-file", "blob", blob)
    path = Path(name)
    if any(p.is_symlink() for p in path.parents) or path.is_symlink():
        raise ValueError("不能提交符号链接")
    if not path.exists() or path.is_dir():
        return None
    info = path.stat()
    if not stat.S_ISREG(info.st_mode) or info.st_size > LIMIT:
        raise ValueError("非常规文件或超过 20 MiB")
    return path.read_bytes()


def check_card(folder, tree, files):
    card = folder + "ASSET.md"
    content = read_file(card, tree)
    if not content or card not in files:
        raise ValueError("缺同版本 ASSET.md")
    lines = content.decode("utf-8-sig").splitlines()
    if not lines or lines[0] != "---" or "---" not in lines[1:]:
        raise ValueError("缺少卡片头部元数据")
    data = {}
    for line in lines[1:lines.index("---", 1)]:
        key, _, value = line.partition(":")
        data[key.strip()] = value.strip().strip("\"'")
    expected = dict(zip(("owner", "asset_id", "version"), ASSET.fullmatch(card).groups()))
    if any(data.get(key) != val for key, val in expected.items()):
        raise ValueError("owner、asset_id 或 version 与目录不一致")
    if not data.get("source") or not data.get("license"):
        raise ValueError("请填写来源和授权说明")
    use, file = data.get("usage"), data.get("file")
    if use not in ("reference", "project", "private") or not file:
        raise ValueError("请检查 usage 和 file")
    if use == "private" and (file != "null" or files != {card}):
        raise ValueError("私有素材仅存公开摘要，file 必须为 null")
    if use == "project" and any(data[k] in ("null", "待核对") for k in ("license", "source")):
        raise ValueError("可用素材请提供来源和许可依据")
    if file == "null":
        if use == "project":
            raise ValueError("project 必须指向仓内实体")
    elif not ((file.startswith(folder) or file.startswith("06-game/"))
              and file != card and str(Path(file)) == file and ".." not in Path(file).parts
              and read_file(file, tree) is not None):
        raise ValueError("file 应指向同版本目录或 06-game/ 下的仓内实体")


def check(role, paths, old, tree):
    errors, folders = set(), {}
    for name in paths:
        try:
            if not allowed(role, name):
                raise ValueError("超出本角色范围")
            if name.startswith("03-assets/library/"):
                match = ASSET.fullmatch(name)
                if not match:
                    raise ValueError("资产路径应为 <owner>/<asset-id>/v001/<file>")
                folder = "/".join(name.split("/")[:5]) + "/"
                if any(item.startswith(folder) for item in old):
                    raise ValueError("已入库版本不可改动，请开新版本")
                folders.setdefault(folder, set()).add(name)
            data = read_file(name, tree)
            if data is None:
                continue
            lower = Path(name).name.lower()
            if (lower.startswith(".env") or lower.endswith((".pem", ".key", ".p12", ".pfx"))
                    or lower in ("id_rsa", "id_ed25519", "id_ecdsa") or KEY.search(data)):
                raise ValueError("疑似私钥或环境配置")
            if LOCAL.search(data):
                raise ValueError("疑似本机路径")
        except ValueError as exc:
            errors.add(f"{name!r}  {exc}")
    for folder, files in folders.items():
        try:
            check_card(folder, tree, files)
        except UnicodeError:
            errors.add(f"{folder!r}  ASSET.md 请使用 UTF-8")
        except ValueError as exc:
            errors.add(f"{folder!r}  {exc}")
    return errors


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--branch", required=True)
    parser.add_argument("--base", required=True)
    parser.add_argument("--head", help="只检查指定提交，适用于 CI")
    args = parser.parse_args()
    try:
        os.chdir(os.fsdecode(git("rev-parse", "--show-toplevel").rstrip(b"\n")))
        role = owner(args.branch)
        head = git("rev-parse", "--verify", "--end-of-options",
                   (args.head or "HEAD") + "^{commit}").strip().decode()
        base = git("merge-base", "--", args.base, head).strip().decode()
        old = snapshot(base)
        diff = ("diff", "--no-renames", "--no-ext-diff", "--no-textconv", "--name-only", "-z")
        if args.head:
            paths = records(*diff, base, head, "--")
            errors = check(role, paths, old, snapshot(head))
        else:
            staged = records(*diff, "--cached", base, "--")
            errors = check(role, staged, old, snapshot(None))
            paths = set(records(*diff, base, "--"))
            paths.update(records("ls-files", "--others", "--exclude-standard", "-z"))
            errors |= check(role, paths, old, None)
    except (subprocess.CalledProcessError, OSError, ValueError) as exc:
        print(str(exc) if isinstance(exc, ValueError) else "无法读取文件或 Git 历史，请确认基线和提交已获取。")
        return 2
    for error in sorted(errors):
        print(error)
    if not errors:
        print(f"PASS  {role}  改动范围与资产检查通过")
    return int(bool(errors))


if __name__ == "__main__":
    sys.exit(main())
