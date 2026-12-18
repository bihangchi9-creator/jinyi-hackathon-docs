---
event_date: "2026-12-18"
recorded_at: "2026-12-18 19:38:48"
domain: "work"
type: "component"
client: "codex"
author: "agent"
agent_role: "asset_record"
status: "active"
superseded_by: null
asset_id: "valley-rocks"
owner: "hangchi"
version: "v001"
usage: "project"
source: "航驰世界组原创程序资产，使用 Godot 4.7.2 Standard、GDScript 与 Godot Shader。"
license: "本项目原创部分供团队用于本游戏。所引用的独立纹理按各自资产卡执行，原片不随附。公开发布由航驰确认。"
file: "06-game/world/terrain/Outcrops.tscn"
---

# 林石与岸边砾石

- 航驰负责接入。制作七类风化岩体，依照坡沿与水岸散布。碎石共用低面数网格，按空间分组剔除。高岩保留凸包碰撞，潜在水下的碎石压至河床附近。
- 在 World 原点装配，populate 接收树根坐标。底材依赖 valley-rock-surface、valley-lichen-rock、valley-aerial-rocks-02。
- 复查 Z 约 20 的涉水通路，移开造成夹缝的东岸石组后已能横穿。局部凸包仍略宽于表面。
- 过程由 Codex 协助，现场指令和原始记录留在本地。未登记人工精修或公开发布。联调记录见[航驰进度](../../../../../team/hangchi/PROGRESS.md)。
