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
asset_id: "valley-understory"
owner: "hangchi"
version: "v001"
usage: "project"
source: "航驰世界组原创程序资产，使用 Godot 4.7.2 Standard、GDScript 与 Godot Shader。"
license: "本项目原创部分供团队用于本游戏。所引用的独立纹理按各自资产卡执行，原片不随附。公开发布由航驰确认。"
file: "06-game/world/groundcover/Understory.tscn"
---

# 风中草木

- 航驰负责接入。按土路、水位和树下密度分布草簇、芦穗、低矮植株。分块实例化，着色器用根尖权重、世界风向与玩家距离控制弯曲。
- 米制世界坐标，track 接受脚底位置。靠近石阶、木台、月门和水桥的地方使用植被排除区。
- 检查神道草沿、浅滩、月门和木台，已清除过道中央明显冒出的植株。零星草叶会与鞋面相交。
- 过程由 Codex 协助，现场指令和原始记录留在本地。未登记人工精修或公开发布。联调记录见[航驰进度](../../../../../team/hangchi/PROGRESS.md)。
