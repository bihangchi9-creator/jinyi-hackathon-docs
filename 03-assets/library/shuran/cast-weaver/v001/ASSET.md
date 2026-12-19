---
event_date: "2026-12-19"
recorded_at: "2026-12-19 11:32:45"
domain: "work"
type: "asset_record"
client: "codex"
author: "agent"
agent_role: "shuran_asset_handoff"
status: "active"
superseded_by: null
asset_id: "cast-weaver"
owner: "shuran"
version: "v001"
usage: "project"
source: "舒然交付的项目角色 GLB，源文件标记 Beijing VAST / Tripo AIGC，具体版本未提供"
license: "依项目负责人本次公开入仓指示交付团队游戏版，限本项目联调使用。第三方工具具体授权条款未随文件提供，不作单独再许可。"
file: "06-game/models/shuran_cast/Weaver.glb"
---

# 红衣女子（织女候选）

舒然制作，航驰负责装配。红衣造型按现有剧情暂配织女，角色名供联调。保留抓布、压火和回溯。服饰和身高按游戏表现估算，造型史实待复核。参赛素材清单沿用团队署名，另行发行前核对生成工具的授权记录。

使用 gltfpack 1.3 减面，再按米制转换坐标、关节和逆绑定矩阵。游戏版 5.00 MiB，99,114 三角面，单材质，内嵌 4096 × 4096 JPEG 与源贴图字节一致。未上传大体积源件。

使用 `res://models/shuran_cast/Weaver.tscn` 试放，脚底位于地面，+Y 向上、−Z 向前，净场景高度约 1.62 米。41 个骨骼节点，32 个蒙皮关节，无动画片段和独立指骨。手部定位参考 `L_Hand` 与 `R_Hand`，道具握点需配合动作校准。

Godot 4.7.2 空缓存导入、右臂转动与复位、正侧面显示已验证。主线合场、动作接触和目标设备性能尚未验证。[交接和实机预览](../../../../../02-docs/shuran/cast/README.md)与模型在同一提交。
