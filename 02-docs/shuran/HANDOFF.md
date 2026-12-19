---
event_date: "2026-12-19"
recorded_at: "2026-12-19 01:57:16"
domain: "work"
type: "component"
client: "codex"
author: "agent"
agent_role: "models"
status: "active"
superseded_by: null
---

# 《天衣·昨日之火》｜舒然给航驰的模型交接 v001

**先看这里。** 用 Godot 4.7.2 Standard，以 `06-game/` 为资源根。在主程分支已有的 Main 上把 `character_scene` 设为 [Warden.tscn](../../06-game/models/warden/Warden.tscn) 即可试走。正殿 A 点另挂 [DoorPose.tscn](../../06-game/models/warden/DoorPose.tscn)。拿取演示单独实例化 [PickupSample.tscn](../../06-game/props/warden/PickupSample.tscn)，不用把演示玩家或输入配置带入正式关卡。三个入口互不依赖主场景。

本批基于舒然的守陵人 2.1 源件，全部 GLB 已烘成米制，+Y 向上、正面 −Z、根变换单位化。尺寸按 X 宽 × Y 高 × Z 深，含可见附件，来自网格或骨骼采样。外形与比例是游戏估算，未作历史测绘。保留 GLB 旁的 `.glb.import` 和脚本 UID。贴图内嵌，不需要外部下载。请勿给模型额外旋转半圈。

| 入口与完成度 | 可替换范围 | 当前限制 |
|---|---|---|
| `06-game/models/warden/Warden.tscn` · 可试装 | 第三人称 Visual、NPC 外观、衣甲及八段动作 | 不接管移动或碰撞，无专门跑步、坡面贴脚或任意目标伸手 IK |
| `06-game/models/warden/DoorPose.tscn` · A01/A04 共骨架试位 | 正殿 A 点深色人影和右腕同步 | 还缺第一人称独立手袖、A02 护腕、A03 裂铃和金影，不可当成完整合手 |
| `06-game/props/warden/Casket.tscn` · 可操作 | 在桌面或石台上作为拉环及取物样件 | 只转拉环，不能开盖。与前院双向铜环的规则不同 |
| `06-game/props/warden/Plinth.tscn` · 可放置 | 独立取物台 | 不替换固定柱础、门槛或 P 点纸面 |

![守陵人、铜匣和石台，标尺每格 25 厘米](preview/scale.jpg)

## 一、守陵人和衣甲

`06-game/models/warden/Warden.glb` 约 8.62 MiB，58,455 顶点、109,498 三角形。Idle 首帧约 0.639 × 1.831 × 0.617 m，盔缨高于 1.75 m 胶囊，足底距原点平面约 0.9 mm。胶囊半径 0.32、高 1.75 m 仍由 Player 管。刀鞘、甲裙、钥匙和盔缨只做视觉摆动，不增碰撞。盔甲与衣袖随角色蒙皮，未拆成换装件。

- `Rig/Skeleton3D` 有 37 根骨，Root、Hips、脊柱、头颈、双侧肩臂腕、Fingers、Thumb、腿足、裙甲、肩甲、Crest、Keys、Scabbard、UpperLid、LowerLid、Relic 与 Stand。Stand 是兼容保留骨。Relic 驱动 `RelicSocket`，运行时按名查骨。右腕为 `RightHand`，右手指为 `RightFingers` 和 `RightThumb`。
- Garment、Bronze、Visage 三个网格，五种双面材质。Guardian_Atlas 1536 × 1024、Portrait 1254 × 1254、Enamel 256 × 256 均为 PNG，分别承载衣甲、虚构面部与小件颜色。面部已修改鼻梁、鼻尖和眼睑。未附真人照片、源工程或原画。
- `Rig/AnimationPlayer` 以 60 Hz 采样，每段 40 条轨道。水平位移由控制器提供。帧号从 0 开始，循环尾帧与首帧重合。

