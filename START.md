---
event_date: "2026-12-18"
recorded_at: "2026-12-18 17:49:39"
domain: "work"
type: "component"
client: "codex"
author: "agent"
agent_role: "team_coordinator"
status: "active"
superseded_by: null
---

# 四人快速开工

**把自己名字下面这一段复制给 Agent。** 人在不同电脑也能配合。只讨论方案可直接读取仓库，无需推送权限。要看其他人正在交什么，打开[联调分支](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/tree/develop)、[未合并 PR](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/pulls) 和[资产库](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/tree/develop/03-assets/library)。

### 航驰 · [我的任务](team/hangchi/TASKS.md)

> 我是航驰。请接手 https://github.com/bihangchi9-creator/jinyi-hackathon-docs 的 `feature/world`。读团队 develop 的 START.md、AGENTS.md、PROJECT_STATUS.md、02-docs/CONTRACT.md 和 team/hangchi/ 下的个人协议、任务、进度。保留本地改动，先核对权限、分支和文件归属。搭一个可走区域，先把出生点、镜头、地标插槽和尺度交给队友。 开工前告诉我你要改哪里、怎么验、等谁配合。只在我的范围工作，未获授权不要对外发布。

### 雪玉 · [我的任务](team/xueyu/TASKS.md)

> 我是雪玉。请接手 https://github.com/bihangchi9-creator/jinyi-hackathon-docs 的 `feature/gameplay`。读团队 develop 的 START.md、AGENTS.md、PROJECT_STATUS.md、02-docs/CONTRACT.md 和 team/xueyu/ 下的个人协议、任务、进度。保留本地改动，先核对权限、分支和文件归属。先和我聊采风，拿两种玩法比较，选一条真实规则做成能失败和重试的小关。 开工前告诉我你要改哪里、怎么验、等谁配合。只在我的范围工作，未获授权不要对外发布。

### 舒然 · [我的任务](team/shuran/TASKS.md)

> 我是舒然。请接手 https://github.com/bihangchi9-creator/jinyi-hackathon-docs 的 `feature/models`。读团队 develop 的 START.md、AGENTS.md、PROJECT_STATUS.md、02-docs/CONTRACT.md 和 team/shuran/ 下的个人协议、任务、进度。保留本地改动，先核对权限、分支和文件归属。从采风资料选一个构件，先交可替换粗模、尺寸、原点和物理接口，联调后再精修。 开工前告诉我你要改哪里、怎么验、等谁配合。只在我的范围工作，未获授权不要对外发布。

### 李敏 · [我的任务](team/limin/TASKS.md)

> 我是李敏。请接手 https://github.com/bihangchi9-creator/jinyi-hackathon-docs 的 `feature/audio`。读团队 develop 的 START.md、AGENTS.md、PROJECT_STATUS.md、02-docs/CONTRACT.md 和 team/limin/ 下的个人协议、任务、进度。保留本地改动，先核对权限、分支和文件归属。找一条有出处的做法，给出声音与细节设计、公开权限和一个可触发的音效样件。 开工前告诉我你要改哪里、怎么验、等谁配合。只在我的范围工作，未获授权不要对外发布。

## Agent 实际操作

**已有工作目录**先用 `git status -sb`、`git remote -v` 和 `git branch -vv` 检查。切换前保护改动，不把远端输出里的凭据转发给别人。已有分支先 fetch 并核对对应远端，干净且能快进才用 `git merge --ff-only` 同步。若已分叉或有人同时写，另起目录或协商交接，不覆盖原分支。

**新同学没有写权限也可以交稿。** 下面以雪玉为例，其他人替换分支名。任何人都能先在本地工作。命令以 Git 和 GitHub CLI 为例，也可使用 GitHub 网页提 PR。

```bash
git clone https://github.com/bihangchi9-creator/jinyi-hackathon-docs.git
cd jinyi-hackathon-docs
git fetch origin
git switch --track origin/feature/gameplay
git merge --ff-only origin/develop
```

若角色分支已有未合并工作，先读对应进度与 PR。最后一步不能快进时保留现场，由主写者合入最新 develop 并检查冲突。没有确定接手权时，可在独立检出目录从 `origin/develop` 建 `task/xueyu/stone-test`，仅写约定好的新文件。勿让多个会话同时切同一个工作目录的分支。

**完成任务以后**，主写者把结果记到个人 PROGRESS.md。只暂存本次文件，先检查再提交。下例仅展示一项进度更新。

```bash
git fetch origin
git add -- team/xueyu/PROGRESS.md
git diff --cached --stat
git diff --cached --check
python3 tools/check_scope.py --branch "$(git branch --show-current)" --base origin/develop
```

检查有误先处理。提交前看完整暂存差异、素材授权与实测记录。获本人授权后执行 `git commit -m "docs: 记录玩法试验结果"`。打开一个 PR 后，后续推送同一分支会更新它。先查[现有 PR](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/pulls)，避免重复。

**有团队仓写权限**，且 origin 指向团队仓：

```bash
git push -u origin HEAD
gh pr create -R bihangchi9-creator/jinyi-hackathon-docs --base develop --head "$(git branch --show-current)" --web
```

**无团队仓写权限**，得到本人授权后在网页上 [Fork](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/fork)，保持 origin 指向团队仓。已有个人 Fork 时直接用它。以下将个人仓添加为 mine，若已存在则核对地址后跳过添加。

```bash
me=$(gh api user --jq .login)
git remote add mine "https://github.com/$me/jinyi-hackathon-docs.git"
git push -u mine HEAD
gh pr create -R bihangchi9-creator/jinyi-hackathon-docs --base develop --head "$me:$(git branch --show-current)" --web
```

网页对照确认左边是团队仓 `develop`，右边是自己的分支。个人 Fork 的提交在 PR 发出后才进入团队巡查看板。若不方便 Fork，可将本次提交的 `git format-patch -1 --stdout` 输出经团队私有渠道交航驰，注明基线、分支、关联提交与验证方法。不要交包含密钥、私链或未获许可素材的补丁。

## 怎么让别人接手

直接在 PR 写清「要谁接、文件或资产 ID、入口与事件、成功和失败怎么试、依赖哪个 PR」。例如，舒然交一扇有转轴的门，雪玉按开合角度判定进度，李敏按触底事件播放一次声响，航驰实例化场景。不要四个人同时改主场景。

同步最新 `develop` 后，用相同操作重测。合并时保留原提交历史，角色分支留用。如 PR 来自 Fork，合并后的进度以团队 `develop` 为准。
