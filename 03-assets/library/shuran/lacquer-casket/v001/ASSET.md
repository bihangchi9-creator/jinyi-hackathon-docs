---
event_date: "2026-12-19"
recorded_at: "2026-12-19 01:57:16"
domain: "work"
type: "asset_record"
client: "codex"
author: "agent"
agent_role: "asset_librarian"
status: "active"
superseded_by: null
asset_id: "lacquer-casket"
owner: "shuran"
version: "v001"
usage: "project"
source: "本项目 2.1 取匣样件，Python 参数化构件与自制调色板，未使用外部模型或图片"
license: "舒然授权本批成果在该公开团队仓库交付，供《天衣·昨日之火》项目集成和验证"
file: "06-game/props/warden/Casket.glb"
---

# 朱漆铜饰匣与活动拉环

**登记**　shuran/lacquer-casket/v001 · 2026-12-19（北京时间）。舒然负责，Codex 辅助建模和技术整理。本项目 2.1 取匣样件，Python 参数化构件与自制调色板，未使用外部模型或图片。按舒然对本次可公开建模成果的明确授权登记。可在本项目内复制、修改、装配并随团队公开仓库分发。项目署名沿用团队约定，未约定额外署名条件，未授予其他项目独立再许可。模型比例和装饰为美术估算，历史依据待李敏复核。

**交付**　交航驰使用 `06-game/props/warden/Casket.tscn`。米制、Y 上、−Z 前、根缩放 1。随附 GLB 自带材质和纹理。场景、脚本、Godot 截图和预览使用同批授权。未附个人照片、采风原件或外链素材。

**制作**　Codex 辅助从角色动作样件拆出独立匣体，增加支脚、销轴和可转拉环。GDScript 驱动，未使用外部动作或动捕。

**规格**　合环时 0.304 × 0.144 × 0.207 米。根为持物对齐点，底面低 0.06852 米。LeftGrip、RightGrip 标示指根。RingPivot 绕 +X 转 0–75°。持物时停用盒碰撞。无骨架，无开盖动画。供雪玉读取 warden_ring 行程。

**验证**　Godot 4.7.2 空缓存导入和模块测试已通过。复测命令、挂点坐标、限制及预览见[航驰交接文档](../../../../../02-docs/shuran/HANDOFF.md)。正式关卡验收与设备性能待测。本卡与同版文件在同一提交，按 `git log -1 -- 03-assets/library/shuran/lacquer-casket/v001/ASSET.md` 查首次交付。
