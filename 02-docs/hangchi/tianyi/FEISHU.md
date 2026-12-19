---
event_date: "2026-12-18"
recorded_at: "2026-12-18 21:44:48"
domain: "work"
type: "component"
client: "codex"
author: "agent"
agent_role: "ue_asset_coordinator"
status: "active"
superseded_by: null
---

# 可直接转发给舒然

舒然，《天衣·昨日》按 V5 做 UE5 第一人称。你留在 feature/models，先做 A01 右手和可换袖口、A02 三针白线护腕（最短一针歪）、A03 裂口铜铃。A04 先做撑门人轮廓，A05 金影复用同一只手和骨架，D04 只搭净宽 280、净高 220 厘米的可调门框。先别精做整殿。首验从门外看，撤掉金影后，深色人影还能跟着我举腕、停住、再举腕。

交接分支 task/hangchi/tianyi-ue。仓库里已有 5 张现场参考，柱础和台沿先看 05、03。缺图可搜「明定陵 祾恩殿 遗址 月台」「苏州缂丝 通经断纬 回纬」，或把资产编号、缺哪个部位、要什么角度发我，我来补。网上图片先核授权。

任务单 https://github.com/bihangchi9-creator/jinyi-hackathon-docs/blob/task/hangchi/tianyi-ue/02-docs/hangchi/tianyi/SHURAN.md
逐件规格 https://github.com/bihangchi9-creator/jinyi-hackathon-docs/blob/task/hangchi/tianyi-ue/02-docs/hangchi/tianyi/assets.csv
现场图和补图办法 https://github.com/bihangchi9-creator/jinyi-hackathon-docs/blob/task/hangchi/tianyi-ue/02-docs/hangchi/tianyi/PHOTOS.md

## 给建模 Agent

> 把下面这段贴给你的 Agent。

```text
我是舒然，接手《天衣·昨日》UE5 建模。先读本次未合并的交接分支，保留我当前工作区和暂存区，别切换到航驰的分支。
https://github.com/bihangchi9-creator/jinyi-hackathon-docs/blob/task/hangchi/tianyi-ue/02-docs/hangchi/tianyi/SHURAN.md
沿链接读 assets.csv、正殿 GLB 出处卡，以及 PHOTOS.md 和个人协议。先在 feature/models 做 A01–05、D04。门槛中心为零，+X 入殿，+Y 向右，Z 向上，厘米，净宽暂按 280。前景和深色人影同一套腕骨与挂点，金影可单独撤回。第一批只交 06-game/models/ 或 06-game/props/ 下的源模型与标尺预览，附来源卡，别改主地图和工程设置。请先报告现有可复用件、缺的两个真实参考角度和第一批交付位置。缺素材直接向航驰要，其余先粗模。验收时从 D 看 A，撤去金影后还有深色人影，静音时能看见他跟着我举腕、停顿、再举腕。说明模型预览和 UE 实测分别做到哪一步。以团队 develop 已生效的编号记录个人回执。未经授权不推送。
```

## 已在仓库工作的 Agent 可只读获取

```bash
git fetch --no-write-fetch-head --no-tags https://github.com/bihangchi9-creator/jinyi-hackathon-docs.git refs/heads/task/hangchi/tianyi-ue:refs/jinyi/tianyi-review
git show refs/jinyi/tianyi-review:BROADCAST.md
git show refs/jinyi/tianyi-review:02-docs/hangchi/tianyi/SHURAN.md
git show refs/jinyi/tianyi-review:02-docs/hangchi/tianyi/assets.csv
git show refs/jinyi/tianyi-review:02-docs/hangchi/tianyi/PHOTOS.md
```

本地有同名文件时请另取空目录。提取参考件可在仓库根执行 `git archive refs/jinyi/tianyi-review 03-assets/library/hangchi/tianyi-hall-reference/v001 | tar -x -C "$OUT"`，先把 OUT 设为仓库外的空目录。收到提示后由本人或主写 Agent 记录回执。推送和开 PR 不代表已读。
