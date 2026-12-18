# jinyi-hackathon-docs

黑客松团队文件与协作文档管理仓库。

## 归安 · 隔世同工

在明十三陵景陵的数字沙盘上，和六百年前的石匠一起归安旧石。请先敲三下木垫，记住自己的节奏。

[下载 macOS 试玩版](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/releases/download/guian-demo-v1/Guian-macOS.zip) · [实机演示](https://github.com/bihangchi9-creator/jinyi-hackathon-docs/releases/download/guian-demo-v1/Guian-gameplay.mp4) · [Godot 工程与操作指南](05-demo/tonggong/) · [实机截图](03-assets/guian-gameplay.jpg)

## 目录结构

```text
jinyi-hackathon-docs/
├── 00-inbox/    # 临时投放区（未分类素材、随手记录、会议草稿）
├── 01-admin/    # 赛务通知、团队分工、时间节点、提交清单
├── 02-docs/     # 选题策划、产品/技术方案、会议纪要、决策记录
├── 03-assets/   # 图片、音视频、设计稿、参考素材（注意单文件体积）
├── 04-pitch/    # 路演 PPT、Demo 演示脚本、评委问答与终版提交物
```

## 团队协作约定

1. **命名规范**：尽量使用 `YYYY-MM-DD-简短主题-版本`（例如 `2026-12-18-选题对齐-v1.md`），避免空格与“最终版终极版”。
2. **先拉后推**：每次新增或修改文件前先同步远端，减少冲突：
   ```bash
   git pull --rebase
   git add .
   git commit -m "docs: 补充说明"
   git push
   ```
3. **大文件提示**：GitHub 单文件上限为 100 MB（建议单文件控制在 20 MB 以内）；超大型录屏、原始工程包或未压缩媒体建议放云盘并在对应目录放一份链接说明。
4. **保密边界**：不要把 API Key、Token、账号密码或个人敏感信息提交进仓库。
