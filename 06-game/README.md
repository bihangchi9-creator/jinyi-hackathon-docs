---
event_date: "2026-12-18"
recorded_at: "2026-12-18 21:48:18"
domain: "work"
type: "component"
client: "codex"
author: "agent"
agent_role: "world"
status: "active"
superseded_by: null
---

# 松风入阙

**Godot 4.7.2 回退版本 · 0.5.2**　航驰已确认新作《天衣·昨日》采用 UE5 和 V5 第一人称大纲。[UE5 交接分支](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/tree/task/hangchi/tianyi-ue) 单独评审。以下独立工程保留可行走世界、三套天光、人物与临时交互，不再扩充旧版。建筑组合为创作试验。

### 需要回看旧版时

在仓库根目录使用下列命令创建独立检出，保留当前工作区、暂存区及新作工程。选择尚不存在的目录。固定的 [PR #4 快照](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/pull/4) 与本次归档使用同一套运行文件。后续提交仅补齐验证与交接记录。

```sh
git worktree add --detach ../jinyi-godot-052 fd96b454326583ee6534eb8a709077826761073e
godot --headless --path ../jinyi-godot-052/06-game --import
godot --path ../jinyi-godot-052/06-game
```

复现两档游戏、自检和碰撞检查见[验证记录](../02-docs/hangchi/Validation.md)。不依赖 UE5、编辑器缓存或本地录屏。

## 进入山谷

使用 Godot 4.7.2 Standard。在 Mac 双击同目录的 **开始探索.command**，需要较低负载时选 **轻量探索.command**。首次运行需要等待纹理导入。也可用编辑器导入本目录的 project.godot 后按 F5。

从仓库根目录运行以下命令也能进入游戏。

```sh
godot --headless --path 06-game --import
godot --path 06-game
```

以轻量画质启动可用 `godot --path 06-game -- --lite`。完整画质使用 Forward+ 和实时阴影，Mac 指定 Metal。默认请求 1920 × 1080 窗口，屏幕可用范围较小时可缩放窗口。

| 操作 | 按键 |
|---|---|
| 行走、奔跑、起跳 | WASD、按住 Shift、空格 |
| 环视、调距 | 鼠标或方向键、滚轮 |
| 切换第三人称和第一人称 | V |
| 操作样件 | 走近并面向铜环，按住 E 转动，松手停留，转到尽头后再按可反转 |
| 释放鼠标、暂停或继续 | Esc。切到其他应用也会暂停 |
| 卡住后回到起点 | R。保留场内物件状态 |
| 清晨、午后、黄昏 | 1、2、3 或 F1、F2、F3 |
| 完整与轻量画质切换 | 4 或 F4 |
| 显示或隐藏操作提示 | 5 或 F5 |

先看树影尽头的金顶。沿石道进正门，右侧铜环可以试手。也可以在第一处岔口走左侧土路，从西门进院，沿墙向北找侧阶。右侧木桥通向望亭。出亭沿四十级旧石阶下北坡，可从月门穿入后廊。反过来也能从月门上山，到亭外木台回望。背向金顶穿石坊可到叠泉。

第三人称在下坡时轻微抬高相机，帮助观察前方踏面。切到第一人称后，视角俯仰完全跟随输入。

[开放世界大纲](../02-docs/hangchi/WorldOutline.md) · [地图与世界接口](../02-docs/hangchi/Valley.md) · [实测与检查脚本](../02-docs/hangchi/Validation.md) · [制作和替换清单](../02-docs/hangchi/Production.md) · [工程约定](../02-docs/CONTRACT.md) · [航驰进度](../team/hangchi/PROGRESS.md) · [资产卡](../03-assets/library/hangchi/)

## 布置参考

双击 [生成空间底图.command](integration/layout/生成空间底图.command)，在 Godot 编辑器打开 `res://integration/layout/private/ValleyPlan.scn`。这是可隐藏各层的等比例布置参照，另可导出 GLB。具体用法见[开放世界大纲](../02-docs/hangchi/WorldOutline.md)。

## 旧版分工与接口

航驰维护 world、player、integration、根入口与配置。雪玉维护 gameplay 与 ui，舒然维护 models 与 props，李敏维护 audio 与 details。主场景上将各自的独立 PackedScene 赋给对应导出项即可测试。依赖为空时可独立运行。已有的独立试验仍在 [05-demo](../05-demo/tonggong/README.md)。
