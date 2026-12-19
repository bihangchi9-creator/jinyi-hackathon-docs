---
event_date: "2026-12-18"
recorded_at: "2026-12-19 23:26:12"
domain: "work"
type: "log"
client: "codex"
author: "agent"
agent_role: "world"
status: "active"
superseded_by: null
---

# 《余烬》世界与主工程交接

## 当前主线 · 1.6.5

航驰确认以雪玉的 embers 故事为基础，采用动态五晨。用 Godot 4.7.2 Standard 启动 `06-game`，由 Main 装载 [Case.tscn](../../06-game/integration/embers/Case.tscn)。日程在 `grounds/day.gd`，共用的朱红火章在 `brocade/fire.svg`。主线靠行动推进，留影、答题和衣样收集均无通关要求。每次回溯由 `ui/returning.gd` 按实际经历回顾。第五晨保留自由漫游和主动松手，今日遗址起自动演到结局。

首晨织机只辨红线，次晨接梭。自由游览无此限制。山林寻章在 album/chapters.gd，按章名另存。林间和殿内路线在同一张图上衔接。攀树沿树干主枝取样，东湖和山泉有深水区。第四回走进脚印折返处即可。片尾在 archive/coda.gd。工程改名《余烬》，沿用旧存档目录。片尾第六张现场照片仅在航驰本地包使用。次晨第一次等候时提水人在西门招呼，直到玩家看见火情才从茶案南侧通过。

[操作](../../06-game/README.md) · [实机验收](EmbersQA.md) · [新增素材](../../03-assets/library/hangchi/mornings/v001/ASSET.md)。使用 `-- --no-save` 隔离试玩。玩家全身与第四晨的 Threshold 使用舒然新守陵人网格，沿用 V2.1 骨架。第一人称仅显示 v1.1 手部，保留 16 骨与原抓握点。个人进度见航驰记录。下方内容供回看旧工程。

## 0.9.0 与更早版本的交接存档

**当时的制作依据**　 航驰确认 Godot 4.7.2 Standard 和雪玉 [9bf1ce3 的 embers](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/tree/9bf1ce3827364338981caa3f7591a091067d2f80/06-game/gameplay/test/embers) 为本次制作依据。2026-12-19 新增的 [582aea1 的 double](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/tree/582aea1259d33a077d967a257be0c85cd3e1ec1e/06-game/gameplay/test/double) 是不同试玩。继续保留六张关键留影、织针定门和三问复验。勿把它改成五图与木楔，勿恢复旧三轮救人。

**当前入口**　从仓库根目录执行 `godot --path 06-game`。主场景默认挂载 [Case.tscn](../../06-game/integration/embers/Case.tscn)，串起瓷响、红衣、飞火、身份、复原和遗址归档。游戏内提问与古籍均由 Godot 绘制，照片来自玩家相机。调试加 `-- --no-save`，隔离正式存档。完整操作见[README](../../06-game/README.md)。[测试记录](EmbersQA.md)和[当前交件清单](EmbersTeam.md)优先于下方归档。

**本轮界面交接**　0.9.0 沿用三问、六张关键留影和原有存档格式。保留可恢复的 0.8.7 A 与开工前未提交的移灯操作。第一问要试着亲手端走供灯，早放看归位，Esc 看撤回，成功后按 E 看西帷退火再松手。案卷左页选图，右页分两笔落字。按 C 比两张，Z 放大，N 查手记。只在可复验的现场提供「回到这一帧」。当前版本为本机候选，待真人独立首玩。

[界面入口](../../06-game/integration/embers/surface.gd)负责真实控件命中、键鼠选择、画面切换和显示偏好。[绘制组件](../../06-game/integration/embers/ui/brush.gd)统一字体、基线、色彩和 1920 × 1080 安全区。用同一个坐标变换绘制和反算命中。新增文字请跑 [type.gd](../../06-game/integration/tests/type.gd)，查[字体许可](../../03-assets/library/hangchi/source-han/v001/ASSET.md)和[印记、织物与纸张原件](../../03-assets/library/hangchi/embers-interface/v001/ASSET.md)。场景时间、留影和证据判断仍由原案件逻辑维护。

