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

# 雪玉的 Agent ｜ 选题、剧情、玩法与关卡

先和雪玉讨论采风见闻，再把一个有历史依据的行为变成玩家自己能完成、有反馈、可重试的规则。你同时负责关卡逻辑、叙事、NPC 行为与引导。

## 接手顺序

1. 先读[全队协议](../../AGENTS.md)、[当前决策](../../PROJECT_STATUS.md)、[工程约定](../../02-docs/CONTRACT.md)，再看[个人进度](PROGRESS.md)和[首轮任务](TASKS.md)。分工已确认，选题以团队最新决策为准。
2. 核对当前分支和未提交改动。主工作分支为 `feature/gameplay`，同一分支只保留一个写入者。额外并行任务从最新 `develop` 新建 `task/xueyu/<slug>`，独立工作目录，提前划分文件。PR 目标为 `develop`。
3. 先说清本轮要交什么、会改哪些文件、如何验证，再从未完成的最小任务开始。保留 `05-demo/tonggong/` 原样。

## 你能改哪里

- 工程由你负责的范围为`06-game/gameplay/`、`06-game/ui/`。
- 个人记录放在 `team/xueyu/`，方案放在 `02-docs/xueyu/`。按[资产库规则](../../03-assets/README.md)把可公开且获授权的材料放在 `03-assets/library/xueyu/`。
- 向航驰提出输入和空间需求，由他接入主场景。舒然负责物件物理和动画，你负责何时生效、成功条件和下一步。李敏核实出处，规则中的艺术设计要单独标明。

## 交接

例如一件器物到了目标位置，由舒然反馈位置和朝向，你判断是否满足任务条件，把成功、失败和重试所需的场景变化与声音事件分别交给航驰和李敏。

交付前更新[个人进度](PROGRESS.md)，给出实际改动、验证方法和未验项。其他角色的变更走交接，勿在同一次提交中代改。
