---
event_date: "2026-12-19"
recorded_at: "2026-12-19 03:03:39"
domain: "work"
type: "component"
client: "codex"
author: "agent"
agent_role: "asset_record"
status: "active"
superseded_by: null
asset_id: "kesi-loom"
owner: "hangchi"
version: "v001"
usage: "project"
source: "2026-12-19 航驰现场设计要求，Codex 生成并调整程序网格、材质与姿态"
license: "本项目原创，供本项目使用。未植入外部原图、模型或个人数据，公开发布由团队决定。"
file: "06-game/integration/embers/kesi/loom.gd"
---

# 红衣 · 缂丝机与残样

以本项目 9bf1ce3 的织样辨认为玩法依据，航驰负责接入。玩家观察断处，持梭将红纬送到色界，亲手松指。复原样、压火织样和今日展台对应同一火章。失火与器物位置为虚构，纹样、节奏和尺寸均按第一人称体验设计，不能当成定陵实物复原。

## 依据与创作

- 参考[苏州非物质文化遗产信息网的苏州缂丝织造技艺](https://szfy.wglj.suzhou.com.cn/fy-project/50)的通经断纬做法。[上海博物馆相关图文](https://www.shanghaimuseum.net/mu/frontend/pg/m/article/id/I00004439)用于观察机架和梭子，[中国工艺美术馆](https://www.gmfyg.org.cn/learning/detail/519)用于观察经线分层。游戏不收录网页原图。历史语境、机具细节和衣饰出处待李敏校订。
- Codex 按「斜光照出木构接头和丝线，双手分工，收梭后能从案卷认出同一片火章」编写 GDScript、Godot Shader 和原创路径。构建机梁、木轴、榫、筘、储梭槽、分色小梭、断纬余丝与烟损。依现场评审调整经线远观采样、拇指夹持、腕部阴影、松手回弹、铜铃净空和按下快门的时序。没有外部模型或贴图输入。
- 位置在主场景 World/LandmarkSlot 下 (−3.78, 0, −0.34)，+Y 朝上，织工由 +Z 面向 −Z。机床高 0.872 米，织幅宽 0.708 米，前织口局部 (0, 0.872, 0.122)。274 根可见经线用于解释结构，密度经过夸张。手梭长 0.184 米，原点为左梭尖，夹持点 (0.146, 0.006, 0.001)。舒然可用分件模型替换 [机架](../../../../../06-game/integration/embers/kesi/frame.gd) 与 [梭具](../../../../../06-game/integration/embers/kesi/tools.gd)，保留色界、线头出口和夹持点。

## 验证和限制

固定的色块与金线由 [bake_brocade.gd](../../../../../02-docs/hangchi/atelier/bake_brocade.gd) 调用本项目的手绘曲线与 brocade.gdshaderinc 生成，纹理为 2048 × 2304 的 kesi_dye.png。RGB 为开平方的染色值，A 为金线覆盖率。导入时启用多级纹理，关闭透明边缘修补。这个通道不能用作透明度。实际经纬明暗、焦损退去、松动的红纬、指腹形变和梭具遮光由引擎实时求值。替换火章路径时须重烘染色纹理，再和女子手里的织样、现代展台核对。

Godot 4.7.2 Standard，Metal 1920×1080。本地 feature/world，PR #6 尚未包含这些变更。integration/tests 下的 red.gd 验证未到色界、过界、辅助和留样，atelier.gd 检查 149 帧双手位置及案卷实拍 704×396，loom_motion.gd 检查走近时的闪烁，performance.gd 按阶段计时。织造只取最后一梭，无整幅织造模拟。近景保留线材几何，远观采用像素覆盖估算。新模型接入后要复测相同动作和归档视角。
