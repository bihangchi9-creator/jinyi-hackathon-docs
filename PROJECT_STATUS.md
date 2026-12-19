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

# 《天衣·昨日》项目总览

**[D-003 四人提示词](02-docs/hangchi/godot/PROMPTS.md) · [舒然米制表](02-docs/hangchi/godot/assets.csv) · [世界工程 #6](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/pull/6)**

**Godot 4.7.2 Standard · 单人第一人称 3D 解谜 · 北京昌平定陵祾恩殿与门前月台**

> 每次梁一落，我就回到同一个早晨。这一次，我要把人都带出去。

玩家是守陵人。每次睁眼，手腕上都是同一只裂铃。第一次，他看清了织女怎么走出火场。第二次，他终于腾出手救下工匠。两个人都已站在门外，门里怎么还有人？

**D-003 · 12 月 18 日现场决定**　航驰确认以 [V5 故事大纲](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/blob/ee44e964343ed65a4e7b42c96607452c149bce08/02-docs/xueyu/tianyi-yesterday-v5.md) 为基线，立即回到 Godot 4.7.2。引擎方向取代 D-002 中对应条目，保留故事、团队分工与素材。雪玉的 [V6 交互详案](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/blob/14d09aac6b0c61a46cf7d9f88a1a68dfe88b2545/02-docs/xueyu/tianyi-yesterday-v6.md) 供制作和试玩，具体按键、数值、过关判定仍可调整。建议题目《京师之枕》，最终登记待核。首玩目标 11–14 分钟，赛规要求核心体验 10–30 分钟，尚无完整实测。

[决定记录](DECISIONS.md) · [团队公告](BROADCAST.md) · [建模交接](02-docs/hangchi/godot/SHURAN.md) · [当前 PR](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/pulls) · [现场核对表](01-admin/CHECKLIST.md)

## 同一扇门，三轮记忆和一个尾声

下表含剧透。对首次试玩的人只说开头那句话。

| 时刻 | 玩家亲手做什么 | 玩家怎样知道自己做到了 |
|---|---|---|
| 清晨到火场 · B 织架 → A 绳架 | 回拨竹梭，分别在宽、窄两道火尖的色界松手。循着火纹找到织女，拉高门挡并保持 | 松错只重来当前一行。成功后，织女带着布包跨出门槛，布尾留在门外 |
| 再回清晨 · A 绳架 → C 斜架 | 收回挂在单结上的金色手影，改挂双结，让旧动作同时拉住两根绳。走到侧面回拨斜架 | 单结只能开门，双结才能卸力。工匠抽楔脱身，出门后用木楔撑住门挡 |
| 门外回望 · D 石阶 → A 原位 | 再次收回金影，随意举腕、停顿、再举腕，走近让两条红绳重合 | 金影退去，深色人影仍握着绳，连玩家临时决定的停顿都能跟上。护腕上歪掉的第三针和裂铃让玩家认出自己。两人已经安全，自己留在了梁下 |
| 今天 · 同一处空阶 | 回拨让殿宇升起，再松手回到遗址。孩子举起蜡笔时，玩家主动摇铃 | 护陵员第一次因这声铃回头，把纸垫到笔下。孩子画出第一轮的火纹，石面干干净净 |

**一条操作贯穿全程。** 玩家能走动、观察，按住让眼前的物件沿原轨迹退回，在合适的位置松手。金影只重演已经做成的动作。第三轮的人影直接跟随这一刻的输入。把两者放在同一个握绳点，玩家才有机会亲自验证猜想。

## 四个人现在怎么接

| 负责人 | 当前交付 | 接给谁 |
|---|---|---|
| [航驰](team/hangchi/AGENTS.md) · `feature/world` | 世界、整体风格、第一人称移动、相机、碰撞和 Godot 集成。先定 D 看 A 的视线与通行宽度 | 世界 Agent 对照现有模型，向舒然发当轮清单，逐件写明用途、挂点、交付位置与验收画面 |
| [舒然](team/shuran/AGENTS.md) · `feature/models` | 优先试右手与袖口、三针护腕、裂铃、撑门剪影、可撤金影和门洞。手臂共用一套骨架 | 给航驰带标尺的门外预览，给雪玉握点、轴心和可动范围。缺采风素材直接向航驰说明部位和角度 |
| [雪玉](team/xueyu/AGENTS.md) · `feature/gameplay` | 叙事、玩法、关卡、局部失败与重试。先拆开“旧动作回演”和“当前举腕同步” | 与航驰确定抓取距离、承重与放手条件，向舒然确认双钩、楔位和动画需求 |
| [李敏](team/limin/AGENTS.md) · `feature/audio` | 史料、授权、声音模型、空间音效和环境细节。先区分裂铃一脆一哑、木槌与纸声 | 给雪玉触发和停止条件，给舒然服饰与工艺依据，汇总素材来源与 AI 创作记录 |

### 首次联调建议

1. **先静音验证 D → A。** 在门外撤掉金影，门仍立着。挑一个临时节奏举腕两次，走近合手。在对白揭晓前问试玩者“门里那个人是谁”。若看不出来，先改视线、袖口和动作同步。
2. **接今天的纸和铃。** 让试玩者自行决定何时摇铃，亲眼看见护陵员垫纸。对照检查纸上有火纹、石面无痕。
3. **补齐前两轮。** 分别试错一梭、挂错一次钩、提前放手一次。应能原地修正，已走出门的人不会消失。最后用同版工程测首玩时长、无声模式、重开和离线演示。

## 先对齐再精修

- [24 项 Godot 米制资产表](02-docs/hangchi/godot/assets.csv)用于盘点。舒然按世界 Agent 当轮清单开工，无需一次做完。A01–A05 和 D04 可先粗模。A06 两钩中心距原表为 0.30 米，V6 第 6.3 节约 0.58 米。先把两钩做成独立可移动件，航驰和雪玉实测后再定。
- Godot 使用米制，Y 向上，−Z 入殿，+X 向右。A 绳架、B 织架、C 斜架、D 回望沿用。用实际正殿校准门槛、碰撞与视线。旧厘米制坐标停用。V6 的 W 楔位、T 绳尾、P 垫纸点先作候选。
- V6 把举腕摇铃与抓物分键，并提出木楔实际承重后再撤影、整殿回升到顶再松手、笔落到纸面才结算。这些细节交雪玉和航驰试玩确认。版本号不自动替代团队决定。

## 依据和现状

**文化取材。** 地点取定陵祾恩殿及遗址，身份通过织工与当代护陵员的动作体现，器物和服饰通过竹梭、织样与衮服纹样出现。缂丝“通经断纬”转成可失败的规则，竖经贯通，彩纬要在局部色界折返。两道火尖是玩法简化。史料线索见 [V6 第 12 节](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/blob/14d09aac6b0c61a46cf7d9f88a1a68dfe88b2545/02-docs/xueyu/tianyi-yesterday-v6.md)，由李敏逐项核对出处与授权。火灾传说、虚构营救和守陵人身世须分开说明。门挡装置和尺寸属于关卡设计。

**现在从哪里继续。** [Godot 工程 #6](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/pull/6) 的 [96bea8a](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/tree/96bea8a980aa1dd4ecc787eb14e1a1b6a352eabe/06-game) 已包含 [#4 快照](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/pull/4)。从 `feature/world` 最新工作继续，保留本地进展。工程显示《松风入阙》是旧世界原型的名字。[旧版验证](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/blob/96bea8a980aa1dd4ecc787eb14e1a1b6a352eabe/02-docs/hangchi/Validation.md)涵盖世界、行走和铜环样件，《天衣·昨日》三轮、尾声与打包还需联调。

[雪玉 #3](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/pull/3) 含 V5、V6 及二维交互示意。[#7](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/pull/7) 保留模型参考和迁移草稿，暂停引入其工程、旧口令和 UE 目录规则。[《归安·隔世同工》](05-demo/tonggong/README.md) 继续独立保留。

**现场节点。** 按[赛务清单](01-admin/CHECKLIST.md)，北京时间 12 月 19 日 10:00 中期核验、23:00 提交截止，12 月 20 日 10:30 开始演示。提前留好同版离线包、录屏、来源清单及 AI 工作记录。以现场最新通知为准。

[航驰进度](team/hangchi/PROGRESS.md) · [雪玉进度](team/xueyu/PROGRESS.md) · [舒然进度](team/shuran/PROGRESS.md) · [李敏进度](team/limin/PROGRESS.md) · [资产库](03-assets/README.md)
