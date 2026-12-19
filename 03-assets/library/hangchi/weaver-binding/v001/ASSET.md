---
event_date: "2026-12-19"
recorded_at: "2026-12-19 06:59:00"
domain: "work"
type: "asset_record"
client: "codex"
author: "agent"
agent_role: "asset_record"
status: "active"
superseded_by: null
asset_id: "weaver-binding"
owner: "hangchi"
version: "v001"
usage: "project"
source: "航驰在本工程内制作的临时织女形象与交领衣装"
license: "本项目内可使用、修改及随团队仓库分发"
file: "06-game/integration/embers/weaver.gd"
---

# 织女的交领与视线

大殿内的红衣女子由原有角色节点带动。迎面交谈时，她抬眼看向玩家。压火时目光移向火舌。衣襟从肩背折向身前，在腰带下收住。

- Codex 用 Godot 4.7.2、GDScript 和着色器生成[外衣](../../../../../06-game/integration/embers/weaver.gd)、[头面](../../../../../06-game/integration/embers/weaver_head.gd)和头发。用九个近身视角修正转头、领口和肩部接缝。领口沿衣身按米制距离插值，里衣采用灰青布，在背光和火场中均要与脖颈分开。
- [织边](../../../../../06-game/integration/embers/weaver_coat.gdshader)随褶线转向。细丝小于一个像素时降低纹理对比。纹样是本项目自绘的素边。未使用外部人像、扫描、服饰源文件或帝王章纹。服装与人物为虚构案件的创作推演。
- 替换时保留身体、头部及双手持布锚点，约定见[联调说明](../../../../../02-docs/hangchi/EmbersTeam.md)。[近身与去回测试](../../../../../06-game/integration/tests/tailoring.gd)核对同一时刻的手、脸、视线和表情。[压火测试](../../../../../06-game/integration/tests/pressure.gd)另核对手指、织样与地面。
