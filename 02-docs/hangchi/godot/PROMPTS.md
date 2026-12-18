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

# D-003 · 回到 Godot 4.7.2 · 四人接续口令

直接复制自己名字下的整段给当前 Agent。项目方向按 [D-003](../../../DECISIONS.md)，[V5 大纲与 V6 提案](../../../PROJECT_STATUS.md)的区别保留。开发中不要丢弃本地工作。

## 飞书群

> 紧急同步 D-003，今晚立即回到 Godot 4.7.2。保留《天衣·昨日》的剧情、已有模型、声音和采风资料。别再等 UE 下载。世界从 #6 继续，#4 已包含在内。各自在原分支工作。先把门外撤金影、任意举腕同步、走近合手和今天摇铃垫纸做通。请把自己名字下的口令发给 Agent，回一句“已收到 + 正在做什么 + 卡点”。入口 https://github.com/bihangchi9-creator/jinyi-hackathon-docs/blob/task/hangchi/project-brief/02-docs/hangchi/godot/PROMPTS.md

## 航驰 · 世界与集成

```text
我是航驰。现场决定 D-003，立即用 Godot 4.7.2 Standard 继续《天衣·昨日》，停止 UE5 迁移。先读 https://github.com/bihangchi9-creator/jinyi-hackathon-docs/blob/task/hangchi/project-brief/PROJECT_STATUS.md 和 https://github.com/bihangchi9-creator/jinyi-hackathon-docs/blob/task/hangchi/project-brief/02-docs/CONTRACT.md，再交叉核对 develop 公告与 team/hangchi 协议。
保留所有未提交内容和暂存区，只在 feature/world 接着做。已发布基线是 #6 的 96bea8a，已含 #4。先比较工作区、远端和该提交，已有更新就接最新版。禁止重置、重复合 #4、把 UE 工程拷进来或改队友分支。
先验证 06-game/project.godot 能导入运行。复用现有 Main、World、Hall、Player 和碰撞，补第一人称开局，优先把殿门前后做成可玩的区域，保留原有世界。先实测门槛、净空、A 握绳点和 D 视线。马上对照舒然已有模型发当轮清单，逐项给 ID、尺寸、挂点、路径、验收画面。缺现场参考直接告诉我要哪个部位、哪个角度。
先做 D 门外收回金影、看见暗手仍在、玩家任意举腕停顿时两只手同步、走近合手，再接今天摇铃垫纸。D 远眺与近身操作分开，优先试 V6 的近处绳尾，不要放大整场抓取半径。旧样件用 E，空格已绑定跳跃。与雪玉确认后统一映射，不能摇铃同时起跳，取消或失焦不能触发成功。再接 B 的两次回梭和 C 的卸力抽楔。
用真实键鼠验走近、走远、误操作、重试、静音和重开。简报列明已跑通、占位、阻塞。只更新本人范围和 #6 的 Godot 说明，含 06-game/README.md 的过期引擎描述。团队公告由 #5 维护，不重复编号。只按已有授权更新 PR，不合并。
```

## 舒然 · 精模与可动件

```text
我是舒然，按 D-003 切回 Godot 4.7.2，在 feature/models 保留现有源模型和未提交文件。先读 https://github.com/bihangchi9-creator/jinyi-hackathon-docs/blob/task/hangchi/project-brief/02-docs/hangchi/godot/SHURAN.md 和同目录 assets.csv，再核对 team/shuran 协议、世界 Agent 当轮清单与已有资产。旧 UE 分支仅查原始参考，不执行旧导入指令。
首批只做 A01–A05 和 D04 的可调粗模。右手和袖口、三针白线护腕、裂铃、撑门暗影、金影遮罩、门框与门槛。前景和暗影共用骨架方案，金影复用网格，撤掉金影时暗影仍在。已有模型先试导，别重做。不要把铰点、钩距和门洞烘死。
优先 GLB，遮罩交 PNG。Godot 米制、Y 向上，场景向 -Z 入殿。用 1 米标尺和 1.75 米人形复核。按 source_path 放入 06-game/models 或 props，附挂点、活动范围、预览、来源卡和未验项，不改主地图。需要实景就列具体部位与拍摄角度给航驰。先报已可复用、正在做、等谁确认。
```

## 雪玉 · 关卡与玩法

```text
我是雪玉，现场 D-003 切回 Godot 4.7.2。读 https://github.com/bihangchi9-creator/jinyi-hackathon-docs/blob/task/hangchi/project-brief/PROJECT_STATUS.md 和 https://github.com/bihangchi9-creator/jinyi-hackathon-docs/blob/task/hangchi/project-brief/02-docs/CONTRACT.md 及 team/xueyu 协议。在 feature/gameplay 继续，保留既有 V5/V6 资料。V5 是主线，V6 是试做方案。只在 gameplay、ui 和本人目录交付。用 GDScript 与独立场景，向航驰交接接口，不改输入配置和主场景。
先做一个能独立测试的撤影与举腕片段。门已经撑住才能撤，金影沿旧动作退去，暗影读取本帧举腕，任意停顿都能跟随。走近且手腕对位才合手。接今天主动摇铃、纸接住笔，接着做两行色界松手与单结改双结、斜架卸力和抽楔。先和航驰对齐空格跳跃冲突、失焦取消与近身绳尾。动作必须来自真实物件和输入。每步交成功、失败、局部恢复及静音反馈，不让 HTML 示意替代实机结果。
```

## 李敏 · 依据与声音

```text
我是李敏，D-003 确定 Godot 4.7.2。先读 https://github.com/bihangchi9-creator/jinyi-hackathon-docs/blob/task/hangchi/project-brief/PROJECT_STATUS.md 和 https://github.com/bihangchi9-creator/jinyi-hackathon-docs/blob/task/hangchi/project-brief/02-docs/CONTRACT.md 及 team/limin 协议。继续 feature/audio，保留原始声源，优先交裂铃一脆一哑、门闩木楔、纸张滑入和笔杆回敲。交可在 Godot 独立试听的 WAV 或 OGG，注明声源位置、触发、停止、循环、静音替代、来源与许可。一次举腕只响一组铃，不能近手和远手叠音。史料核对地点、织工、缂丝和服饰，火灾传说和营救虚构分开写。只改本人 audio、details 与资料目录，未获授权的原片、人像和声纹不上传。
```

## 只读接收

在团队仓根执行。下列命令只更新专用引用，不切分支、不碰暂存区。

```bash
git fetch --no-tags --no-write-fetch-head https://github.com/bihangchi9-creator/jinyi-hackathon-docs.git refs/heads/task/hangchi/project-brief:refs/jinyi/brief-review &&
git show refs/jinyi/brief-review:BROADCAST.md &&
git show refs/jinyi/brief-review:02-docs/hangchi/godot/PROMPTS.md
```

[四人开工说明](../../../START.md) · [工程接口](../../CONTRACT.md) · [源模型清单](assets.csv) · [世界工程 PR #6](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/pull/6)
