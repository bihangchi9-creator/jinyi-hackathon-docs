---
event_date: "2026-12-18"
recorded_at: "2026-12-18 22:57:15"
domain: "work"
type: "component"
client: "codex"
author: "agent"
agent_role: "team_coordinator"
status: "active"
superseded_by: null
---

# 舒然 · Godot 首批交接

**D-003 立即执行。** 留在 `feature/models`，保留已有源模型、贴图、骨骼和动画。先用 1 米标尺试导一个部件，确认比例再批量导出。已有 GLB 先检查导入尺寸，不要再次缩小 100 倍。

[米制资产清单](assets.csv) · [直接复制给 Agent](PROMPTS.md) · [工程约定](../../CONTRACT.md) · [现有正殿](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/blob/96bea8a980aa1dd4ecc787eb14e1a1b6a352eabe/06-game/world/architecture/Hall.tscn) · [5 张现场参考](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/blob/404edea1b1efde46c537ae915f413df5c29d2196/02-docs/hangchi/tianyi/PHOTOS.md) · [殿身 GLB](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/blob/404edea1b1efde46c537ae915f413df5c29d2196/03-assets/library/hangchi/tianyi-hall-reference/v001/Hall.glb)

照片页和 GLB 沿用原有出处。旧页顶部的 UE 任务、轴向、坐标及导入路径均已停用。当前表按世界 Agent 的 [24 项旧清单](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/blob/404edea1b1efde46c537ae915f413df5c29d2196/02-docs/hangchi/tianyi/assets.csv) 转成米制，保留编号和源目录。表中均为制作建议，交付状态以本人实际进度为准。

| 首批 | 先交什么 | 检查动作 |
|---|---|---|
| A01 | 一套能握绳、举腕、压线头的右臂，袖口可换 | 标清 `Grip_R`、`SyncWrist_R`、`Bell_R`。停在任意帧仍握得住 |
| A02、A03 | 三针白线护腕，最短一针歪。铜铃裂口、吊耳与铃舌分开 | 腕带随腕，铃舌绕 `ClapperPivot` 摆。静音也能认出歪针和裂口 |
| A04、A05 | 逆光撑门人和金影遮罩。复用 A01，金影只交 PNG、材质说明和预览 | 金影退后，暗手仍握绳。航驰与雪玉分别驱动旧动作和实时举腕 |
| D04 | 左右框、门顶、门槛分件，开口贯通，门槛顶面中点为原点 | 从 D 能看到 A 的人影和手腕，主通道不被挡。先用 2.80 × 2.20 米试摆，可调 |

**交付位置。** 以表中 `source_path` 为准。模型优先 GLB，A05 和 D05 为遮罩。附 1.75 米人形对照、挂点、可动范围和未验项。Godot 场景 Y 向上，向 −Z 入殿，+X 向右。单文件不超过 20 MiB，来源卡放 `03-assets/library/shuran/<asset-id>/v001/ASSET.md`，参照[资产规则](../../../03-assets/README.md)。保留可编辑源文件，不上传未授权原片和导入缓存。

**先别定死。** A06 两钩中心距在早期清单和 V6 中分别为 0.30 米、0.58 米。分成两个可调挂点，等航驰、雪玉实测。D04 的门宽也等实际镜头校准。后续批次由世界 Agent 根据已有成果下发，不必重做全部 24 项。
