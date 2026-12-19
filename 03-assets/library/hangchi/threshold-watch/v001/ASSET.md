---
event_date: "2026-12-19"
recorded_at: "2026-12-19 05:25:48"
domain: "work"
type: "asset_record"
client: "codex"
author: "agent"
agent_role: "asset_record"
status: "active"
superseded_by: null
asset_id: "threshold-watch"
owner: "hangchi"
version: "v001"
usage: "project"
source: "舒然 ming-warden/v001，62937c21ad8abaceff03e18702324037af8fd688。航驰在集成侧装配门内角色"
license: "依舒然授权，可在《天衣·昨日之火》项目内复制、修改、装配并随团队仓库分发。未向其他项目授予独立许可"
file: "06-game/integration/embers/cast/Threshold.scn"
---

# 门内守陵人

原件和制作说明见[舒然的资产卡](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/blob/62937c21ad8abaceff03e18702324037af8fd688/03-assets/library/shuran/ming-warden/v001/ASSET.md)。舒然制作参数网格、蒙皮和关键帧，使用 OpenAI 图像生成辅助处理服饰和脸部纹理。服饰、装饰和比例是虚构角色造型，史实边界待李敏复核。人物手上三针与裂铃属于案件线索。

门内角色使用 [Threshold.scn](../../../../../06-game/integration/embers/cast/Threshold.scn)。原始 GLB 的 SHA-256 为 `08b9922cc260526980cf76a851f9d2a69de43ec0baf15823df1fb4721409ddda`。在隔离的 4.7.2 Standard 环境中按原导入记录加载，由 [fit_warden.gd](../../../../../02-docs/hangchi/atelier/fit_warden.gd) 切除右掌与指面 1,478 个三角形，保留 37 骨、108,020 三角形与 Idle 待机，适配殿内逆光。导出一个自含场景，原模型和原导入记录保持不变。

[warden.gd](../../../../../06-game/integration/embers/warden.gd) 在原腕心坐标解算肩肘，固定回拨骨架参考姿态。肩衬沿甲片边沿收口。调用[原版腕带](../../keeper-hand/v001/ASSET.md)与手掌，只在门内人物实例调整袖里。玩家第一人称手位、针距、铃身、脚印与值守簿触发顺序保留。启动参数 `--original-watch` 可在用户参数区临时恢复旧人物，便于对照。
