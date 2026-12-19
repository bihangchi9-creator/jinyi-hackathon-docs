---
event_date: "2026-12-19"
recorded_at: "2026-12-19 08:46:00"
domain: "work"
type: "asset_record"
client: "codex"
author: "agent"
agent_role: "asset_record"
status: "active"
superseded_by: null
asset_id: "embers-interface"
owner: "hangchi"
version: "v001"
usage: "project"
source: "项目原创，Codex 以 SVG 路径和 Godot 4.7.2 程序绘制"
license: "供本项目使用、修改和随游戏与团队仓库分发"
file: "06-game/integration/embers/ui/signature.svg"
---

# 天衣字标、裂铃、织样与案卷纸

[界面目录](../../../../../06-game/integration/embers/ui/)中的「天衣」字标、方印和裂铃用 SVG 路径设计。衣摆的一笔接出金线，时间、留影和已核实的事实分别由线结、影像和朱印表示。牌记与纸册均为游戏叙事设计，不对应历史出土物。

- Codex 以 GDScript 编写[材质生成程序](../../../../../06-game/integration/tests/silk_materials.gd)，将字标、印记的轮廓制成带缺墨的透明图，尺寸分别为 1500 × 720、180 × 250。保留矢量原稿。用固定种子的纤维、帘纹、经纬线生成 948 × 1100 的纸张和 512 × 512 的织物。无需联网或外部图像模型。
- [织样](../../../../../06-game/integration/embers/ui/shuttle.gd)的火章沿用项目[织物轮廓](../../../../../06-game/integration/doorway/fire_pattern.gd)，山与日另绘。纹样由水平回纬线填充。纸册照片来自玩家当时的三维镜头，未叠入界面字样。
- 取自[中文字体](../../source-han/v001/ASSET.md)的副题与正文按字体许可分发。音效沿用工程合成的纸声、拨弦与木梭声。未引入付费图标、扫描古籍、实物照片或其他游戏素材。
- 默认以 1920 × 1080 取景。[实机输入测试](../../../../../06-game/integration/tests/filament.gd)核对留影、移灯、章纹选择、错误回梭和案卷复验。[画幅测试](../../../../../06-game/integration/tests/mount.gd)核对照片比例与点选位置。真人首玩仍待验证。
