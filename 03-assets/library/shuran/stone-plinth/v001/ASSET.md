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
asset_id: "stone-plinth"
owner: "shuran"
version: "v001"
usage: "project"
source: "本项目 2.1 石台，Python 参数化分层石作与自制调色板，未使用外部模型或图片"
license: "舒然授权本批成果在该公开团队仓库交付，供《天衣·昨日之火》项目集成和验证"
file: "06-game/props/warden/Plinth.glb"
---

# 取匣石台

**登记**　shuran/stone-plinth/v001 · 2026-12-19（北京时间）。舒然负责，Codex 辅助建模和技术整理。本项目 2.1 石台，Python 参数化分层石作与自制调色板，未使用外部模型或图片。按舒然对本次可公开建模成果的明确授权登记。可在本项目内复制、修改、装配并随团队公开仓库分发。项目署名沿用团队约定，未约定额外署名条件，未授予其他项目独立再许可。模型比例和装饰为美术估算，历史依据待李敏复核。

**交付**　交航驰使用 `06-game/props/warden/Plinth.tscn`。米制、Y 上、−Z 前、根缩放 1。随附 GLB 自带材质和纹理。场景、脚本、Godot 截图和预览使用同批授权。未附个人照片、采风原件或外链素材。

**制作**　Codex 辅助从演示模型拆出固定器物，建立三段简化盒碰撞、站位与放置坐标。独立静态网格，不含骨骼或动作。

**规格**　0.396 × 0.959 × 0.324 米。根为底心，Seat 高 1.02778 米，Stance 在本地 +Z 0.66667 米。供航驰作为独立取物台，不能替代正殿固定柱础。

**验证**　Godot 4.7.2 空缓存导入和模块测试已通过。复测命令、挂点坐标、限制及预览见[航驰交接文档](../../../../../02-docs/shuran/HANDOFF.md)。正式关卡验收与设备性能待测。本卡与同版文件在同一提交，按 `git log -1 -- 03-assets/library/shuran/stone-plinth/v001/ASSET.md` 查首次交付。
