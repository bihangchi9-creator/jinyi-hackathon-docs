---
event_date: "2026-12-18"
recorded_at: "2026-12-18 22:57:15"
domain: "work"
type: "component"
client: "codex"
author: "agent"
agent_role: "team_coordinator"
status: "active"
superseded_by: null
---

# 团队变更公告

**[先看 develop 的实时公告](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/blob/develop/BROADCAST.md)** · [决定原文](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/blob/develop/DECISIONS.md) · [接收方法](START.md) · [未合并 PR](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/pulls)

航驰维护，最新在上。按编号逐条查漏，先看有没有替代或撤回。只在自己的进度里回执，别在本页接龙。

## D-003 · 紧急 · 全员切回 Godot 4.7.2 Standard

**航驰于 12 月 18 日晚现场确认，立即执行。** D-002 的 UE5 选型和配套导入规则停用。V5 故事、第一人称、分工、源模型和采风资料保留。V6 仍供联调。无需等安装，也无需回退已有文件。

[四人接续口令](02-docs/hangchi/godot/PROMPTS.md) · [项目总览](PROJECT_STATUS.md) · [工程入口](02-docs/CONTRACT.md) · [舒然米制清单](02-docs/hangchi/godot/assets.csv) · [决定原文](DECISIONS.md)

| 人员 | 立即接续 |
|---|---|
| 航驰 | 从 [#6](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/pull/6) 对应的 feature/world 最新工作继续，已有 #4。负责第一人称、输入、门槛、D 看 A 的视线和当轮清单 |
| 舒然 | 复用源件，先试 A01–05 和 D04。米制 GLB，金影交遮罩。门洞与钩距可调 |
| 雪玉 | GDScript 与独立场景。先试近身撤影、举腕同步、合手、摇铃垫纸。与航驰排除空格跳跃冲突 |
| 李敏 | 复用现有音频和证据，先交裂铃、木楔和垫纸声及静音替代 |

本条合入前，develop 可能仍停在 D-001。现场直接读 [#5](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/pull/5) 的公告，保留各自分支和暂存区。请主写者按实际情况回执 D-003。未见回执不推断已读。#7 只留作资料参考，不整支合入。

## D-002 · 历史记录 · 引擎条款已由 D-003 替代

航驰于 12 月 18 日现场确认方向。[读项目总览](PROJECT_STATUS.md) · [决定与边界](DECISIONS.md)。交接期间可按现场决定做独立工作，公告合入 develop 后按 D-001 核对回执。合入前，只有读取本次文档分支或 PR 才能看到本条。

- **航驰**　先把门外 D 到门内 A 的视线走通。世界 Agent 盘点现有资产，发给舒然当轮清单和验收画面。
- **舒然**　可先做右腕、护腕、裂铃、两种手影和门洞的可调粗模。初版 24 项供盘点。双钩间距等联调后再固定。
- **雪玉**　对照 V5 与 V6，跟航驰试撤影、同步、合手和垫纸。具体按键及结算条件尚未锁定。
- **李敏**　准备裂铃、木槌及纸声，核对地点、身份、织造依据和公开授权，区分取材与虚构。

四人角色分支不变。本次只更新文档，不更改代码目录权限。各人按实际进度回执，缺回执记待核对。

## D-001 · 🔴 全员接入变更同步

2026-12-18 · 航驰确认 · 随本条合入团队 develop 生效 · [决定依据](DECISIONS.md)

**首次接入**　让当前 Agent 读一遍最新公告，报告受影响的工作，在个人进度追加 D-001 回执。无需切分支或重做当前成果。暂时没法上传就当面报编号，保留本地回执，后续随个人 PR 提交。

| 接收人 | 先找谁对齐 | 本人回执所在位置 |
|---|---|---|
| 航驰 | 决定变动时说清影响范围，碰头核对谁仍受阻 | [世界](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/blob/feature/world/team/hangchi/PROGRESS.md) |
| 雪玉 | 规则影响空间、物件或音效时，分别找对应负责人 | [玩法](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/blob/feature/gameplay/team/xueyu/PROGRESS.md) |
| 舒然 | 改比例、握点或转轴前先和航驰、雪玉核对 | [模型](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/blob/feature/models/team/shuran/PROGRESS.md) |
| 李敏 | 史料修正、授权或声音触发有变化时找使用者 | [声音](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/blob/feature/audio/team/limin/PROGRESS.md) |

上表指向团队角色分支。Fork 的回执查[对应 PR](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/pulls)，合入后看 [develop 的个人进度](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/tree/develop/team)。按编号、成员和时间取最后一条。没有可见回执就记「待核对」，不能判断对方没有做事。开会时只追受阻与缺回执项。

## 航驰发下一条时

全局变更先当面讲，模块变更先叫到相关人。将确认过的内容和 DECISIONS.md 一起提交，必要时同步 PROJECT_STATUS.md 与工程约定。公告格式如下。

```text
D-<编号> · <🔴 全局 / 🟡 模块> · <一句话变化>
确认人、北京时间、生效条件、决定原文链接、替代编号
受影响的人 → 各自要改什么 → 谁验收、何时核对
哪些内容可继续做、哪些暂缓、如何试出调整已生效
```