| 名称 | 帧范围 | 驱动建议 |
|---|---|---|
| Idle / Hold | 0–204 / 0–192 | 空手 / 持匣待机，循环 |
| Walk / Patrol | 0–64 / 0–100 | 正常走 1.278 m/s，慢走 0.561 m/s，循环 |
| Jump | 0–108 | 单次，约 34–64 帧腾空。独立播放时髋部包含约 0.306 m 腾空量 |
| Retrieve | 0–156 | 单次，第 71 帧触发握紧，第 73 帧开始抬匣 |
| Carry / Swim | 0–72 / 0–126 | 持匣 0.989 m/s，蛙泳 1.010 m/s，循环。水位、浮力与水中碰撞由关卡提供 |

在航驰的 [PR #6 快照](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/tree/1ada71b01de0d56ad02a1b57f4efbf3c130a7297/06-game) 中，可在实例进树前设置 Main 的 `character_scene`，或运行后调用 `$Player.replace_visual(preload("res://models/warden/Warden.tscn"))`，两种选一种。Player 每帧调用 `pose(delta, speed, vertical, grounded, phase, turn)`，切换待机、步行与腾空。腾空时抵消骨骼自带的高度，避免叠加。适配参考起跳速度 5.5 m/s。现有主程 3.1 / 6.4 m/s 超过动作原速，倍率上限 1.65，快走和冲刺会滑步。不要直接替换正式跑步和精确爬坡逻辑。第一人称会隐藏全身。

独立 NPC 可调用 `play_clip(&"Walk", 0.16)`。取匣用 `play_clip(&"Retrieve", 0.0, true)`，监听 `grip_closed`、`clip_ended(clip_name)`。取物期间调用方锁住移动与转向。单次结束后接 Hold，持物行走接 Carry。取消或退出游泳时显式切回 Idle。正式场景不要同时用两个动画系统驱动同一骨架。

## 二、A 点深色人影与腕部接口

[抬腕、半程停顿、继续和松手预览](preview/lift.mp4) · [落腕](preview/door0.jpg) · [抬腕](preview/door2.jpg)。预览为 Godot 独立布景，取 D 点参数，1280 × 720、垂直 FOV 67°，标尺 1.75 m，每格 0.25 m。正殿射线另在 PR #6 快照验证。

将 `DoorMarks.tscn` 放在 `World/LandmarkSlot` 下，单位变换。把 DoorPose 挂到 `DoorMarks/A`，A 已完成朝向。根缩放 1，内部 Figure 按 0.95557 等比缩至含缨约 1.75 m。暗靛双面覆盖材质复用同一 GLB，设 `silhouette = false` 可看原衣甲。无碰撞，不占用玩家相机。

```gdscript
var figure = preload("res://models/warden/DoorPose.tscn").instantiate()
marks.get_node("A").add_child(figure)
figure.set_lift(0.48)  # 暂停输入后保持。松手时由玩法把数值逐步降到 0。
```

右上臂、前臂按长度解算，手腕相对 A 从 (0.305, 1.15, −0.30) 升至 Y = 1.53。Grip_R 相对腕心 (0, 0.08, −0.14)。起始世界腕位 (−0.105, 8.35, −39.25)，握位 (−0.105, 8.43, −39.11)。`SyncWrist_R/Bell_R` 是待装配吊耳标记。握点是对齐参考，尚未验证绳径、指腹接触或铃舌。A05 建议复用另一实例，独立材质与时钟。撤影只移除金色实例。

## 三、朱漆铜饰匣与石台

![取匣后](preview/take104.jpg)

**铜匣。** `06-game/props/warden/Casket.glb` 约 0.30370 × 0.14352 × 0.20685 m，Vessel 与 Ring 两件，4,076 三角形。VesselFinish、RingFinish 共用内嵌 256 × 256 Palette。无骨骼，拉环直接由脚本转动。根为 Relic 持物基准，底面在 Y = −0.06852。LeftGrip / RightGrip 是局部 (∓0.16231, −0.01189, 0.00955) 的指根参考。腕心相对匣约 (∓0.16852, −0.00926, 0.08704)。持匣走时匣心相对角色 X ±0.029、Y 1.105–1.133、Z −0.355 至 −0.323 m。

[垂下](preview/chest.jpg) · [抬起](preview/turn.jpg)。`Visual/Ring` 的轴心与 RingPivot 重合，局部 (0, 0.003704, −0.103704)。绕本地 +X 在 0–75° 范围转动。Body/Shell 是贴合闭合外廓的单盒，不为小环另加刚体。物件层 3（位值 4），掩码 2，拿起后下一物理帧禁用盒碰撞。匣正面有环，默认取匣站位看到背面。若需先操作拉环，从正面接近。

- 航驰在台面放好后调用 `register_interactable(casket)`。沿用 Contact 的距离、朝向和遮挡筛选，再传 `operate(phase, strength, dt)`。也可直接 `drive_ring(0.6)`，松开用 `release_ring()`。按住到顶不会重复发满程事件。设置 `blocked = true` 会拒绝操作并回落。
- 雪玉读取 `state_changed(id, value)` 或 `ring_value()`，0–1 对应真实角度。默认 id 为 `warden_ring`，多实例请各设不同的 item_id。胜负由玩法判断。李敏可在首次到顶、回到 0 或握住时各触发一次音效。持匣期间撤销交互目标，放回后再注册。
- **石台。** `06-game/props/warden/Plinth.glb`，0.39630 × 0.95926 × 0.32407 m，2,352 三角形，StoneFinish 与内嵌 Palette。无骨、无动画，原点为底面中心。Base、Shaft、Cap 三盒近似碰撞，层和掩码同铜匣。匣根对齐 Seat (0, 1.02778, 0)，角色双脚对齐 Stance (0, 0, 0.66667)，朝向与石台一致。勿将 Seat 当作台面高度。

**复现。** 在独立试装场景实例化 PickupSample，调用 `start_pickup()`。站位偏差超过 2 cm、朝向误差超过约 3.6°、离座超过 5 mm、拉环尚未落下或重复发起都会拒绝。握紧时把同一个匣重挂至 RelicSocket，末尾进入 Hold。`reset_sample()` 支持中途撤销与复位。该样例只示范接线，不改变关卡玩家的位置、输入或任务状态。正式流程由主程按 Stance 走位，按样例接线，勿直接传送玩家。

## 四、复测与来源

仓库根目录运行以下命令。若当前 develop 尚无 `06-game/project.godot`，先用 Godot 4.7.2 建独立空工程，保留 models 与 props 的相对路径，在测试工程中执行。不能把临时配置提交到共享目录。

```sh
godot --headless --path 06-game --import
godot --headless --fixed-fps 60 --path 06-game --script res://props/warden/CheckWarden.gd
```

模块预期 `WARDEN 38 checks, 0 failures`。三份 GLB 通过 Khronos 验证，无错误或警告，衣甲和脸部两张非二次幂贴图仅有信息提示。已核对角色法线、权重、绑定矩阵和六段循环。已在航驰 1ada71b 的独立副本以无窗口轻量模式试装 Main，验证替换、单相机、行走、跳跃落地、物件注册和腕位。八次 D 至腕部射线采样均无遮挡，腕心与定位误差低于 1 mm。未在 develop 主场景合并验收，未测真人操控、实机性能、长时穿插、铃绳、音效或剧情成功条件。

**来源。** 舒然授权本次原创建模、程序动画及演示资料在项目公开仓库交付。虚构角色采用 OpenAI 生成图辅助纹理，器物为自制参数化几何与配色。参见 [守陵人](../../03-assets/library/shuran/ming-warden/v001/ASSET.md)、[铜匣](../../03-assets/library/shuran/lacquer-casket/v001/ASSET.md)、[石台](../../03-assets/library/shuran/stone-plinth/v001/ASSET.md) 三张登记卡。原始 Blender、生成过程和调试包留本地。团队 develop 1cc752a 确认 D-001。本次按舒然要求和航驰 PR #6 的 Godot 快照试位，不提前改写团队全局决定。
