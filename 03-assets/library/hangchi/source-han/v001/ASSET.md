---
event_date: "2026-12-19"
recorded_at: "2026-12-19 08:46:00"
domain: "work"
type: "asset_record"
client: "codex"
author: "agent"
agent_role: "asset_record"
status: "active"
superseded_by: null
asset_id: "source-han"
owner: "hangchi"
version: "v001"
usage: "project"
source: "Adobe Fonts 官方仓库，简体中文区域版 OpenType 原件"
license: "SIL Open Font License 1.1，保留字体名 Source"
file: "06-game/integration/embers/ui/fonts/SourceHanSerifCN-Medium.otf"
---

# 《天衣》简体中文字体

[字体目录](../../../../../06-game/integration/embers/ui/fonts/)保留 Adobe 发布的两份 OTF 原件、版权声明、许可全文和[文件校验值](../../../../../06-game/integration/embers/ui/fonts/SOURCES.txt)。没有改名、裁剪、合并或生成替代字形。

| 用途 | 发行文件 | 原始许可 |
|---|---|---|
| 开场独白、片名副题、对白、章题与案卷 | [Source Han Serif CN Medium 2.003](https://github.com/adobe-fonts/source-han-serif/blob/7889f11bf31170b5d092a083b357c8c8130f89e0/SubsetOTF/CN/SourceHanSerifCN-Medium.otf) | [Adobe 2017–2022](https://github.com/adobe-fonts/source-han-serif/blob/7889f11bf31170b5d092a083b357c8c8130f89e0/LICENSE.txt) |
| 键帽、时间、图注和操作信息 | [Source Han Sans CN Medium 2.005](https://github.com/adobe-fonts/source-han-sans/blob/a4f7cf94edfb9d7ffbdfc4841de276358bd7e0f2/SubsetOTF/CN/SourceHanSansCN-Medium.otf) | [Adobe 2014–2025](https://github.com/adobe-fonts/source-han-sans/blob/a4f7cf94edfb9d7ffbdfc4841de276358bd7e0f2/LICENSE.txt) |

两者均可随商业软件嵌入和再分发。分发时保留版权声明和各自的 OFL 1.1 全文，字体自身沿用原许可，不得单独售卖字体。修改版本使用保留名称需权利人许可。游戏其他代码与美术各自适用原授权。

[lettering.gd](../../../../../06-game/integration/embers/lettering.gd) 离线预载，关闭系统字体回退。[type.gd](../../../../../06-game/integration/tests/type.gd) 逐字检查两种字形，包括「祾」「缂」。[本机导出脚本](../../../../../06-game/integration/tests/export_macos.sh)另外将许可和出处放入应用包的 Contents/Resources/Fonts，便于直接阅读。
