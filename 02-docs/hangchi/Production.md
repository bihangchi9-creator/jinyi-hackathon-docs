---
event_date: "2026-12-18"
recorded_at: "2026-12-18 21:48:18"
domain: "work"
type: "proposal"
client: "codex"
author: "agent"
agent_role: "world"
status: "proposed"
superseded_by: null
---

# 松风入阙 · 制作与替换记录

[进入工程](../../06-game/README.md) · [空间和接口](Valley.md) · [实测与限制](Validation.md) · [全部资产卡](../../03-assets/library/hangchi/)

“松风入阙”是用来区分本地试验版本的暂名。原型只确定可行走空间、临时外观和交互通路。本记录反映 Godot 原型的制作期。归档时新作已转 UE5，以下替换建议仅适用于旧版。铜环行程只供检查联调，走完路线不计比赛通关。

## 归档与可复用部分

[固定的运行版本](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/tree/fd96b454326583ee6534eb8a709077826761073e/06-game) 保留 `world/architecture` 程序构件、`world/sky` 三套天光、`world/terrain` 地形和植被生成、`player` 人物与相机、`integration/layout` 布置图和 GLB 导出脚本。原版 .tscn 和 GDScript 继续由 Godot 运行。UE5 拆件与重建分工见[新作建模交接](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/blob/task/hangchi/tianyi-ue/02-docs/hangchi/tianyi/SHURAN.md)。

## 从现场照片到场景

航驰提供十一张参考照片。只观察形体、颜色、光比和远近关系。未将像素贴到场景，没有使用原片中的人像、展陈、标识或现代设施。[采风记录](../../03-assets/library/hangchi/field-reference/v001/ASSET.md)

| 观察 | 制作选择 | 实机观察位置 |
|---|---|---|
| 第 1、2 张的长屋脊、瓦垄、三道石阶与檐下暗部 | 黄褐釉瓦沿曲面收坡，屋角上翘有限。三道南阶对齐柱间，栏板和柱础分层 | 过南门看殿前，再走侧阶检查梁下厚度 |
| 第 3、5 张的横向枝条和树梢间的金顶 | 两列近树保持树龄和尺度差异，偏离轴线后殿顶经常被枝叶遮住 | 出生点、东桥西岸 |
| 第 4 张的三券洞、灰砖墙脚与青绿檐带 | 券顶、砖基、门扇和檐口有各自的深度。门后留亮处 | 前院斜看三洞，靠近门墩回身 |
| 第 6、7、11 张的低折山岭、灰蓝层次和细云 | 近坡岩壁之外有独立多层山体，晴空薄云随时间移动。完整画质保留体积雾 | 望亭外木台向西南回望 |
| 第 8 张的石刻高差 | 独立绘制云气与鹤纹，生成石面起伏。中央石坡旁留步道 | 下阶前压低视角 |
| 第 9、10 张的深色木柱与青绿团花方格 | 木梁、斗拱、格心分层，进殿后缓慢提亮暗部 | 进殿按 V 抬头 |

默认暂用 B 午后。晴天下靠金瓦和砖红墙认方向，树下仍能看清鞋尖和石缝。A 晨雾方便比较穿林光和纵深，C 暮色可检查剪影与长影。保持三档供航驰选择。照片中的季节、积雪、原址围合方式均未逐项复原。木桥、叠泉、画廊、亭台、道路线形及殿门之间的距离都属于创作。

## 设计参考