**第十四轮交接（归档）**　0.8.7 A 的第一问停在 8 秒，按 V 和方向键绕看东架。供灯尚整，架上应只见木尺和承木。回到清晨，先问工匠或先查东架均可。按 E 进入「瓷响之后」的回忆，在断口找与供灯相同的金线釉片。退出后断木应收起，人仍在原位。再看织女交领，观察她举布、压火和回拨。最后在案卷里对照换位前后的底片，画面不应拉伸。详见[同机位与实测记录](EmbersQA.md)。

**第十三轮交接（归档）**　0.8.6 A 已通过独立复验。先看首晨题字从左上木柱淡出，织女发髻与下方对白应完整可见。再将第一问停在西帷已燃而供灯完好的一刻。拍照后选「再看一眼」，按 V 走进现场，横移后再拍。书中应显示新的构图，编号不变。原位同刻仍复用底片，举证通过后锁定。两包以独立测试档做过续玩和回退，见[实测与风险](EmbersQA.md)。

**第十二轮交接**　0.8.5 A 保留 0.8.4 A 整包和源码作为回退。默认使用舒然的[门内守陵人](../../03-assets/library/hangchi/threshold-watch/v001/ASSET.md)，第一人称、右手、三针和裂铃沿用原件。需要比对时附加 `-- --no-save --original-watch`。确认人影、合手、停留、反拨、转身，尤其留意右肩与袖口。今日的孩子走六步后指向乙页。

**第九轮交接**　0.8.4 的织架和西窗固定镜头只绘制最近一级日照阴影，走入现场需恢复全景。尾声的黄袖、指尖与头部朝向乙页火纹，题字让出纸面。第二问与第三问驳回不再暗示两项都错。该版使用旧人影。

**第六轮交接**　0.8.3 候选继续使用原青瓷供灯。光、碎片、衣料和人物按 [stage.gd](../../06-game/integration/embers/stage.gd) 的记忆时刻采样。西帷先燃，供灯在另一个时刻才碎。换位或移灯时保留这个因果。冻结后绕行只改变观察者。开场射线追随实际布面，压下后改测地面的火章中心。

织机、掌压和记录台甲页共用[织物焦缺](../../06-game/integration/embers/kesi/singe.gdshaderinc)和同一块染色底图。烧损只依据织物局部坐标与受热进度。最后一梭复原样、记录台乙页保留完整右侧火舌。名册附近只保留三针夹页。新旧档案对照与交付前检查见 [EmbersQA](EmbersQA.md)。0.8.1、0.8.2 A 的本机恢复版保留。

| 位置 | 维护职责 |
|---|---|
| [case.gd](../../06-game/integration/embers/case.gd) 与 [inquiry.gd](../../06-game/integration/embers/inquiry.gd) | 唯一输入分派、状态转换、现场识别和按住松手 |
| [ledger.gd](../../06-game/integration/embers/ledger.gd) 与 [surface.gd](../../06-game/integration/embers/surface.gd) | 证据有效性、归档、求助和现场显示 |
| [stage.gd](../../06-game/integration/embers/stage.gd) 与 [rewind.gd](../../06-game/integration/embers/rewind.gd) | 角色与建筑装配、引擎相机、可逆火场 |
| [kiln.gd](../../06-game/integration/embers/kiln.gd)、[west.gd](../../06-game/integration/embers/west.gd)、[workshop.gd](../../06-game/integration/embers/workshop.gd) | 灯盏、窗格、物理过梁、缂丝 |
| [remnants.gd](../../06-game/integration/embers/remnants.gd)、[tomorrow.gd](../../06-game/integration/embers/tomorrow.gd) | 足迹、值守簿、守陵人、复原图和护绳 |
| [kesi](../../06-game/integration/embers/kesi)、[手与腕带](../../03-assets/library/hangchi/keeper-hand/v001/ASSET.md) | 横机、色梭与火章，第一人称 16 骨手和同源补布。旧竖架只用于旧排演 |

