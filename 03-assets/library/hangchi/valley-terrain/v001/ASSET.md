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
asset_id: "valley-terrain"
owner: "hangchi"
version: "v001"
usage: "project"
source: "航驰世界组原创程序资产，使用 Godot 4.7.2 Standard、GDScript 与 Godot Shader。"
license: "本项目原创部分供团队用于本游戏。所引用的独立纹理按各自资产卡执行，原片不随附。公开发布由航驰确认。"
file: "06-game/world/terrain/Valley.tscn"
---

# 山谷地表与神道

- 航驰负责接入。用相同的米格高度生成地表、静态三角碰撞、青石铺路和小径权重。打散石板切角、缝隙与湿度，门前改成低台阶，南段预留断续的旧石路。
- 原点跟随 World，Y 向上，正面 −Z。脚底高度沿用 land.gd。底材依赖 valley-forrest-ground-01、valley-rock-path、valley-aerial-rocks-02、valley-rock-surface 和 valley-lichen-rock。
- 主路、侧路、南潭、北廊及北坡双向走通。修整亭下与前一道弯的坡度，在 north_steps.gd 中用不规则截面挤出四十级石阶，描绘磨损和断缝，沿用岩石表面与地衣贴图。连续地表供控制器行走，第 5 层供骨骼取样。坡度检测覆盖指定小径，边界岩坡仍需实测。
- 过程由 Codex 协助，现场指令和原始记录留在本地。未登记人工精修或公开发布。联调记录见[航驰进度](../../../../../team/hangchi/PROGRESS.md)。