读过 [Astra 游戏目录](https://github.com/JackChen-me/awesome-gpt-6.3-astra-games)中公开的创作说明。这里记录本作采用的检查办法，未引入其中代码、画面、提示词正文或游戏资产。

- 看 [Sunwind](https://github.com/JackChen-me/awesome-gpt-6.3-astra-games/blob/main/prompts/sunwind-3d-world-single-html.md) 后，用奔跑时地表、树干和远山三种移动速度检查景深。
- 参考 [Storm Passage](https://github.com/JackChen-me/awesome-gpt-6.3-astra-games/blob/main/prompts/storm-passage-storm-boat-game.md) 的环境反馈思路，让浅水中的脚步实际触发水纹，过桥时水面保持平静。
- 参考 [Last Trace](https://github.com/JackChen-me/awesome-gpt-6.3-astra-games/blob/main/prompts/last-trace-hoverboard-speedrun.md)，保留正常速度连续输入下的转向、越障、停步和重启记录。
- 参考 [Off-Road Exploration](https://github.com/JackChen-me/awesome-gpt-6.3-astra-games/blob/main/prompts/offroad-exploration-expeditions-style.md)，走通主路以外的西林、浅滩与山坡，检查回程能否换路。
- 参考 [Tenochtitlan](https://github.com/JackChen-me/awesome-gpt-6.3-astra-games/blob/main/prompts/tenochtitlan-eagle-flight-webgpu.md)，让角色靠自己走到高处，辨认来路，绕到地标背面。

## AI 辅助制作过程

航驰指定场景目标、所需空间、现有分工、工程边界，提供现场照片和开发指令。Codex 辅助完成 GDScript、着色器、程序建模、接入、调参与检查脚本。院落、林木与人物分开制作，主工程统一检查各自的轴向、尺寸、碰撞和绘制成本。没有使用生成图充当实机画面。人工试玩意见、史料审定、手工精模及授权发布均另记。

| 本轮提示摘要 | 生成方法和留痕 | 回看后的调整 |
|---|---|---|
| 从林下看见屋顶，离开石道也能登阶进殿 | 同一套地表高度生成可见地形和碰撞，按约束撒点。由运行时地形、树根和水位生成地图 | 移除挡路中柱，改变西侧阶梯对位，修复浅滩暗礁与南潭岸坡，重走迂回路线 |
| 深色古柏有粗老的根，风不能把整棵树吹成一块 | 树冠透明图集由 spray_bake.gd 固定种子绘制，枝干保留四级索引。草木分区批绘 | 放低东岸部分树冠，露出桥和后墙。补院内树池，移除展台穿出的草 |
| 把三洞、檐下彩绘和天花做到走近能看 | 构件沿截面挤出，瓦面、梁枋、门扇、石作分材质，近景构件按距离裁切 | 侧阶对准柱间，北廊设可双向穿行的月门，南阶踏面单独供脚部取高 |
| 斗笠、红巾、墨青披衣，动作可读 | 单个蒙皮网格、21 根骨骼，步相、双脚贴地、抬手与披巾分开更新 | 修正衣褶黑点、转向误差积累和靠近物件时的镜头遮挡 |
| 迈步惊鸟、拨草、掀叶，浅水只在脚下生波 | 同一玩家位姿驱动植被和鸟群。脚步事件更新水纹与落叶。水面按视线采样颜色和深度 | 进入水域减速，镜头贴水收臂，桥板与水分开报材质 |
| 同一场景比较三时光色，连续走全程 | Forward+、Metal、Godot 玩家视口与系统按键。Swift 定向发送输入，Python 记录数据，FFmpeg 编码并回读 | 录制窗口失焦后整条作废重录。独立窗口失焦仍暂停。原始记录、提示和各阶段工程副本在本地保存 |

### 0.5.2 的空间修订

沿北山反向上亭时发现一小片地形比角色上坡极限更陡。把最陡的一段分摊到前一个转弯和登亭前的缓坡，加上四十级不等宽石阶。行走胶囊仍沿连续地面滑动，鞋底单独探测踏面。跟随相机只在下行时小幅抬高，第一人称保留完整手动视角。补上门侧台阶间的石砌收边。两条连续实机片都以此版重录。

增加[开放世界大纲与工作底图](WorldOutline.md)。布置工具从同一场景提取地形、水面和静态碰撞，按实际间距绘制标记和角色尺度。另可生成不附原始美术资源的 GLB。场景、导出件、检查截图均只留本地。工程内保留可复建脚本。

## 材质来源

下列通用表面来自 [Poly Haven](https://polyhaven.com/license)，按 CC0 1.0 使用。六套共十五张 1K JPEG。保留原件，在着色器内混合调色。每张的原链接、用途、作者和校验信息见相应资产卡。没有引入第三方角色、建筑模型或声音。

| 素材与作者 | 本作位置 |
|---|---|
| [Forrest Ground 01](../../03-assets/library/hangchi/valley-forrest-ground-01/v001/ASSET.md) · Rob Tuytel | 林地、碎叶和土色 |
| [Aerial Rocks 02](../../03-assets/library/hangchi/valley-aerial-rocks-02/v001/ASSET.md) · Rob Tuytel | 远山岩理 |
| [Rock Path](../../03-assets/library/hangchi/valley-rock-path/v001/ASSET.md) · Amal Kumar | 土路和水底 |
| [Rock Surface](../../03-assets/library/hangchi/valley-rock-surface/v001/ASSET.md) · Amal Kumar | 石道面层 |
| [Lichen Rock](../../03-assets/library/hangchi/valley-lichen-rock/v001/ASSET.md) · Rico Cilliers | 岩块、山坡苔斑 |
| [Metasequoia Bark](../../03-assets/library/hangchi/flora-bark/v001/ASSET.md) · Charlotte Baglioni | 树干艺术代材，物种需复核 |

应用使用[原创三券门图标](../../03-assets/library/hangchi/valley-icon/v001/ASSET.md)和[Godot 标准运行库](../../03-assets/library/hangchi/valley-runtime/v001/ASSET.md)。[macOS 导出流程](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_macos.html)仅在本地执行。导出前启用 ETC2 ASTC 纹理导入，保留现有材质的原始采样设置。

## 替换与待补

| 交接 | 现有样件和缺口 | 接收时检查 |
|---|---|---|
| 舒然 · 人物 | [斗笠行旅](../../03-assets/library/hangchi/traveller-mantle/v001/ASSET.md)。需正式身份、发式、衣纹、手部动作 | 以脚底对齐，沿用碰撞和输入。复跑登阶、贴墙、伸手和第一人称 |
| 舒然 · 建筑 | [殿宇与门墙](../../03-assets/library/hangchi/court-hall/v001/ASSET.md)、[六角亭](../../03-assets/library/hangchi/court-pavilion/v001/ASSET.md)、[北廊](../../03-assets/library/hangchi/court-gallery/v001/ASSET.md)。优先校核柱距、梁架、瓦当、脊饰、栏板和石刻 | 殿宇可直接换场景，门、亭、廊单独对位。只保留一套碰撞，复测正面、两侧和背后 |
| 舒然 · 器物 | [铜环样件](../../03-assets/library/hangchi/sample-ring/v001/ASSET.md)。需真实器形、握点和可动轴 | 原场景移除后替换，收发 pressed、held、released 和真实行程 |
| 雪玉 · 玩法 | 预留 PlayArea。尚需空间需求、真实做法的依据、开始与结束条件、重试和引导 | 测试位置、遮挡、离开、暂停、复位及重复输入。判定以实体状态为准 |
| 李敏 · 声音与考据 | 当前无声。需五种地面脚步、惊鸟、水声、室内混响、器物行程声及出处。复核树种、色彩、器形和服饰 | 行程首次达到目标时只响一次，离场停止循环，复查听点方向和遮挡 |
| 航驰 · 世界 | 当前采用可替换门殿、通用树皮和程序山体。保留可复测的路网、等比例底图与装配点，随题材微调 | 统一测帧、复查地面碰撞、入口净距与多路径回程。正式接入时再检查史实与授权 |

具体输入签名、标记坐标、装配顺序与碰撞层见[山谷手册](Valley.md)。开发基线与各轮修改见[个人进度](../../team/hangchi/PROGRESS.md)。