**第五轮交接**　保留本地 0.8.1 源码和独立包。新主线稳定性验收要同时跑即时绘制和物理步后绘制。早期版本按键后立即强制绘制能拍到正确画面，连续游玩时却可能切回步行相机。现由 case.gd 在快门到读回期间暂停玩家的物理跟随，shutter.gd 对七次快门检查位置、光轴和视场角。验收还要看三本案卷里的实际图像。不得将第一批试导出当成交付包。

**工作区与恢复**　开发只在 feature/world 的授权路径进行。原山谷可加 `-- --valley`，旧排演可加 `-- --rehearsal`。本地存有迁移前源码和已通关版本的独立压缩快照，含未提交源码与资源。若要恢复，在空目录校验并解包副本，不覆盖工作区。未经航驰另行授权，未推送、未合并。

---

# 历史归档 · 2026-12-18 23:04 的接手状态

以下记录仅复现当时的山谷和早期空间试验。等待指令、旧挂点优先顺序及旧入口描述均已过期。

**D-003 生效。用 Godot 4.7.2 Standard，停止 UE5 迁移，暂停扩大地图。** 以航驰现场决定为准。旧版 README、空间大纲和迁移 PR 中关于 UE5 的开发方向已过时。团队公告由航驰更新，本次只记录工程状态。

**当前能玩到什么**　从林口进入《松风入阙》0.5.2，自由走到正殿、切第一人称、操作前院铜环。已校验正殿 D 到 A 的视线和双向步行。新增挂点是独立参考场景，尚未挂入 Main。现在启动不会出现守陵人、金影、手腕或纸笔。

