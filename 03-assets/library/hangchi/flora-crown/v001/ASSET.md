---
event_date: "2026-12-18"
recorded_at: "2026-12-18 18:39:48"
domain: "work"
type: "component"
client: "codex"
author: "agent"
agent_role: "asset_record"
status: "active"
superseded_by: null
asset_id: "flora-crown"
owner: "hangchi"
version: "v001"
usage: "project"
source: "航驰世界模块现场制作，Codex 生成 GDScript 几何及枝叶图集"
license: "本项目原创，随本项目工程使用，外部树皮授权另见 flora-bark"
file: "06-game/world/flora/Grove.tscn"
---

# 神道苍柏与秋叶林

- 航驰提供两张现场照片供观察苍绿偏褐的树冠和水平伸枝。原片仅作观察，未采样贴图、复制或随项目分发。树种、尺寸和分布均为艺术推想。
- Codex 根据“胸径粗壮的苍柏分叉、下层少量枯梢，向神道探枝但露出金顶”制作。经实机观察，分段主干改为连续曲线，重画近景探枝，树根按周围八向地形弯曲，补两株院树。未使用外部树模型。实测与人工体验由主工程记录。
- `06-game/world/flora/` 下 `tree_form.gd` 生成九种树形，`branch_mesh.gd` 生成四级索引。按米制 Y 向上，原点在地面。树干有第 1 层圆柱碰撞，细枝和树冠只参与渲染。脚本 `tree_positions()` 返回树根坐标。保留主场景默认原点与朝向。
- `texture/sprays.png` 为 2048 × 2048 透明图集，三格柏枝与一格扇叶，可在 Godot 项目根目录运行 `godot --headless --script res://world/flora/spray_bake.gd` 按固定种子重建。风摆由 `wind.gdshaderinc` 统一计算。外部树皮和来源见 [flora-bark](../../flora-bark/v001/ASSET.md)。
- Godot 4.7.2 在 Mac Metal Forward+ 独立场景渲染出生口、树下、溪岸、院落和东坡机位。联调前地形样本含 348 株，逐株 Jolt 横向射线命中，固定样本内小径中心到最近树干边缘净距 2.14 米。地形或苗位改变后需复查。无远端提交。
- 整合版追加树池与景深留口后，碰撞自检在 Y 高于树根 1.14 米处逐株检测，361 株均命中主干。脚本见 [check_world.gd](../../../../../06-game/integration/tests/check_world.gd)。
