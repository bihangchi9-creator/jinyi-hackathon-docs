---
event_date: "2026-12-19"
recorded_at: "2026-12-19 02:45:40"
domain: "work"
type: "component"
client: "codex"
author: "agent"
agent_role: "asset_record"
status: "active"
superseded_by: null
asset_id: "keeper-hand"
owner: "hangchi"
version: "v001"
usage: "project"
source: "2026-12-19 航驰现场设计要求，Codex 生成并调整程序网格、材质与姿态"
license: "本项目原创，供本项目使用。未植入外部原图、模型或个人数据，公开发布由团队决定。"
file: "06-game/player/hand_skin.res"
---

# 守陵人手、腕带与裂铃

在《天衣·昨日之火》第一人称调查、回溯、穿梭和扣环时使用。门内人影佩戴同一件腕带。舒然如提供替换件，由航驰在玩家和集成侧验收。造型为创作，三针与裂铃属于虚构案件。

## 制作和修改

- Codex 按「东方风格化写实，合手时可以在三十厘米内认出同一处修补」生成 [造型脚本](../../../../../02-docs/hangchi/atelier/sculpt_hand.py)。使用 NumPy、SciPy、scikit-image 在本地生成连续曲面和权重，毫米换算成米，由 [Godot 烘焙脚本](../../../../../02-docs/hangchi/atelier/bake_hand.gd) 导出。工具与二进制中间结果不参与游戏运行。没有人体扫描或第三方手模。
- 现场美术评审提出指节过鼓、袖筒过硬、针线悬空、铃面裂痕过黑。调整掌指交界、指腹、束袖、六处针眼、铃体内外壁与铜绿过渡。玩家手保留，织女衣袖另由肩肘腕驱动。
- [wrist.gd](../../../../../06-game/player/wrist.gd) 根节点在腕带中心。指尖指向 −Z，手背向 +Y。Grip_R 位于 (−0.004, −0.029, −0.115)，Bell_R 位于 (−0.046, 0.0033, 0.012)。16 骨、35,144 个顶点和 70,284 个三角形，旋转由握力驱动。交互用指端节点和局部握点，不从画面反推。
- [tailor.gd](../../../../../06-game/player/tailor.gd) 的 SUTURES 供两处腕带和簿中夹布共用。针长约 24、15、21 毫米，末针外倾。夹布的针脚等比放大 2.57 倍以便平视阅读。铃身独立转动，铜壁在裂缝处真实断开。

## 验证

Godot 4.7.2 Standard、Metal 1920×1080。用 integration/tests 下的 atelier.gd 检验夹梭、定色与离布间隙，用 interface.gd 检验 41 档举腕时两只铃与操作区的关系，morning.gd 检视值守簿、双腕与挂环。均在 feature/world 本地工作区完成，PR #6 尚未包含这次变更。仍需在正式角色袖口上复测穿插。
