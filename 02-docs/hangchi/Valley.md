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

# 松风入阙 · 山谷与联调手册

> 本页只描述 Godot 0.5.2 归档。新作采用 [UE5 门槛定位图](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/blob/task/hangchi/tianyi-ue/02-docs/hangchi/tianyi/layout.svg)，厘米制第一人称，旧山谷的坐标、镜头与任务示例不自动沿用。

此处是根据现场观察设计的虚构空间。山势、道路、月门、画廊、桥亭、门殿的组合与尺寸均为游戏试验。原片只在本地观察。请勿据此推断任何陵寝的实测布局、建筑年代或礼制。正式题材、任务、交互规则由团队另行确认。

[大纲与等比例底图](WorldOutline.md) · [打开俯视图](Valley.svg) · [启动与操作](../../06-game/README.md) · [项目约定](../CONTRACT.md) · [阶段记录](../../team/hangchi/PROGRESS.md)

![松风入阙山谷，标明出生点、殿台、铜环、岔路与庭院](Valley.svg)

## 坐标与空间

1 单位为 1 米，Y 向上，+X 向东，−Z 向北，模型局部正面朝 −Z。坐标均为世界坐标 (X, Y, Z)。地表由 223 × 223 个米格采样点构成，边缘以岩壁、群山和林带收束。内谷约 180 × 180 米，远景有独立山体网格。图上高程与树位来自运行时采样，冠幅、建筑轮廓和路径符号经过简化。路线不限制离开道路。

| 节点或区域 | 位置与朝向 | 接入注意 |
|---|---|---|
| Main/World/Spawn | (0, 0, 62)，面向 −Z | 胶囊半径 0.32、高 1.75，脚底落地。实际石面约 Y 0.03。 |
| Main/World/LandmarkSlot | (0, 7.2, −43) | 挂在台面中央，台基 32 × 22 米。保留中轴通行、南侧三道台阶及东西侧入口。 |
| Main/World/PlayArea | (6, 4, −23) | 独立 Marker3D。直径 4 米是首轮试验预留，正式所需范围待雪玉确认。 |
| 南门、院墙、西门 | (0, 4, −16)、西门 (−27, 4, −33) | 院内宽约 54 米、纵深 46 米。南门中洞净宽约 4.78 米，两侧洞中心 X 为 ±6.75、净宽约 3.28 米。西门净宽约 3.88 米。 |
| 殿台 | Y 4 至 7.2 | 南阶从 Z −25.6 上至 −32。中部有云鹤坡，两侧走道约 2.52 米。另两道阶中心在 X ±8.33。侧阶中心 Z −49，从 X ±22.4 走向 ±16。 |
| 北廊与月门 | (0, 4, −62) | 石圈开口下端约 2.38 米宽，中央净高约 3.22 米。向北接 Z −69.5 附近的山路。 |
| 浅水和木桥 | 水心约 (28, 1.45, 18)，桥面中点 (30, 4.14, 30) | 木桥东西向长 32 米，岸端 Y 1.89。水域由地形和水位共同界定。浅滩推荐在 Z 20 左右横穿。 |
| Pavilion/Lookout 与 Ledge/Vista | 亭心 (49, 26.15, −43) | 由东岸上坡至亭内，向西南穿窄木道到展台。视角仍由玩家控制。 |
| 北坡石阶 | 底部约 (42.1, 17.9, −57.4)，上端约 (46.7, 25.8, −47.9) | 月门向北出廊后向东走。四十级，单级进深约 0.265 米。胶囊沿坡面行进，脚部读第 5 层的踏面。 |
| 石坊与南潭 | 石坊 (0, 0, 70)，潭心约 (−9.4, 1.45, 83.35) | 离开主路向西沿山麓可回西林，瀑布水帘为镜头避让面。 |

## 可复现的三条走法

1. 正门线沿神道向北穿中洞。门内向东约 6 米可操作铜环，回到中路，从石刻一侧上阶。正殿中央可以向东西两侧穿行。
2. 西林线在起点向前约 11 米离开石路，经过 (−23, 36)、(−38, 1)、(−35, −33)。本段二元组为 (X, Z)。西门内先沿墙向北走到 (−24, −49)，向东上侧阶至 (−11.5, −49)，向南 6 米再向东入殿。
3. 东岭线从桥头 (14, 30) 过桥，沿 (52, 21)、(54, 1)、(46, −12)、(49, −22)、(56, −33) 走到望亭。沿北坡经 (38, −66) 绕到 (0, −69.5)，向南穿月门、出廊后向东走到台基尽头，从东阶入殿。也可沿北坡继续向西回西门。

## 装配方法

打开 [Main.tscn](../../06-game/Main.tscn)，在 Main 根节点的导出属性上分配独立 PackedScene。各模块可以留空，不加载尚未交付的路径。正式接入在航驰的整合分支完成。

