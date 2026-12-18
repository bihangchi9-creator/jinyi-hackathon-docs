---
event_date: "2026-12-18"
recorded_at: "2026-12-18 18:52:13"
domain: "work"
type: "component"
client: "codex"
author: "agent"
agent_role: "asset_record"
status: "active"
superseded_by: null
asset_id: "flora-birds"
owner: "hangchi"
version: "v001"
usage: "project"
source: "航驰世界模块现场制作，Codex 编写鸟体网格、飞行曲线与姿态着色器"
license: "本项目原创，随本项目工程使用，无外部素材或额外署名要求"
file: "06-game/world/flora/Flock.tscn"
---

# 石道惊鹊与谷中飞燕

神道上四只、东岸与西林各三只鸟低头觅食，两只燕子掠过山谷。造型与活动范围用于环境叙事，具体鸟种、数量及栖位均为艺术设定。

- 创作提示为“靠岸草地的野鸟觅食，玩家靠近受惊抖翅，低空上升，掠过树冠盘旋，玩家走远后落回原处”。Codex 用 GDScript 原创建模并编写着色器。逐帧查看收翅后的羽片叠压、觅食角度和翼尖延迟，再按实测间距调整每只的航向、惊飞先后、迎面抬升和返航避让。
- 采用米制，Y 向上，鸟体朝 -Z，原点在躯干中心，地面鸟站姿离脚底约 0.126 米。翼根、肘、腕、初级飞羽与覆羽在 GPU 变形。每只 2546 个三角形，复用两份网格与同一着色器。
- 航驰在世界原点加入 `Flock.tscn`，每个物理帧调用 `track(player.global_position)`，传角色脚底的全局坐标。靠近至 4.65 米内且第 1 物理层无遮挡时，`startled(at: Vector3, count: int)` 发出群中心的世界坐标与本次惊飞的只数。预留声音接口，未带音频。
- 独立工程用 Godot 4.7.2 Metal Forward+ 观察地面、起飞与展翅，另用脚本输入地面坐标做 Jolt 复测。沿神道从南向北在 z 约 47.7 米触发。十个栖点各测 24 个接近方向，另做三处共 12 次返航途中折返，鸟群均能再次飞起并落回。未替代主工程的真人键鼠联调。
- 地面高度与来回路线依赖当前地形、桥和林木布局。飞行不做逐帧动态障碍寻路。移动建筑、地形或大树后，需复核 `flock.gd` 的栖点及 `flyway.gd` 的引导点。由航驰主工程汇总提交。
