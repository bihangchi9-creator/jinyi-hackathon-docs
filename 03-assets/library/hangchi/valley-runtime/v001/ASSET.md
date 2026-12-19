---
event_date: "2026-12-18"
recorded_at: "2026-12-18 20:06:00"
domain: "work"
type: "component"
client: "codex"
author: "agent"
agent_role: "asset_record"
status: "active"
superseded_by: null
asset_id: "valley-runtime"
owner: "hangchi"
version: "v001"
usage: "private"
source: "https://github.com/godotengine/godot-builds/releases/tag/4.7.2-stable"
license: "Godot Engine MIT，随附运行库的第三方许可分别列于 COPYRIGHT.txt。可执行包仅作本地验证。"
file: null
---

# Godot 4.7.2 Standard · 本地 macOS 运行库

- 2026-12-18 由航驰接入。[官方下载页](https://godotengine.org/download/archive/4.7.2-stable/)与[官方发布](https://github.com/godotengine/godot-builds/releases/tag/4.7.2-stable)。作者为 Godot Engine contributors、Juan Linietsky、Ariel Manzur。[引擎许可](https://godotengine.org/license/)和[随附库清单](https://github.com/godotengine/godot/blob/4.7.2-stable/COPYRIGHT.txt)。
- 取标准模板归档中的 templates/macos.zip 与 version.txt，采用官方二进制，不改引擎实现。核对版本 4.7.2.stable、归档条目 CRC32 2986734b、内层 ZIP 全部条目。解出 macos.zip 的本地 SHA-256 为 `88df5e2e6fee99088699be66e6d42e4da4fb0c5619d054297d755a49558a4792`。按需取用条目，未核对整份跨平台归档的散列。
- 编译为 Universal 2 应用，仅纳入主场景所需的工程资源和运行库。资源目录中附原版 LICENSE.txt 和 COPYRIGHT.txt，文件名加 Godot 前缀，另使用[原创图标](../../valley-icon/v001/ASSET.md)。临时签名、本机检查，无外发和公证。编译器、模板、程序及私有录屏均不放进公开源文件。
- 完成应用结构、签名、独立载入和退出检查。只在 Apple Silicon 机器实际运行。验证细节见[本机记录](../../../../../02-docs/hangchi/Validation.md)。
