---
event_date: "2026-12-19"
recorded_at: "2026-12-19 07:39:00"
domain: "work"
type: "asset_record"
client: "codex"
author: "agent"
agent_role: "asset_record"
status: "active"
superseded_by: null
asset_id: "work-coat"
owner: "hangchi"
version: "v001"
usage: "project"
source: "航驰在本项目内制作的工匠临时角色、袖片与手部"
license: "本项目内可使用、修改及随团队仓库分发"
file: "06-game/integration/embers/work_coat.gd"
---

# 东架工匠的衣袖和垂手

工匠在工作台侧面站立，右手靠近腰带，左手自然下垂。肩、肘和袖口共用连续布面，布边有两道压线。衣色、版型和站姿为游戏中的创作推演。

- Codex 在 Godot 4.7.2 中用 GDScript 接入[工匠衣袖](../../../../../06-game/integration/embers/work_coat.gd)，按实机角度调整肩线、肘部褶皱、袖口压线和手指弯曲。工匠有自己的[素布材质](../../../../../06-game/integration/embers/work_coat.gdshader)，与织女共用[袖片形变](../../../../../06-game/integration/embers/sleeve_cut.gdshaderinc)。未引入外部贴图、照片或人像。
- 左手复用工程内的[手形和骨骼](../../../../../06-game/player/hand.gd)，挂在工匠的 LeftArm 局部坐标 (0.039, −0.496, 0.119) 米。仅此角色隐藏旧的椭球手和分段袖筒。保留右腕和肘锚点，玩家及门内守陵人仍使用各自的部件。
- 交付精细角色后，保留工作台、工匠交互碰撞和原地朝向，停用临时衣装。用[工匠专项测试](../../../../../06-game/integration/tests/workman.gd)从五个站位观察，复核手袖接点、东架回忆、口供及案卷记录。
