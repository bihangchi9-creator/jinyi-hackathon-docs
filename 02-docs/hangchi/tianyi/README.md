---
event_date: "2026-12-18"
recorded_at: "2026-12-18 21:50:00"
domain: "work"
type: "proposal"
client: "codex"
author: "agent"
agent_role: "world"
status: "proposed"
superseded_by: null
---

# 天衣 · 昨日　UE5 迁移与首次联调

[舒然先看这里](SHURAN.md) · [24 件规格](assets.csv) · [现场图和补图方法](PHOTOS.md) · [飞书原文](FEISHU.md) · [工程草稿](../../../06-game/integration/Tianyi/Tianyi.uproject)

航驰确认以[雪玉 V5](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/blob/ee44e964343ed65a4e7b42c96607452c149bce08/02-docs/xueyu/tianyi-yesterday-v5.md)为准。PR #3 增补的 V6 没有改动 V5 文件，暂不采用第六稿的布局或规则。D-002 见[独立总览 PR #5](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/pull/5)。Godot 0.5.2 见[回退 PR #6](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/pull/6)。各自评审，暂不合并。

**当前是源码草稿，尚无可玩的 UE 地图。** 已接手现有工程描述、输入配置、第一人称角色、游戏模式与联调用状态组件。UE 编辑器仍待安装，未做 UHT、引擎编译、导入、PIE 或打包。草稿的 EngineAssociation 为 5.8，实际安装版本待核，首次打开前复制到独立目录用实际引擎构建，避免原地改版本。场景、素材与 C++ 接口均需随版本验证。

## 同一扇门，四个站位

![按厘米绘制的门槛及视线](layout.svg)

门槛顶面中心为零，+X 入殿、+Y 向右、+Z 向上。厘米制，虚构联调尺度。图示核心宽 1100、殿内深 700、门外月台深 550。以脚下坐标放置标记，角色中心另加半高 87.5 并留落地余量。眼高 160，胶囊半径 34，步速草案 270 厘米每秒。

| 位置 | 脚下 XYZ | 布置与验收 |
|---|---|---|
| A 绳位 | 60, 90, 0 | 月牙石朝 D。开场和合手后的机位共用一个锚点。右腕、手影与绳位分开驱动 |
| B 织架 | 420, −180, 0 | 左侧可接近，保留手与两行色界。卷布需另设靠门的遮幅 |
| C 木架 | 420, 260, 0 | 右侧保留抽楔行程和翻开空间，侧撑独立延至门内，别挡住走道 |
| D 回望 | −350, 0, 0 | 同高度看 A。先测静音辨手，再测末帧、遗址、垫纸始终共用构图 |

A 到 B 为 450 厘米，到 C 约 398 厘米。D 到 A 约 420 厘米。净口宽 280、高 220。视线在门槛处 Y 约 76.8，距右框约 63.2。框深 30 居中时，整段中心视线最靠右约 80.1。按 A 左右各 30 的轮廓试算最靠右约 106.8，仍须实测伸手、门挡和柱身。B、C 都在 A 后方，单靠本体不能遮挡 D 到 A。将布幅和斜撑做成可移开的独立部件，首轮、次轮和第三轮分别测局部遮挡、轮廓及全身。D 不设锁门。清晨院外折返触发区独立于殿门，交由雪玉决定触发条件。

## 哪些迁移，哪些重做

| 来源 | 处置 |
|---|---|
| [旧殿 GLB](../../../03-assets/library/hangchi/tianyi-hall-reference/v001/ASSET.md) | 15 组网格、107706 三角、11 材质、无贴图。先关参考碰撞，比对 100 cm 标尺，入口朝 −X，门槛重新对位。只取可用几何，五间轮廓需按 V5 另校 |
| [Godot 源件](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/tree/fd96b454326583ee6534eb8a709077826761073e/06-game/world) | 15 张 CC0 地面与树皮图保留来源卡，抽查颜色空间、法线绿通道、ARM 分通道。仅手工换算点位时用 UE = 100 × (−Z, X, Y)，减去对应门槛偏移。导入器已换轴时不要再换一次 |
| 地面、柱础、台阶、门洞 | 重设比例和简碰撞。固定地表常驻，整殿回升只切换上部。三针、缺角、纸笔、滑环与可倒放结构按清单独立做 |
| 玩家、天光与反馈 | 重建第一人称移动、手部同步、距离与遮挡查询、回拨材质和声音事件。Godot 第三人称骨架、GDScript、着色器和碰撞不能直接接入。只留林带与远山作构图依据，停止扩建旧谷地 |

## 安装完成后的接入顺序

1. 航驰构建 TianyiEditor，建立独立测试图，设置默认地图与 A 起点。放地板、门框、四个锚点和一米标尺。先走通 D、A、B、C，检查近裁面、墙体阻挡、松键与失焦。角色前向及鼠标沿用草稿，按真机再调。
2. 舒然在 feature/models 交首批六件源文件。航驰在 D 检查撤金影后真人轮廓、任意停顿同步和合手。接着测垫纸，笔尖始终不触石。现代角色只需手部。
3. 雪玉在 feature/gameplay 决定具体判定、提示、局部重试。OnHandChanged 只报告按下和松开。先查目标、距离、遮挡和真实物件进度，再向 UTianyiFlowComponent.Apply 交事件。Cross 由实际越门触发，Join 要验证举腕和两手重合。当前组件只作接口试验，没有自动接通物件或决定正式剧情。
4. 李敏在 feature/audio 交清哑铃、木槌和垫纸声及史料。用 OnFlowChanged 监听已收到的事件，分开金影与真人。补晨光、火场、雨后与今天四种状态。最后再查首尾机位、低动态、完整重开、帧率与打包。

各人继续用原目录交源件，航驰维护主地图、设置和装配。新增 UE 专区待团队确认目录规则后启用。未抢占其他成员路径。

## 无引擎时的检查

在仓库根目录执行。Mac 上已有草稿的独立 C++17 测试通过 18 个状态的 222 项检查。它只覆盖纯状态转换，实际手、摄像机、碰撞、动作和美术尚未在引擎运行。

```sh
cd 06-game/integration/Tianyi
out=$(mktemp -d)
c++ -std=c++17 -Wall -Wextra -Werror -ISource/Tianyi/Public Tests/flow_test.cpp -o "$out/flow_test" && "$out/flow_test"
```