| 导出项 | 交付人 | 生命周期和约束 |
|---|---|---|
| `character_scene` | 舒然 | Node3D，1 倍缩放，落脚点为原点，−Z 向前。替换 Visual 外观，保留 Player 的碰撞体、输入和唯一摄像机。 |
| `landmark_scene` | 舒然 | Node3D，原点在台面中心。装配时统一绕 Y 转 π 使入口朝南。只替换上部殿宇及自带碰撞，台基、台阶、栏杆与院墙由 Court 保留。 |
| `prop_scene` | 舒然 | Node3D，放在 PlayArea 的局部原点。默认 TestRing 为联调样件。赋空时移除样件。给操作部件标出握点、转轴、行程和物理代理。 |
| `trial_scene` | 雪玉 | 规则模块实例化到 Main/Modules。收到实际状态后自行判断，发出 `resolved(id, success)`。主场景转发一次。 |
| `audio_scene` | 李敏 | 在 Modules 下订阅脚步、物件和惊鸟事件。声音位置取世界坐标，循环节点在离场时停止，完成反馈按状态边沿去重。 |
| `detail_scene` | 李敏 | 独立细节场景，按需取 PlayArea 或 World 上的标记。静态装饰不抢输入和摄像机。 |

后三个模块进入树后，主场景调用可选的 `bind_world(main, play_area, player)`。初始化依赖该回调，自己的 `_ready()` 阶段不假定其他模块已就绪。示例只演示监听，不定义通关规则。

```gdscript
extends Node

func bind_world(main: Node, play_area: Marker3D, player: CharacterBody3D) -> void:
    main.footstep.connect(_on_step)
    main.state_changed.connect(_on_state)

func _on_step(at: Vector3, surface: StringName, speed: float, landed: bool) -> void:
    pass

func _on_state(id: StringName, value: float) -> void:
    pass
```

| 信号 | 含义 |
|---|---|
| `Main.footstep(at: Vector3, surface: StringName, speed: float, landed: bool)` | 落脚世界坐标、材质、水平速度（米/秒）和跳落标记。材质为 stone、soil、grass、wood、water。桥上优先 wood，浅滩按脚底高程验水。 |
| `Main.startled(at: Vector3, count: int)` | 惊飞点与这一群的数量。离开后鸟群会回落。 |
| `Main.state_changed(id: StringName, value: float)` | 来自物件的稳定名称和 0 到 1 间的实际行程。样件 ID 为 sample_ring。持续按下不应重复发送终值。 |
| `Main.resolved(id: StringName, success: bool)` | 只转发规则模块的判定。未接入时保持静默。 |

### 物件动作

主场景统一读取 `interact`。角色须着地，胸口到接触点不超过 1.55 米，垂直差不超过 1.23 米。还会检查角色朝向、期望镜头方向、实际画面方向，以及胸口与镜头到握点的两条遮挡射线。离开、失焦、跳起、暂停或移除目标时终止当前操作。重新进入范围需要再按一次。

物件实现 `operate(phase: StringName, strength: float, dt: float)`，按下、持续、松开依次为 `pressed`、`held`、`released`。松开时强度为 0。旋转轴由物件维护。可选 `contact_position() -> Vector3` 返回世界空间握点，`highlight(selected: bool)` 响应聚焦。额外目标由拥有模块调用 `main.register_interactable(target)`。样件以实际 Pivot 旋角计算数值，转满后松开再按会反向，暂停和离开保持已转角度。

### 玩家与相机

输入表见[操作说明](../../06-game/README.md)。移动按镜头水平角计算，步行 3.1 米/秒，跑步 6.4 米/秒，浅水降低到 64%。物理频率 60 Hz，Jolt 胶囊走连续坡面，单级踏步只用于鞋底贴合。主视角 `Player/Orbit/Eye` 在两种人称之间复用，肩后跟随和观察样件时同时用扫球和射线避障。

| 物理层 | 用途 |
|---|---|
| 1 | 地形、建筑、主干、可碰撞的岩石和固定设施 |
| 2 | 玩家，检测 1 和 3 |
| 3 | 可操作物体的物理代理，遮挡测试检测 1 和 3 |
| 4 | 镜头专用避让面，镜头检测 1、3、4 |
| 5 | 台阶踏面，只供脚部贴地射线配合第 1 层使用 |

正式角色可实现 `pose(dt, speed, vertical, grounded, phase, turn)`，对应物理步长、水平速度、垂直速度、着地状态、步态相位和转向角速度。单位为秒、米、弧度。相位 0 与 π 对应换脚。可选 `set_reach(world_position, strength)` 驱动持物动作。未实现这些方法的模型可以移动，需另配动画。

### 替换顺序

优先按 1.75 米人物比例校核门、柱和转动物件。随后替换殿宇上部、手部动作、青绿梁枋和云鹤石作，最后校准院墙色、树皮物种和山体远景。完整清单和来源见[制作记录](Production.md)。变更碰撞前须重走主门、侧阶、北廊和背墙贴近转身。共同契约仍以 [CONTRACT.md](../CONTRACT.md) 为准。
