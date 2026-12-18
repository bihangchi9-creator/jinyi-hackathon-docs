---
event_date: "2026-12-18"
recorded_at: "2026-12-18 21:11:36"
domain: "work"
type: "component"
client: "codex"
author: "agent"
agent_role: "asset_record"
status: "active"
superseded_by: null
asset_id: "tianyi-hall-reference"
owner: "hangchi"
version: "v001"
usage: "reference"
source: "团队原创《松风入阙》Godot 4.7.2 正殿程序几何试导"
license: "团队原创，随本次交接公开作项目参考，未另授通用许可"
file: "03-assets/library/hangchi/tianyi-hall-reference/v001/Hall.glb"
---

# 正殿几何参考 v001

[下载 Hall.glb](Hall.glb) · [舒然任务单](../../../../../02-docs/hangchi/tianyi/SHURAN.md) · [Godot 源场景快照](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/blob/fd96b454326583ee6534eb8a709077826761073e/06-game/world/architecture/Hall.tscn)

航驰团队在现场用程序生成。Agent 从 12 月 18 日约 20:52 的独立副本用 Godot 导出，保留几何，不含采风原图。稍后的快照用于追溯场景结构，两版未作逐顶点比对。供舒然搭门洞、航驰对照轮廓。造型与尺度属美术试验，未经史实测绘。

- 9,584,664 字节 · SHA-256 `c68d64d1a4f1cd3d38e73396769b34b4a0edd48ce21abafaf55e04b707a5e055`。
- GLB 米制、Y 向上，平台中心附近为原点。15 组网格，107,706 三角形，带法线、顶点色和 UV。11 个材质槽，无贴图，Godot 着色效果需要重做。源引擎回读有 75 个碰撞形状，UE 导入、材质及碰撞均未验。
- 导入副本，量 1 m 标尺在 UE 是否为 100 cm。先找入口，转到朝 −X，再将门槛中点移到零点。按材质分组的模型没有可直接驱动的手柄。分离门挡、梁、屋面与柱础，重设轴心和简碰撞。关闭参考壳的碰撞，避免双重阻挡。
