---
event_date: "2026-12-18"
recorded_at: "2026-12-18 18:41:00"
domain: "work"
type: "component"
client: "codex"
author: "agent"
agent_role: "asset_record"
status: "active"
superseded_by: null
asset_id: "court-pavilion"
owner: "hangchi"
version: "v001"
usage: "project"
source: "航驰世界原型，Codex 现场编写 GDScript 及材质，共用院落程序集。"
license: "团队本项目原创，限本项目使用。未引入第三方资产，公开发布由航驰决定。"
file: "06-game/world/architecture/Pavilion.tscn"
---

# 东山六角亭原型

- 航驰接入。供登山后回望大殿和水面使用，取古建六角亭形式作空间试验。未指称具体史迹，造型与尺度为游戏推想。
- 米制，整体落地原点。山顶实例保持单位变换，放置于地表后，顶部中心点为本地 Lookout（0, 0.15, 0）。基底外接圆半径 3.49 米，平台以收边石坡接地。亭柱避开朝向 -X 和偏西的 +Z 视线，东侧设固定短榻。
- 生成式网格与程序着色，无贴图原件。与 court-hall 共用 fabric.gd、joinery.gd、courtyard.gdshader、grain.tres 和主工程 mesh_kit.gd。
- Godot 4.7.2 运动胶囊独立测试通过，0.32 米半径、1.75 米高，四条路线均能进出，东侧短榻能阻挡。本地保留评审机位画面。主工程山路上的完整走线由航驰统一记录。
- 增设由 ledge.gd 生成的木栈道与围栏。Pavilion/Ledge/Vista 点位于局部 (−1, 0, 8)，木面与亭面平接，玩家可以自行走到尽头回望神道和正殿。
