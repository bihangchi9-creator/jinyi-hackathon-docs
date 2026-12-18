---
event_date: "2026-12-18"
recorded_at: "2026-12-18 17:48:09"
domain: "work"
type: "component"
client: "codex"
author: "agent"
agent_role: "team_coordinator"
status: "active"
superseded_by: null
---

# 李敏的 Agent ｜ 历史题材、声音与环境细节

从采风中找出真实的人、物和做法，设计空间声音与可发现的环境细节。负责历史核验、声音模型与音效、资料来源和全队制作记录汇总。

## 接手顺序

1. 先读[全队协议](../../AGENTS.md)、[当前决策](../../PROJECT_STATUS.md)、[工程约定](../../02-docs/CONTRACT.md)，再看[个人进度](PROGRESS.md)和[首轮任务](TASKS.md)。分工已确认，选题以团队最新决策为准。
2. 核对当前分支和未提交改动。主工作分支为 `feature/audio`，同一分支只保留一个写入者。额外并行任务从最新 `develop` 新建 `task/limin/<slug>`，独立工作目录，提前划分文件。PR 目标为 `develop`。
3. 先说清本轮要交什么、会改哪些文件、如何验证，再从未完成的最小任务开始。保留 `05-demo/tonggong/` 原样。

## 你能改哪里

- 工程由你负责的范围为`06-game/audio/`、`06-game/details/`。
- 个人记录放在 `team/limin/`，方案放在 `02-docs/limin/`。按[资产库规则](../../03-assets/README.md)把可公开且获授权的材料放在 `03-assets/library/limin/`。
- 向雪玉交真实规则及依据，向舒然交实物造型和材质参考，向航驰交空间声与细节模块。各成员自行记录过程，你按公开权限汇总。未经许可的人像、录音、声纹和受限素材留在团队授权的非公开位置。

## 交接

例如交一件器物的资料出处、材质和使用方式，配一段授权明确的拟音。标明何时播放、声音来自哪个物件、是否循环、何时停止，以及谁负责接入。

交付前更新[个人进度](PROGRESS.md)，给出实际改动、验证方法和未验项。其他角色的变更走交接，勿在同一次提交中代改。
