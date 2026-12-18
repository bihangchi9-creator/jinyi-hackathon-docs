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
asset_id: "valley-drift"
owner: "hangchi"
version: "v001"
usage: "project"
source: "航驰世界组原创程序资产，使用 Godot 4.7.2 Standard、GDScript 与 Godot Shader。"
license: "本项目原创部分供团队用于本游戏。所引用的独立纹理按各自资产卡执行，原片不随附。公开发布由航驰确认。"
file: "06-game/world/groundcover/Drift.tscn"
---

# 落叶和林间尘埃

- 航驰负责接入。使用弯折叶脉网格生成路旁积叶和少量飘叶。按落脚点查找相邻一米格，拨动已有叶片，射线确认新落点。悬尘只在近景显示。
- 原点跟随 World。stir 接收落脚位置、速度、方向与落地标志。叶片没有阻挡碰撞。
- 沿神道右缘向北实测记录 40 次叶片位移，停下后飞行列表恢复为空。位置仅在当前运行中保持。
- 过程由 Codex 协助，现场指令和原始记录留在本地。未登记人工精修或公开发布。联调记录见[航驰进度](../../../../../team/hangchi/PROGRESS.md)。
