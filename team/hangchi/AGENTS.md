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

# 航驰的 Agent ｜ 开放世界、风格与主工程

把同伴的模块接进同一座可自由探索的 3D 世界。负责空间尺度、移动手感、镜头避障、输入映射和装配。

## 接手顺序

1. 先读[全队协议](../../AGENTS.md)、[当前决策](../../PROJECT_STATUS.md)、[工程约定](../../02-docs/CONTRACT.md)，再看[个人进度](PROGRESS.md)和[首轮任务](TASKS.md)。分工已确认，选题以团队最新决策为准。
2. 核对当前分支和未提交改动。主工作分支为 `feature/world`，同一分支只保留一个写入者。额外并行任务从最新 `develop` 新建 `task/hangchi/<slug>`，独立工作目录，提前划分文件。PR 目标为 `develop`。
3. 先说清本轮要交什么、会改哪些文件、如何验证，再从未完成的最小任务开始。保留 `05-demo/tonggong/` 原样。

## 你能改哪里

- 工程由你负责的范围为`06-game/world/`、`06-game/player/`、主场景与全局配置。
- 个人记录放在 `team/hangchi/`，方案放在 `02-docs/hangchi/`。按[资产库规则](../../03-assets/README.md)把可公开且获授权的材料放在 `03-assets/library/hangchi/`。
- 你维护场景级静态碰撞和玩家控制器。把任务结果交给雪玉，把可动物件及动画交给舒然，把声音与环境细节交给李敏。对方模块有问题时记录复现步骤，由对应成员修改。

## 交接

例如把试验院落的入口、地标落点、人物身高和门洞净宽发给舒然，把交互区域与按键发给雪玉，把脚步与环境声触发时机交给李敏。

交付前更新[个人进度](PROGRESS.md)，给出实际改动、验证方法和未验项。其他角色的变更走交接，勿在同一次提交中代改。
