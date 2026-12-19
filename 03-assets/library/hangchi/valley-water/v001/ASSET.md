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
asset_id: "valley-water"
owner: "hangchi"
version: "v001"
usage: "project"
source: "航驰世界组原创程序资产，使用 Godot 4.7.2 Standard、GDScript 与 Godot Shader。"
license: "本项目原创部分供团队用于本游戏。所引用的独立纹理按各自资产卡执行，原片不随附。公开发布由航驰确认。"
file: "06-game/world/water/Shallows.tscn"
---

# 浅湾与泉潭水面

- 航驰负责接入。按地形盆地裁剪两片水面。结合深度折射、屏幕空间反射、风浪和岸线过渡。每次水中实脚步将世界落点写入八组衰减波和水滴的循环缓存。
- 水位 1.45 米，原点跟随 World。disturb 接受位置、速度和落地标记。轻量档省去屏幕空间追踪。
- 实测桥面、步入浅水、跳落和穿过浅湾。屏幕外及被遮挡的景物不保证有完整镜像。
- 过程由 Codex 协助，现场指令和原始记录留在本地。未登记人工精修或公开发布。联调记录见[航驰进度](../../../../../team/hangchi/PROGRESS.md)。
