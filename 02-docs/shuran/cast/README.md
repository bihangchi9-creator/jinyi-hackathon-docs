---
event_date: "2026-12-19"
recorded_at: "2026-12-19 11:32:45"
domain: "work"
type: "proposal"
client: "codex"
author: "agent"
agent_role: "shuran_asset_handoff"
status: "proposed"
superseded_by: null
---

# 舒然交付的三位角色

![Godot 独立试放，左为织女候选，中为工匠，右为当代儿童](front.png)

[侧面检查](side.png) · [场景与模型](../../../06-game/models/shuran_cast/)

这是独立试放，尚未替换主线人物。三份源件由舒然提供，使用 Tripo，保留原 4K 贴图及骨骼层级。红衣女子依据当前形象暂配织女。主程接入时只取 `06-game/models/shuran_cast/` 整个目录，包含 GLB、导入参数和场景。请勿用该分支覆盖正在开发的关卡。

| 接入顺序建议 | 场景入口 | 游戏高度 | 验收动作 |
|---|---|---|---|
| 1 · [工匠](../../../03-assets/library/shuran/cast-carpenter/v001/ASSET.md) | `Carpenter.tscn` | 1.73 m | 抡槌时握点贴合，躲梁后沿原路径撤离 |
| 2 · [当代儿童](../../../03-assets/library/shuran/cast-visitor/v001/ASSET.md) | `Visitor.tscn` | 1.34 m | 走到记录台，双脚踩稳，右手指向原图 |
| 3 · [织女候选](../../../03-assets/library/shuran/cast-weaver/v001/ASSET.md) | `Weaver.tscn` | 1.62 m | 抓布、压火、后退和回放时双手始终贴合布边 |

## 航驰接入建议

以本次核对的本机游戏工程为准。以下集成文件由主程维护，可能尚未进入团队 develop。

- 先在独立场景实例化 `res://models/shuran_cast/Carpenter.tscn`。三份场景都以双脚之间的地面为原点，根缩放为 1，+Y 向上、−Z 朝前。织女和儿童的场景预置了放下双臂的站姿。直接导入 GLB 会使用模型绑定姿势。
- 保留 `integration/embers/stage.gd` 的角色根、碰撞、对话、声源和回放时钟。新人物作为独立视觉子节点。旧角色局部前方是 +Z，挂在旧根下时只绕 Y 转半圈，并抵消旧根的统一缩放。当前织女、工匠、儿童父缩放分别为 0.91、0.97、1.18。若使用同级、等比为 1 的新节点，则无需抵消。
- 从实例的 `Visual/Rig/Body/Armature/Skeleton3D` 以名称找骨。三人各 41 骨，保留 Twist 层级。记录场景初始姿势，按旧动作的世界空间目标转换到骨架空间，每帧从基准姿势求解，暂停和回拨不累加。无动画片段、指骨、碰撞和自动播放脚本。保留原手部目标，避免显示双手或双层衣物。
- 工匠沿用 `grounds/company.gd` 的持槌点和撤离路径，核对 `work_coat.gd` 旧袖口。儿童沿用 `tomorrow.gd` 的 Visitor、pointer 与 `visitor_step.gd` 的落脚点，抬指特写需要程序手形或局部手部适配。织女沿用 `sample.gd`、`sleeves.gd`、`stance.gd` 的布边、手腕和腿部目标。逐个切换外观，保留原外观回退路径。
- 每个角色至少检查一次主流程动作和一次重新进入或回拨，确认道具、人物与事件保持同步。主程无需重做任务状态、输入或镜头。

## 已验证范围

2026-12-19 使用 Godot 4.7.2 在独立空缓存工程导入三份场景。检查根变换、脚底、身高、纹理和骨骼，右上臂转动 0.3 弧度后手腕位置发生变化，复位回到起点。正侧面图来自同一组场景的 Metal 实机渲染。主线动画重定向、正式关卡和导出包仍待航驰联调。
