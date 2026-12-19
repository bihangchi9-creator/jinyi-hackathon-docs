---
event_date: "2026-12-19"
recorded_at: "2026-12-19 23:26:12"
domain: "work"
type: "asset_record"
client: "codex"
author: "agent"
agent_role: "asset_record"
status: "active"
superseded_by: null
asset_id: "mornings"
owner: "hangchi"
version: "v001"
usage: "project"
source: "团队原型、舒然交件、现场观察、Codex 辅助创作与合成。来源见随包说明"
license: "团队授权将游戏工程用资源随本项目入仓，第三方素材按各自许可。末幅照片仅供本地展映。采风原片、对照图与高模不入仓，不授予单独再分发权。"
file: "06-game/integration/embers/SOURCES.txt"
---

# 动态五晨 · 织物与演出

航驰接入。详见[随包出处](../../../../../06-game/integration/embers/SOURCES.txt)。未打包现场原片、对照资料、个人声纹和模型权重。

- 东织房四架衣样在 `integration/embers/brocade`。团队原型两张 PNG 与新绘纹样、ImageGen 生成的团龙和两幅袖龙共同入材质。五套网格包括通袖夹衣的独立背面。各架单独陈列、移光与归纹。木牌、衣箱、染具、窗下光束与落尘为项目自制。768 方形火章 SVG 统一用于织机、得章、衣样、压火、第四晨与遗址。
- 《余烬》片头沿用 Antigravity 的 Gemini 4 Neon 参照十张实机截图和 Nano Banana 制作的织房前景。字标从志莽行书提取字形并排版，随附 SIL OFL 1.1。窗外是本游戏的实时场景。甲申行军及折返改用 Godot 实时镜头，旧五幅插图仅在本地留存。片尾五张档案影像的作者、年代、来源与许可见随包出处。本地展映版另加一张团队提供的定陵实拍，原图不入库。
- 新增对白采用 [Qwen3-TTS VoiceDesign 的 MLX 量化版](https://huggingface.co/mlx-community/Qwen3-TTS-12Hz-1.7B-VoiceDesign-8bit)合成。配乐剪自 Charlie Huang 2006 年古琴演奏《平沙落雁》《流水》《酒狂》（CC BY 2.5）。脚步、瓷片、铃声、风雨、火声及木机等采用开放录音，剪辑后按场景混音，署名及各项许可见随包出处。
- 舒然本次提供龙首木架、供灯、木织机和新版守陵人原件。离线用 meshoptimizer 降面，按原 UV 缩制纹理并在 Godot 制成工作网格。灯芯、碎片、前轮、经纬与搭肩绳独立处理。四架复用同一木架网格。见 `integration/embers/craft`。
- 新守陵人原皮有 32 个受权关节，无动作。将蒙皮适配到 V2.1（`62937c2`）的 37 骨及八段动作，玩家用 `player/keeper/Keeper.tscn`，门内用裁去右手的 `integration/embers/cast/Threshold.scn`。保留三名 NPC（`8eb5215`）及舒然四只近景手部 v1.1 的 16 骨与接触点。整合包限本机试玩，模型原件及单独再分发权未随包授权。
- 殿后供案、神位、香炉和案围为艺术设计。调整三件 [Poly Haven CC0](https://polyhaven.com/license) 模型的器形、摆放与材质，合入 `craft/Garniture.scn`。供梨来自 [Amal Kumar](https://polyhaven.com/a/food_pears_asian_01)，木盘来自 [Jan Martens](https://polyhaven.com/a/carved_wooden_plate)，铜瓶来自 [Rico Cilliers](https://polyhaven.com/a/brass_vase_03)。

- 集章册、山水舆图、院内图和回晨绢签由 ImageGen 生成。舆图按创作场景标定，小图和路线与角色使用同一套坐标。五晨语音用上述 VoiceDesign 合成。本次衣样网格增加夹里、肩胸衬和袖口回边。
- 提水人复用团队授权人物网格与动作骨架，木桶取自 [James Ray Cock 的 Poly Haven 作品](https://polyhaven.com/a/wooden_bucket_01)，沿用 [CC0](https://polyhaven.com/license)。

为使主工程独立运行，`integration/embers/cast/rigs` 沿用[舒然交付的三份游戏网格](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/tree/8eb5215/06-game/models/shuran_cast)，保留原场景中的姿态，只调整工程资源引用。`player/keeper/locomotion.gd` 沿用[舒然的骨骼动作脚本](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/blob/62937c2/06-game/models/warden/Warden.gd)。

工匠、提水人的 `cast/WorkSleeve.res` 来自舒然交付的 Carpenter。按网格连通区域分开手指和腰袋的骨骼权重，保留原 UV、骨骼、材质和多级细节。原件不变，授权范围同原件。
