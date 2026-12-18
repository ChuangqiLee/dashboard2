# Qichuang Research Dashboard — Latest Exported Template (2026-12-18)

本目录完整导出了当前最新线上运行版本（`spark:/home/qcera/ISCB_dashboards/template/dashboard/`，`17303–17306` 四个科研大屏所使用模板），包含前端、后端、静态依赖、测试套件以及配套的数据同步与故事线/深度精讲生成脚本。

## 目录结构

- `dashboard/` —— **可直接用于任意新项目的核心大屏模板**（FastAPI + 零外部 CDN 静态资源）：
  - `server.py`：只读 FastAPI 后端（含总览、故事线 `storyline.json`、深度精讲 `guide.json`、工作流、训练曲线、结果展示、实时排行榜 `Leaderboard`、智能体/会话、文献、论文 PDF 预览、系统监控、事件流，以及 `POST /api/manual-refresh` 手动同步与跨端口缓存清理接口）。
  - `static/`：`index.html`、`app.js`、`i18n.js`、`style.css`、`logo.svg`，以及自包含离线前端库 `vendor/`（`echarts-5.5.0.min.js`、`marked-12.0.2.min.js`、`purify-3.1.6.min.js`）。
  - `tests/`：后端与 i18n/Freshness/Session/Leaderboard 单元测试套件。
  - `README.md`：完整数据契约与 `state/*.json` 格式说明（含 `storyline.json`、`guide.json`、`experiments.json` 等）。
- `requirements.txt`：Python >= 3.11 运行依赖清单。
- `scripts/` —— **集群数据同步与内容生成示例脚本**（按当前 UZH + Tailscale 方案抽取，供迁移或二次改造参考）：
  - `sync_uzh_all.py`：从远端 Slurm（仅使用合规的 `squeue -a -u ...`，不调用 `sacct`/`sinfo`/`scontrol`）与实验产物目录同步生成各项目 `state/*.json`。
  - `build_storylines.py`：生成大屏「故事线（Storyline）」栏目数据 `state/storyline.json`。
  - `build_guides.py`：生成大屏「深度精讲（Deep Guide）」栏目数据 `state/guide.json`。
  - `start_all.example.sh`：多项目多端口后台启动示例脚本（已设为仅手动刷新模式，无后台轮询守护进程）。

## 快速启动（新项目单独接入 `dashboard/`）

1. 安装依赖：
   ```bash
   python3 -m venv .venv
   .venv/bin/pip install -r requirements.txt
   ```
2. 准备新项目目录（例如 `/path/to/your_project`，内含 `state/`、`results/`、`paper/` 等；具体字段格式见 `dashboard/README.md`）：
   ```bash
   AN_ROOT=/path/to/your_project \
   AN_DASH_HOST=0.0.0.0 \
   AN_DASH_PORT=17310 \
   AN_DASH_ALLOWED_HOSTS="your-host.ts.net,127.0.0.1" \
   .venv/bin/python -I dashboard/server.py
   ```
3. 可选环境变量：
   - `AN_TRANSCRIPTS`：会话/子智能体 `jsonl` 日志目录（未设置则仅不显示会话列表，不影响其余页面）。
   - `ISCB_SYNC_SCRIPT` / `ISCB_SYNC_PYTHON`：若希望页面右上角「立即更新 / Refresh」触发自定义外部同步脚本，可配置这两个变量；未配置时仅清理内存缓存并重读本地磁盘状态文件。
