---
event_date: "2026-12-18"
recorded_at: "2026-12-18 16:56:23"
domain: "work"
type: "component"
client: "codex"
author: "agent"
agent_role: "game_engineer"
status: "active"
superseded_by: null
---

# 归安 · 隔世同工

北京昌平，明十三陵景陵祾恩殿。玩家在同一座数字沙盘上做一次修缮判断。上手时只需轻点木垫三次，记住自己的停顿。

## 现场试玩

打开独立应用，建议接立体声或戴耳机。拖动物件，也可先点取再点落点。空处拖动可小幅环看，滚轮或双指缩放。对准铜灯、托尺或拉杆，按住沿箭头拖，可以在途中松手。单击也能完成整段动作。

| 键 | 作用 |
|---|---|
| 空格或右键 | 翻转旧石、看新石侧款 |
| Esc | 放下、收起手记、回正视角 |
| H 或 Tab | 查看当下的勘察手记。结尾可看来源 |
| F / M / V | 全屏、静音、隐藏界面 |
| R | 回到开场 |
| C | 有进度时在第一次敲击前接续上一个检查点 |

本局只保留三个敲击时刻的相对差值和关卡进度，不录音。每次进入勘察环节时自动存档，通关清除。再开一局会在到达首个检查点后更新进度。

<details>
<summary>路演参考，含谜底</summary>

1. 让现场观众自己敲三下。拉低铜灯，在殿影退去时停一下。用软刷清理旧石，看存照。
2. 旧石可先试左槽，底部透光。拿起转半圈，放到阶右。两手相遇后可以轻拖石块；向下抽出托尺完成归安。
3. 将勘察透片依次放上甲瓦和乙瓦，比对预设记录。甲留用，乙复核，丙移到右侧的收样盘。
4. 点看左边两张宣宗小像，再点中央衮服。移过丝线，向右拖动绢屏，点击仍在阶前的万历剪影。
5. 新样可以试装，也可直接验看。移开拉杆，空格查侧款，若已装入则退回木盘。按封存签，取玉印放到册上。
6. 将铜灯下移至水面，轻触水波。等他把第一幕的节奏敲回来。V 可隐藏字，保留水面和遗址供拍摄。

</details>

## 场景与取材说明

- 这是可独立通关的本地演示版。建筑、衣料、人物和场地均为艺术演绎。没有把尚未收到的采风照片当成建模依据。开幕式照片只用于辨识与创意参考。没有打包观众照片。
- 景陵的主人是明宣宗。明神宗到访景陵与定陵出土衮服分别有据，当日穿着仍未确定。影像仅用于辨析史料。工匠、存照、裂纹与两块边石均属虚构。透片呈现预设勘察资料，不能据此判定真实构件安全性。
- 殿体为数字沙盘，水中用独立视口渲染完整殿影和工匠，再作投影校准和涟漪。手为固定手势网格，跟随石件，无全身骨骼。尚无真人盲测时长、异机投影与现场扬声器验收。
- 现场采风回来，先核对台阶、栏杆、柱础的相对比例，石色和缺角取材登记地点与摄影者。其他陵的照片只作材质参考。

## 工程与验证

工程根包含 project.godot。使用 Godot 4.7.2 Standard，Forward+。首次使用先运行 `godot --headless --import`，再运行 `godot --path .`。Mac 导出需要对应版本的 macOS 模板。上层早期试作与其他游戏目录均不参与运行。

- Main.tscn、code 与 shaders 负责灯光、天气、摄像机、交互、节奏、保存和手记。
- museum 负责遗址与推想殿宇，atelier 与 instruments 负责器物、袖手和可替换造型。textile 负责展屏，mirror 负责水面。audio 包含离线合成的音轨、事件声和生成脚本。
- tests/journey.gd 验证含试错的主线，tests/choices.gd 验证点选、误判、复看、续玩与免试装。两者从视口投递键鼠事件，45 秒看门狗。请使用隔离存档，避免改变试玩者的进度。tests/film.gd 是连续演示的输入脚本，使用 Godot 的 30 fps Movie Maker。
- Mac 复测命令如下。第一轮和第二轮都使用全新目录，且不依赖外网。

```bash
mkdir -p dev
touch dev/.gdignore
for test in journey choices; do
    d=$(mktemp -d "$PWD/dev/choice-check.XXXXXX")
    HOME="$d" CFFIXED_USER_HOME="$d" godot --path . --windowed --resolution 1280x720 --script "res://tests/$test.gd"
done
```

## 取材与制作记录

- [北京市文物局景陵修缮项目复函](https://wwj.beijing.gov.cn/bjww/362679/362680/482911/436259193/index.html) 提供本关石件归安、保留残状及琉璃续用依据。[故宫博物院景陵资料](https://www.dpm.org.cn/court/system/236417.html) 用于理解遗址沿革。
- [明宣宗坐像](https://digitalarchive.npm.gov.tw/Collection/Detail/1875?dep=P)与[明宣宗行乐图轴](https://www.dpm.org.cn/collection/paint/231049.html)用于装束对照。另据[明神宗坐像](https://digitalarchive.npm.gov.tw/Collection/Detail/1859?dep=P)、[明十三陵衮服资料](https://www.mingshisanling.com/relic/35.html?type=4)和[《万历起居注》万历十一年闰二月十四日条](https://www.shidianguji.com/zh/book/7473846407279935523/chapter/1kw10rxej0dmy)设计两层展示。
- 团队确定修缮主线、衣冠辨析和灯光重点。Orca 调度四个 Codex 工作会话，初始分派参数 gpt-6.3-astra / ultra。建筑与水面、器物与袖手、展屏与铜灯、音频与回归各自交付。主控整合关卡、摄影、光影、交互、验收、打包和录制。
- 图片为生成式拟绘。两套字体的 OFL 文件位于 art 目录。
