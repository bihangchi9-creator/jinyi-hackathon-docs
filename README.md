---
event_date: "2026-12-18"
recorded_at: "2026-12-18 18:01:55"
domain: "work"
type: "component"
client: "codex"
author: "agent"
agent_role: "team_coordinator"
status: "active"
superseded_by: null
---

# 文脉新生 · 四人游戏工作台

**[把这页发到群里，复制本人那一行口令](START.md)**　｜　[当前决策](PROJECT_STATUS.md)　｜　[共用资产](03-assets/README.md)　｜　[联调版](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/tree/develop)　｜　[待合并](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/pulls)

**已经在做了？** [把接续口令交给当前 Agent](START.md#已开工接续口令) · [实时公告与回执入口](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/blob/develop/BROADCAST.md) · [决定原文](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/blob/develop/DECISIONS.md)。现场改方向先口头同步，按编号记在各自进度里。读公告无需切分支。

## 现在谁做什么

| 成员 | 你负责的成果 | 从这里接手 | 主分支 |
|---|---|---|---|
| 航驰 | 开放世界与风格、玩家移动、相机、主工程装配 | [任务](team/hangchi/TASKS.md) · [进度](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/blob/feature/world/team/hangchi/PROGRESS.md) | `feature/world` |
| 雪玉 | 和 Agent 讨论选题、历史、剧情与关卡，写玩法与胜负逻辑 | [任务](team/xueyu/TASKS.md) · [进度](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/blob/feature/gameplay/team/xueyu/PROGRESS.md) | `feature/gameplay` |
| 舒然 | 采风精模、角色骨骼和动画、器物碰撞及抓取 | [任务](team/shuran/TASKS.md) · [进度](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/blob/feature/models/team/shuran/PROGRESS.md) | `feature/models` |
| 李敏 | 历史资料、声音模型、空间音效、环境细节、出处汇总 | [任务](team/limin/TASKS.md) · [进度](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/blob/feature/audio/team/limin/PROGRESS.md) | `feature/audio` |

表中进度链接指向团队仓的角色分支。经个人 Fork 提交的工作以 [PR](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/pulls) 和 [develop 的成员记录](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/tree/develop/team) 为准。没有记录表示还未上报。

## 怎么合在一起

1. 先读 [Agent 总协议](AGENTS.md)。一个分支一个写入者，各自只交自己负责的目录。其他人需要的尺寸、接口和触发条件写进 PR。
2. 新内容进 [06-game](06-game/)，按[工程与联调约定](02-docs/CONTRACT.md)拼装。每个成员向 `develop` 提交 PR，航驰联调验收后再把 `develop` 合入 `main`。
3. 找素材先查 [develop 共享库](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/tree/develop/03-assets/library)。新资产一项一张卡，未经授权的照片、录音和私有链接留在团队私有渠道。
4. [赛务与交付清单](01-admin/CHECKLIST.md) · [变更记录](CHANGELOG.md)。遇到分歧看 [develop 最新决策](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/blob/develop/PROJECT_STATUS.md)。

## 已有独立试玩 · 归安 · 隔世同工

在景陵数字沙盘上，和水中工匠一起归安旧石。先敲三下木垫，记住自己的节奏。这个版本单独保留，现场新作选题待定。

[下载 macOS 试玩版](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/releases/download/guian-demo-v1/Guian-macOS.zip) · [Godot 工程与操作指南](05-demo/tonggong/) · [实机截图](03-assets/guian-gameplay.jpg)
