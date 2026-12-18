---
event_date: "2026-12-18"
recorded_at: "2026-12-18 21:11:36"
domain: "work"
type: "component"
client: "codex"
author: "agent"
agent_role: "team_coordinator"
status: "active"
superseded_by: null
---

# 发给舒然和她的 Agent

> 舒然，先做一件能让人认出自己的东西。玩家在门外举腕，门里那个人连他临时停顿的节奏都能跟上。先做同一套右手和袖口、三针白线护腕（最短一针歪）、裂口铜铃、逆光撑门人，金影复用手模换材质。再搭一个能从门外看到手的门洞。绳子先占位，别先精修整座殿。
>
> 把下面这段贴给你的 Agent。

```text
我是舒然，接手《天衣·昨日》UE5 建模。先读本次未合并的交接分支，保留我当前工作区和暂存区，别切换到航驰的分支。
https://github.com/bihangchi9-creator/jinyi-hackathon-docs/blob/task/hangchi/tianyi-ue/02-docs/hangchi/tianyi/SHURAN.md
沿链接读 assets.csv、正殿 GLB 出处卡，以及 D-002 和个人协议。先在 feature/models 做 A01–05、D04。门槛中心为零，+X 入殿，+Y 向右，Z 向上，厘米，净宽暂按 280。前景和深色人影同一套腕骨与挂点，金影可单独撤回。第一批只交 06-game/models/ 或 06-game/props/ 下的源模型与标尺预览，附来源卡，别改主地图和工程设置。请先报告现有可复用件、缺的两个真实参考角度和第一批交付位置。缺素材直接向航驰要，其余先粗模。验收时从 D 看 A，撤去金影后还有深色人影，静音时能看见他跟着我举腕、停顿、再举腕。说明模型预览和 UE 实测分别做到哪一步。个人进度记录 D-002 收到、受阻或落实情况。未经授权不推送。
```

## 已在仓库工作的 Agent 可只读获取

```bash
git fetch --no-write-fetch-head --no-tags https://github.com/bihangchi9-creator/jinyi-hackathon-docs.git refs/heads/task/hangchi/tianyi-ue:refs/jinyi/tianyi-review
git show refs/jinyi/tianyi-review:BROADCAST.md
git show refs/jinyi/tianyi-review:02-docs/hangchi/tianyi/SHURAN.md
git show refs/jinyi/tianyi-review:02-docs/hangchi/tianyi/assets.csv
```

本地有同名文件时请另取空目录。提取参考件可在仓库根执行 `git archive refs/jinyi/tianyi-review 03-assets/library/hangchi/tianyi-hall-reference/v001 | tar -x -C "$OUT"`，先把 OUT 设为仓库外的空目录。收到提示后由本人或主写 Agent 记录回执。推送和开 PR 不代表已读。
