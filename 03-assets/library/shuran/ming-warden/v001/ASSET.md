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
asset_id: "ming-warden"
owner: "shuran"
version: "v001"
usage: "project"
source: "本项目守陵人 2.1，原创参数化网格、蒙皮和程序关键帧，OpenAI 图像生成辅助虚构角色的服饰与脸部纹理"
license: "舒然授权本批成果在该公开团队仓库交付，供《天衣·昨日之火》项目集成和验证"
file: "06-game/models/warden/Warden.glb"
---

# 守陵人、服饰和动作

**登记**　shuran/ming-warden/v001 · 2026-12-19（北京时间）。舒然负责，Codex 辅助建模和技术整理。本项目守陵人 2.1，原创参数化网格、蒙皮和程序关键帧，OpenAI 图像生成辅助虚构角色的服饰与脸部纹理。按舒然对本次可公开建模成果的明确授权登记。可在本项目内复制、修改、装配并随团队公开仓库分发。项目署名沿用团队约定，未约定额外署名条件，未授予其他项目独立再许可。模型比例和装饰为美术估算，历史依据待李敏复核。

**交付**　交航驰使用 `06-game/models/warden/Warden.tscn`。米制、Y 上、−Z 前、根缩放 1。随附 GLB 自带材质和纹理。场景、脚本、Godot 截图和预览使用同批授权。未附个人照片、采风原件或外链素材。

**制作**　依舒然的鼻形和步态反馈重塑网格，调整眼睑、脚掌和双手轨迹。生成图像的具体模型版本未记录。使用 Python 与 NumPy、SciPy 导出，Blender 用于源件编辑。已把朝向烘入网格、绑定矩阵与动画，修正耳部退化面和取匣前的下沉。

**规格**　Idle 第 0 帧约 0.639 × 1.831 × 0.617 米，含盔缨，原点在两脚之间地面。37 骨、8 段动作，60 Hz，5 材质、3 张 PNG。Relic 驱动 RelicSocket。DoorPose 复用同一个 GLB 试装 A 点右腕和握点。没有玩家碰撞。

**验证**　Godot 4.7.2 空缓存导入和模块测试已通过。复测命令、挂点坐标、限制及预览见[航驰交接文档](../../../../../02-docs/shuran/HANDOFF.md)。正式关卡验收与设备性能待测。本卡与同版文件在同一提交，按 `git log -1 -- 03-assets/library/shuran/ming-warden/v001/ASSET.md` 查首次交付。
