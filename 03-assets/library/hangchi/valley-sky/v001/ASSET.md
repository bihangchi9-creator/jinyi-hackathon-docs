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
asset_id: "valley-sky"
owner: "hangchi"
version: "v001"
usage: "project"
source: "航驰世界组原创程序资产，使用 Godot 4.7.2 Standard、GDScript 与 Godot Shader。"
license: "本项目原创部分供团队用于本游戏。所引用的独立纹理按各自资产卡执行，原片不随附。公开发布由航驰确认。"
file: "06-game/world/sky/Atmosphere.tscn"
---

# 松风三时光照

- 航驰负责接入。设计三套日照、色温和雾密度，程序噪声生成缓慢移动的云层。由镜头位置控制入殿后的曝光适应，保留实时方向光阴影。
- 挂在 World，包含唯一主日光。set_hour 接收 0、1、2。set_economy 由主场景统一调用。
- 同一玩家位置和镜头在 Metal 上比较，默认暂用午后。晨雾与斜阳可随时切换，光色为艺术设定。
- 过程由 Codex 协助，现场指令和原始记录留在本地。未登记人工精修或公开发布。联调记录见[航驰进度](../../../../../team/hangchi/PROGRESS.md)。