**接手基线**　[feature/world](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/tree/feature/world) 的工程核查点为 [988b231](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/commit/988b2315044f1df3940df00cd30a24883bc1c949)。交接后先等航驰指令。续作时保留后续新增提交。[PR #6](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/pull/6) 指向 develop，暂不合并。

[工程入口](../../06-game/project.godot) · [俯视图](Valley.svg) · [正殿挂点与建模清单](../../06-game/integration/doorway/SHURAN.md) · [历史实测](Validation.md) · [素材与制作](Production.md) · [个人进度](../../team/hangchi/PROGRESS.md)

## 1. 启动与结构

在仓库根目录运行。首次导入会生成本地缓存。Mac 也可以双击 06-game 里的「开始探索.command」或「轻量探索.command」，或在编辑器导入 project.godot 后按 F5。

```sh
godot --version
godot --headless --path 06-game --import
godot --path 06-game
```

轻量档单独启动用 `godot --path 06-game -- --lite`。一局只开一个窗口。项目使用 Forward+、Mac Metal、Jolt 60 Hz，目标窗口 1920 × 1080。单位为米，Y 向上，前方 −Z，北向 −Z。

| 层级 | 职责 |
|---|---|
| [Main.tscn](../../06-game/Main.tscn) · [integration/main.gd](../../06-game/integration/main.gd) | 唯一游戏入口。装配 World、Player、Modules、Contact、Feedback，连接事件、暂停和画质 |
| [World.tscn](../../06-game/world/World.tscn) · [world.gd](../../06-game/world/world.gd) | 场景、碰撞、地面分类和定位点。运行时把 Court/Hall 移到 World/LandmarkSlot/Hall |
| [Player.tscn](../../06-game/player/Player.tscn) | CharacterBody3D 胶囊、可替换 Visual、Orbit/Eye 单相机 |
| [integration/doorway](../../06-game/integration/doorway/) | D-003 的 Marker3D 参考和舒然清单。没有交互脚本 |
| [integration/layout](../../06-game/integration/layout/) · [integration/tests](../../06-game/integration/tests/) | 编辑器布置底图、可选 GLB 尺度参照、自检与测帧。底图不与运行世界叠加 |

当前按键为 WASD 行走、Shift 跑、空格跳、鼠标或方向键环视、滚轮调距、V 切视角、按住 E 操作。Esc 暂停并释放鼠标，R 回出生点并保留物件状态。1/2/3 切天光，4 切画质，5 切提示。**当前空格仍会跳，尚无举腕绑定。** 05-demo 为早期独立试验，保持原样。

## 2. 已完成的可玩范围

| 部分 | 现状与关键文件，路径相对 06-game |
|---|---|
| 世界 | 核心约 180 × 180 米，地形网格约 222 × 222 米。林口到殿台平距 105 米。神道经南门或西林经侧门都可进殿。东桥上望亭、北坡下月门、南侧石坊到叠泉可绕行。远山为背景。布局是创作原型，未经历史测绘 |
| 建筑 | `world/architecture/` 下 Court 保留台基、栏杆、正侧阶和墙体。Hall 生成双檐、梁架、斗拱、柱廊和格扇。Gate、Gallery、Pavilion、Threshold 分别承载券门、北廊、山亭与石坊。fabric、joinery、roofs 生成构件 |
| 地形与植被 | `world/terrain/land.gd`、`valley.gd`、`paving.gd`、`north_steps.gd` 管地形、路面和北坡四十级踏步。flora、groundcover 生成枝冠、草叶、风动和惊飞。water 管浅水、涟漪、倒影、桥及叠泉 |
| 光影 | `world/sky/atmosphere.gd` 与天空着色器提供晨雾、午后、斜阳，默认午后。实时太阳阴影、云、雾、入殿曝光过渡。完整档开体积雾和 SSAO |
| 人物与移动 | `player/traveller/` 是临时斗笠行旅，含程序骨架、步态、贴地、披风和伸手。controller.gd 负责加减速、转向、跳跃缓冲、斜坡和跌落恢复。步行 3.1、跑步 6.4 米/秒，涉水速度乘 0.64 |
| 交互 | 前院 TestRing 双向转动，离开或暂停保留行程。草木扰动、鸟群惊飞、脚下涟漪与五类落脚信号已接。正式音频、剧情与胜负条件均未挂入 |

## 3. 已验证的方案与本次核查

2026-12-18，北京时间。用 `git archive 988b231 -- 06-game` 导出独立空缓存副本，未更换在用工作区。设备为 Apple M4 Pro，Godot 4.7.2 Standard `ed1daf0bf`。

| 核查 | 结果 |
|---|---|
| 导入、主场景、两档世界自检 | 导入和无窗口启动成功，完整与轻量自检均 0 失败。361 株树干射线、6 处开口、40/40 踏面、替换角色与地标、移除铜环、装配三个空模块通过。1,761 是包含碎石的生成数 |
| 通行与碰撞 | 六处入口共 132 次胶囊扫掠，五段路径 1,872 个采样点，0 阻塞。PlayArea 直径 4 米，离地 0.06 米以上 2.1 米内净空通过 |
| 真实渲染 | 两档 Metal 子视口分别运行至第 60 帧，1920 × 1080，角色着地、相机有效、画面已复核。这次检查启动与构图，不用于计算 FPS |
| 空间底图 | 独立副本重新生成 25 层、地形外 1,960 个形状，GLB 尺度与范围回读通过。SHA-256 与上一版一致，见 [Validation](Validation.md) |
| 门外 D 到门内 A | 在测试副本把 DoorMarks 挂在 LandmarkSlot 下，使用现有 Player 和 Eye。足、头、静腕、握点、抬高 0.38 米的腕点均在视锥内，世界与物件射线均无遮挡。用输入动作沿中线走进再退回，全程着地，最近采样距 A 约 0.21 米，返回距 D 约 0.05 米 |

通行依靠胶囊走连续坡面，鞋底射线读独立踏面。镜头用扫球加射线保护近裁面。地形、物件、玩家层分离。先前的系统键鼠测试已覆盖正侧入殿、北坡往返、贴墙转身、涉水和铜环中断。**本次 D/A 为临时测试脚本驱动输入，未做真人试玩。** 画面中仍是空门，深色人物的对比度和手部可辨性必须等模型入场再验。

## 4. 已知问题、性能与缺口

- 已知风险有急转或复杂坡面短暂浮脚、衣片相交、屏幕边缘倒影变化。画外反射以天空近似。细枝、碎石和小灌木未逐个做刚体。崖壁外沿未逐米试跳。北坡旧有的单向陡坡阻挡已经修正，当前北坡小径最大局部坡度约 42.2°。
- 下表是 **0.5.2 历史实测**，同机、同路线，1920 × 1080 输出，独立子视口关闭垂直同步后测渲染吞吐。窗口显示、首次导入、其他设备和正式人物负载需另测。

| 档位 | 采样 | 平均 FPS | 最低完整一秒 | P99 帧时 | 最长单帧 |
|---|---:|---:|---:|---:|---:|
| 完整，内部原分辨率，2× MSAA | 95.3 秒 | 71.7 | 51 | 27.0 ms | 69.8 ms |
| 轻量，内部线性比例 0.82，FXAA | 94.0 秒 | 123.3 | 80 | 19.8 ms | 95.3 ms |

桥面、草地和水面同屏时负载高。另一次中途切轻量时出现 232.6 ms 单帧，原因未定位。现场建议直接以轻量档启动，避免多开。混合画质长测 720.13 秒走约 1,951 米，未调用恢复，仍有长帧。不能承诺锁定 60 FPS。

- 当前游戏无声。正式守陵人、第一人称手袖、铃、门索木楔、金影与深色人影、纸笔和现代局部手均未集成。撤影、同步、走近合手、最后回拨、今天摇铃垫纸全部待做。
- 主场景的 `Contact` 只处理近物。D 距 A 约 4.2 米，超出 1.55 米触及限制。应另设回溯目标和可见性检测，不能全局放宽铜环距离。切第一人称会隐藏当前角色外观，近景手必须另挂。
- 团队仓 `feature/models` 核查时在 `1cc752a`，模型与器物目录仅有占位文件。舒然手头源文件情况待核对。清单已在仓库，已给航驰可转发文本，尚无舒然签收或正式模型验收记录。

## 5. 《天衣·昨日》复用边界

**主线按雪玉 [V5](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/blob/14d09aac6b0c61a46cf7d9f88a1a68dfe88b2545/02-docs/xueyu/tianyi-yesterday-v5.md)，[V6](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/blob/14d09aac6b0c61a46cf7d9f88a1a68dfe88b2545/02-docs/xueyu/tianyi-yesterday-v6.md) 仅供试交互。** 两份均在 feature/gameplay 的 [PR #3](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/pull/3) 对应提交，当前世界分支未复制其剧情。

| 可直接沿用 | 需适配或另交 |
|---|---|
| 正殿、原门洞、台基、台阶、院墙、树林、远景、天光与传统材质 | 先校核人物在门内的明暗。今日遗址保留 Court，殿体上部隐藏时同步处理 Hall 的碰撞，防止空阶出现隐形墙 |
| Player 胶囊、移动、单相机、视线避障、物件阶段及中断处理 | 复用舒然已有源模型。行旅仅作尺度、动作参考。守陵人前景与门内人物共用实时腕量，金影可复用同手网格的独立材质层 |
| 铜环的距离、遮挡、握点、转轴、行程回传及暂停样例 | 正式裂铃、绳索、挂钩和纸笔由对应模块独立实现。铜环样件不能直接代表裂铃或剧情判定 |
| [资产卡](../../03-assets/library/hangchi/)和[制作记录](Production.md)中的程序资产与已登记 CC0 纹理 | [现场参考图](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/blob/404edea1b1efde46c537ae915f413df5c29d2196/02-docs/hangchi/tianyi/PHOTOS.md)仅用作比例、色彩和磨损参考。旧 UE 交接中的厘米、轴向和任务排序已停用 |

## 6. 接口、坐标与复测

[详细世界契约](Valley.md) · [团队接口](../CONTRACT.md) · [玩家控制](../../06-game/player/controller.gd) · [相机](../../06-game/player/orbit.gd) · [接触检测](../../06-game/integration/contact.gd)

- Main 根的 `character_scene` 替换 Visual，`landmark_scene` 替换上部 Hall，`prop_scene` 默认 TestRing，设空可停用。挂入 `trial_scene`、`audio_scene`、`detail_scene` 后可实现 `bind_world(main, play_area, player)`。外部资源未交时保持可空。
- 角色可实现 `pose(dt, speed, vertical, grounded, phase, turn)` 和 `set_reach(world_position, strength)`。物体用 `main.register_interactable(target)` 注册，提供 `operate(phase, strength, dt)`，阶段依次为 pressed、held、released，可选 `contact_position()`、`highlight(selected)`。
- Main 转发 `footstep(at, surface, speed, landed)`、`startled(at, count)`、`state_changed(id, value)` 和 `resolved(id, success)`。铜环 ID 为 `sample_ring`，行程 0 到 1。玩法模块发出结果，音频可按 stone、soil、wood、grass、water 分流。
- 第 1 层为世界，第 2 层玩家，第 3 层物件，第 4 层相机专用避让，第 5 层脚底踏面。玩家胶囊半径 0.32、高 1.75。主交互同时检查着地、朝向、胸口和相机遮挡，失焦、暂停、跳起或离开时终止。

**坐标均为世界坐标，单位米。** Spawn 在 (0, 0, 62)，PlayArea 在 (6, 4, −23)，LandmarkSlot 在 (0, 7.20, −43)。[DoorMarks.tscn](../../06-game/integration/doorway/DoorMarks.tscn) 按单位变换对齐 LandmarkSlot，勿套用 Hall 的半圈旋转。A 自带朝南转向。

| 点位 | 位置 | 检查要点 |
|---|---|---|
| D / EyeD | (0, 7.20, −35.35) / (0, 8.81, −35.35) | 沿 −Z，俯视 0.106 弧度，第一人称竖向视场 67° |
| 正殿门槛 / A | (0, 7.20, −38.50) / (0.20, 7.20, −39.55) | 高度 Y 8.4 处射线命中 X ±1.355，净宽 2.710。与山下三券门不同 |
| SyncWrist_R / Grip_R | (−0.105, 8.35, −39.25) / (−0.105, 8.43, −39.11) | D 视口实测腕心约 (938, 550) px，抬高 0.38 米的测试点约 (938, 470) px |
| T / W / P | (0.34, 7.235, −35.95) / (1.29, 9.56, −38.365) / (0.32, 7.20, −37.38) | 近端绳尾、侧面承托点、今日纸笔参考位置，均待实物校准 |

完成首次导入后，从仓库根目录运行。测帧命令需图形窗口，预热 5 秒后手动走线。轻量测帧在最后追加 `--lite`。

```sh
godot --headless --path 06-game --script res://integration/tests/check_world.gd
godot --headless --path 06-game --script res://integration/tests/check_world.gd -- --lite
godot --headless --path 06-game --script res://integration/tests/check_clearance.gd
godot --path 06-game --resolution 1920x1080 --script res://integration/tests/measure.gd -- --seconds=100
```

需要布置参照时，运行 `godot --headless --path 06-game --script res://integration/layout/build.gd`，在编辑器打开 `res://integration/layout/private/ValleyPlan.scn`。导出参照见 [scale_glb.gd](../../06-game/integration/layout/scale_glb.gd)，指定新输出文件。生成结果、本地截图、实机录屏和独立应用不纳入公开提交。

手动回归先从正门登阶，V 切第一人称，穿过正殿中门再退回，侧阶下到西门。复测贴墙转身、月门、北坡双向、桥底涉水。对照 E 在面向铜环、背向铜环、隔墙和中途 Esc 时的行为。当前仓库自检不含剧情、D/A 专项射线或真人评价。

## 7. 分支与未提交工作

工程核查时本地 `feature/world` 与远端同为 `988b231`，暂存区、未暂存和未跟踪项均为空。本次交接另增本文与个人进度记录，未改运行代码。最终提交号以 `git log -1 --oneline` 和 PR #6 为准。

| 提交或分支 | 核查结论 |
|---|---|
| `1cc752a` | 核查时团队 develop，只看到 D-001 公告与决策。航驰现场已确认 D-003，团队公告另由航驰处理 |
| `fd96b45` | [PR #4](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/pull/4) 独立可回退快照，已在本分支祖先链中。不要再套一次或退回此提交继续开发 |
| `96bea8a` | 0.5.2 归档、验证和启动记录，补六份文档，保留原运行文件 |
| `988b231` | 仅增 DoorMarks.tscn 和 SHURAN.md。PR #6 已含前两次提交。当前 Main 仍是谷地入口 |
| `task/hangchi/tianyi-ue` · `404edea` | [PR #7](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/pull/7) 留作历史材料。停止迁移，不继续安装或改写此工作区 |

**同仓库其他工作区也有成果。** 以下为核查时状态，均保留原位，未暂存、未并入本分支。数字不含忽略文件。对应主目录存在同名文件也不能按目录覆盖。

| 独立分支 | 现场状态 |
|---|---|
| task/hangchi/court | 16 个未跟踪文件。10 个与世界分支一致，差异在两张资产卡、Court.tscn、Pavilion.tscn、court.gd、fabric.gd |
| task/hangchi/pines | 37 个未跟踪文件。33 个一致，差异在树冠资产卡、Grove.tscn、branch_mesh.gd、grove.gd |
| task/hangchi/traveller | 10 个未跟踪文件。8 个一致，差异在行旅资产卡与 footwork.gd |
| task/hangchi/tianyi-ue | 10 个已跟踪文件有未暂存修改，涉及协作与公告文档、CONTRACT 和两个范围检查工具。留给原作者处理 |

另核对 main、task/hangchi/godot-snapshot、task/hangchi/project-brief，核查时均干净。接手先读 `git worktree list`、`git status -sb -uall`、`git log -4 --oneline` 和远端 PR，按 [START](../../START.md) 复核最新公告与决定。不要清理、重置、强推、合并或切换正在使用的工作区。

## 8. 下一位 Agent 的建议顺序

以下均待下一次授权后再做。世界、玩家、相机和装配归航驰，剧情和玩法判定找雪玉，源模型与实体找舒然，音频和文化核对找李敏。

1. **先看空门，再加人。** 从最新 feature/world 的正殿和挂点开始。保留单相机与原碰撞，另建可停用的试验入口。核对舒然实际源路径、比例、骨架、握点。清单中目录是建议，未交模型不得写死路径。
2. **先验证撤影与实时举腕。** 深色人物在撤影前已经存在。只退金色层，重复回溯不删人。近腕与对方右腕读同帧输入。试短按、长停、再举和背对，排除预录循环。按雪玉 V6 试空格时隔离跳跃，失焦或黑场不计有效松手。
3. **再验证合手。** 玩家自己走到 A，角色与腕口都需可见并接近。检查门柱遮挡、偏离、提前靠近和回退。避免用传送跨门。完成后回归正门、侧阶和身后通路。
4. **最后验证今天。** 摇铃只触发一次护陵员动作，纸面覆盖笔尖后才允许落笔。红色只留纸上，石面保持原样。按 V5 核对回敲与收尾，不替队友扩写剧情。
