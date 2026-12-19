---
event_date: "2026-12-19"
recorded_at: "2026-12-19 05:39:00"
domain: "work"
type: "asset_record"
client: "codex"
author: "agent"
agent_role: "asset_record"
status: "active"
superseded_by: null
asset_id: "tomorrow-visitor"
owner: "hangchi"
version: "v001"
usage: "project"
source: "航驰在本项目内用 Godot 4.7.2 和 GDScript 制作的虚构参观者"
license: "本项目内可使用、修改及随团队仓库分发"
file: "06-game/integration/embers/visitor.gd"
---

# 尾声的参观者

黄衣孩子从铺地走近护绳，停在绳外，指向复原图。这个角色是今日定陵场景的虚构访客。形象不取自真人，没有使用照片、扫描或外部动作库。

- [visitor.gd](../../../../../06-game/integration/embers/visitor.gd) 和 [portrait.gdshader](../../../../../06-game/integration/embers/portrait.gdshader) 生成头面、眼睑、发束和衣袖。与织女共用的袖面着色器仅在外套分支内改变布色与纹理。
- [visitor_step.gd](../../../../../06-game/integration/embers/visitor_step.gd) 按石面位置规划六步，双腿各用一套骨架，脚掌着地后固定，抬脚时转向。鞋面和布裤随骨架移动。
- [tomorrow.gd](../../../../../06-game/integration/embers/tomorrow.gd) 用乙页火纹作注视和指向目标。右手食指末节与指尖的连线应穿过纹样，手臂、视线和标题都要让开护绳结。
- 验证用 [footing.gd](../../../../../06-game/integration/tests/footing.gd) 和 [morning.gd](../../../../../06-game/integration/tests/morning.gd)。复看系绳、孩子走近和结局三处，既要看脚底，也要检查从玩家眼位能否追到火纹。由 Codex 编写几何和动作，按实机截图与离地距离修正。
