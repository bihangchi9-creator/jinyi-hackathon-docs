---
event_date: "2026-12-18"
recorded_at: "2026-12-18 18:39:40"
domain: "work"
type: "component"
client: "codex"
author: "agent"
agent_role: "asset_record"
status: "active"
superseded_by: null
asset_id: "flora-bark"
owner: "hangchi"
version: "v001"
usage: "project"
source: "Charlotte Baglioni, Poly Haven, Metasequoia Bark"
license: "CC0 1.0 Universal"
file: "06-game/world/flora/texture/metasequoia_bark_diff_1k.jpg"
---

# 风化树皮 · Metasequoia Bark

- [原始资产与作者](https://polyhaven.com/a/metasequoia_bark)及[许可](https://polyhaven.com/license)。CC0 允许复制、修改、游戏内使用和公开分发，无强制署名要求。此处保留作者信息以便追溯。
- 航驰用于古柏和秋色树的树皮表现。水杉树皮只作艺术代材，不作为当地树种依据。
- 同一套材质含以下三张 1024 × 1024 原始 JPEG，存于 `06-game/world/flora/texture/`。通过[原站清单](https://api.polyhaven.com/files/metasequoia_bark)逐一核对 MD5。未修改原文件，只在 Godot 着色器中调整颜色、光泽和朝向相关的苔斑。

| 文件 | 用途 | MD5 |
|---|---|---|
| metasequoia_bark_diff_1k.jpg | 漫反射 | 1998b04f629be6dc663e9ef151fbb2bc |
| metasequoia_bark_nor_gl_1k.jpg | OpenGL 法线 | 07c99aa7dfcd295f600319ff7ccf07db |
| metasequoia_bark_arm_1k.jpg | 遮蔽和粗糙度 | ac0eb12b91c6a435ced5432d1e49930d |

Godot 4.7.2 Forward+、Metal 已导入并在独立实机评审场景检查树干近景与投影。入口为 `Grove.tscn`，材质连接见 `grove.gd` 和 `trunk.gdshader`。
