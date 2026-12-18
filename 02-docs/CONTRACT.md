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

# D-003 · Godot 4.7.2 Standard 工程交接

**开发入口是 [feature/world 的 06-game](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/tree/feature/world/06-game)。** 入口文件为 [project.godot](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/blob/96bea8a980aa1dd4ecc787eb14e1a1b6a352eabe/06-game/project.godot)，启动场景为 [Main.tscn](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/blob/96bea8a980aa1dd4ecc787eb14e1a1b6a352eabe/06-game/Main.tscn)。如果只看文档分支，或 develop 尚未纳入 #6，就不会看到这一版完整工程。不要在空目录新建同名项目。

- [#6](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/pull/6) 的 `96bea8a` 已包含 [#4](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/pull/4) 的 `fd96b45`。保留最新代码与本地改动。旧工程说明中的“仅供回退”由 D-003 替代。#7 旧引擎工程暂停，只复用已授权的参考图、源模型和动作设计。
- 玩法按[项目总览](../PROJECT_STATUS.md)。工程名《松风入阙》是现有世界原型。独立试玩《归安·隔世同工》留在 `05-demo/`。新作《天衣·昨日》仍需实际串关。
- 统一以米为单位，Y 向上，−Z 入殿，+X 向右。按实际门槛校准局部原点，不能把旧坐标直接用到山谷世界。以 1 米标尺和 1.75 米人形验证。静物根缩放归一，骨骼导出保留绑定，活动件分轴。见[舒然交接](hangchi/godot/SHURAN.md)。

## 已有接口与分工

以 [integration/main.gd](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/blob/96bea8a980aa1dd4ecc787eb14e1a1b6a352eabe/06-game/integration/main.gd) 和 [contact.gd](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/blob/96bea8a980aa1dd4ecc787eb14e1a1b6a352eabe/06-game/integration/contact.gd) 为核验依据。以下路径相对 `06-game/`。插槽可用不代表队友模块已交付。

| 负责人 | 目录与接入方式 | 本轮动作 |
|---|---|---|
| 航驰 | `world/`、`player/`、`integration/`、工程入口与配置。现有 World、Player、Modules、Contact、Feedback | 复用 [Hall](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/blob/96bea8a980aa1dd4ecc787eb14e1a1b6a352eabe/06-game/world/architecture/Hall.tscn)，接第一人称、门槛、统一输入、真实射线和碰撞。主场景只有一个写入者 |
| 舒然 | `models/`、`props/`。独立 GLB 或包装场景，向航驰提供握点、转轴、动作区间和标尺 | 首批 A01–05、D04。可操作节点由航驰注册。遮罩和腕骨复用，门洞可调 |
| 雪玉 | `gameplay/`、`ui/`。独立 PackedScene 交给航驰挂到 `trial_scene`，可选 `bind_world(main, play_area, player)` | GDScript 处理阶段、重试、提示，读 `state_changed(id, value)` 与物件实际接触。按需要发 `resolved(id, success)`，防止重复结算 |
| 李敏 | `audio/`、`details/`。交独立场景，航驰通过 `audio_scene`、`detail_scene` 接入 | 复用已存在的脚步事件。为铃、木楔和纸确定触发、取消与停止，新的事件名由双方对齐 |

## 容易撞车的三处

1. **输入。** 0.5.2 用 E 操作样件、空格跳跃、V 切视角。V6 建议左键回拨、空格举腕，尚未定案。由航驰统一处理，第一人称剧情中不能一次按键同时跳跃和摇铃。
2. **距离。** 现有 Contact 从胸口计算近身距离，上限 1.55 米，并检查视线。门外 D 需要看见门内 A。可在 D 试近处绳尾 T 驱动远端撤影，不直接把所有物件改为远距可抓。对位、木楔承重、人物跨门都要实测。
3. **取消。** 现有目标实现 `operate(phase, value, dt)`，阶段为 pressed、held、released。当前 `clear()` 也会发 released。新增互动前，先区分失焦、暂停、离开范围和主动松手。取消不能算正确回梭或放手结算。旧铜环仅验证旋转，滑环与双挂点另接。

## 独立复现原型

仅在需要单独验证基线时用以下命令。选一个不存在的兄弟目录。不切换或清空正在开发的工作区。

```bash
git fetch --no-tags --no-write-fetch-head https://github.com/bihangchi9-creator/jinyi-hackathon-docs.git refs/heads/feature/world:refs/jinyi/world-review &&
git worktree add --detach ../jinyi-world-review 96bea8a980aa1dd4ecc787eb14e1a1b6a352eabe &&
godot --headless --path ../jinyi-world-review/06-game --import &&
godot --headless --path ../jinyi-world-review/06-game --script res://integration/tests/check_world.gd --quit-after 300 &&
godot --path ../jinyi-world-review/06-game
```

旧版检查只覆盖世界基线。新作须另用真实键鼠验证撤影后暗手仍在、任意停顿同步、走近合手、今天垫纸以及错误输入可重试。按[现场清单](../01-admin/CHECKLIST.md)保留测试版本与证据。只提交本次源文件、必要导入记录和 UID，不提交 .godot 缓存。

## 合并与回退

1. 先合无外部依赖的场景、输入和模型占位，再合独立玩法及音效，最后接主场景。每合一次重查余下 PR 的文件重叠、基线和 CI。重复使用角色分支时保留提交祖先关系。
2. 航驰从干净的 `develop` 运行。用真实键鼠尝试远处操作、对准操作、操作失败、重试成功、退出重进。验证无穿墙、无重复触发、无残留状态。记录提交号、设备、操作、结果与未验项。
3. 出错先留复现步骤。用新的修复或回退 PR 处理，禁强推覆盖。只有通过整体验收的 `develop` 才能由航驰提到 `main`。不自动发布 Release。
4. 目录检查只验证改动范围、部分公开风险和卡片格式。它无法证明身份、版权、实机手感或内容准确。遇到未获信任的 PR，先看差异再决定是否运行。
