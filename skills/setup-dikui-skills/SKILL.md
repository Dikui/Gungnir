---
name: setup-dikui-skills
description: "初始化仓库：配置规则文件、issue tracker、分流标签、领域文档、文档布局、测试命令和 pre-push 钩子。"
---

# 配置工程技能

初始化当前仓库，让代理可以接手开发：确定规则文件（`AGENTS.md` 写主体，`CLAUDE.md` 只引用它）、任务存放位置、五种分流状态的标签、`GLOSSARY.md`、ADR 和已有产品框架图的读取规则，以及文档布局与 `.gitignore`。

根据项目现状准备最小配置。用户只要求建议时交付草稿，明确授权写入时完成可验证的配置。远程标签变更、覆盖已有钩子及停止跟踪文件需明确授权。

## 1. 了解现有项目

读取已有内容，不凭空假设：

- `git remote -v` 和 `.git/config`：判断托管平台和仓库。
- 根目录 `AGENTS.md`、`CLAUDE.md`：查看是否已有 `## Agent skills`。
- 根目录 `GLOSSARY.md`、`GLOSSARY-MAP.md`，以及 `docs/adr/`、`src/*/docs/adr/`。
- `docs/agents/`：查看此前是否已配置。
- 已登记的框架图路径，以及默认的 `docs/architecture.md`（若存在）。
- `.scratch/`：查看是否已使用本地 Markdown 任务约定。
- `.gitignore`：查看已忽略的路径。
- 已有文档目录及其名称，对照 [layout.md](./layout.md) 的表（如已有 `docs/decisions/` 代替 `docs/adr/`）。
- 相邻目录或可用技能中是否存在 `triage`：决定是否配置分流标签。
- 测试入口和版本号：项目脚本、`Makefile` 或测试框架中运行全量测试和运行指定测试的命令；版本号所在文件（`package.json`、`VERSION`、`pyproject.toml`、插件清单等）；`git config core.hooksPath` 和已有的 git 钩子。
- `pnpm-workspace.yaml`、`package.json` 的 `workspaces`，或已有内容且各自包含 `src/` 的 `packages/*`：判断是否为大型多包仓库。无这些信号时，按单上下文处理。

## 2. 展示发现并确认选项

总结已有和缺失的配置。复用已确认的约定，合并询问会改变目标或权限的未决选项。

### A. Issue tracker

Tracker 是项目存放任务的地方。`to-tickets`、`triage`、`to-spec` 等技能根据配置选择 CLI、本地文件或其他工作流。

通常默认 GitHub；远程地址指向 GitHub 时推荐 GitHub，指向 GitLab（包括自托管）时推荐 GitLab。否则，或用户有其他偏好时，提供以下选择：

- **GitHub**：使用 `gh` CLI 管理 GitHub Issues，如 `gh issue create`。
- **GitLab**：使用 [glab](https://gitlab.com/gitlab-org/cli) 管理 GitLab Issues。
- **本地 Markdown**：任务文件保存在 `.scratch/<feature>/`，适合个人项目或无远程仓库的项目。
- **其他平台**：如 Jira、Linear，请用户用一段话说明工作流，并原样记录为自然语言配置。

将选择写入 `docs/agents/issue-tracker.md`。GitHub、GitLab 模板中的 “PRs as a request surface” 默认关闭，不为此提问；用户之后可以自行打开外部 PR 分流。

### B. 分流标签

未安装 `triage` 时跳过整个选项。已安装时，只问是否保留默认标签，推荐保留：

`needs-triage`、`needs-info`、`ready-for-agent`、`ready-for-human`、`wontfix`。

用户同意时按标准名称写入。只有用户不同意时才收集名称映射，避免创建重复标签。

### C. 领域文档

默认使用单上下文：根目录 `GLOSSARY.md` 加 `docs/adr/`，无需提问。仅在发现大型多包仓库信号时，才提供多上下文选项：根目录 `GLOSSARY-MAP.md` 链接各上下文的 `GLOSSARY.md`，由用户确认布局。

已有框架图时，在 `docs/agents/domain.md` 保留或登记实际路径和适用场景。沿用自定义路径，不另建副本；已有规则文件中的图入口也保留。没有图时，不创建占位。

### D. 文档布局与 `.gitignore`

按 [layout.md](./layout.md) 生成 `docs/agents/layout.md`。项目已有不同的目录名时，把表中路径替换为实际路径。向 `.gitignore` 只追加表中缺失的不提交路径（`design/`、`docs/research/`、`docs/experiments/`、`.out-of-scope/`、`.scratch/`，按实际路径替换），不改动已有行。

用 `git ls-files` 检查这些路径下已跟踪的文件。有则列出，说明 `.gitignore` 不会停止跟踪，询问是否执行 `git rm --cached -- <路径>`；本地文件保留，远端历史中仍有原内容。用户同意后才执行。

### E. 测试与 pre-push

确定三项：运行受影响测试的命令（按文件、包或测试名过滤）、全量测试命令、版本号文件。项目没有过滤方式时，说明缺口，建议补一个能接收测试文件或包的入口，不用全量命令代替。没有版本号时，建议在根目录新增 `VERSION`（内容如 `0.1.0`）。

按 [pre-push.sh](./pre-push.sh) 保留两项独立检查。

- 每次推送先检查未推送内容。`SAFE_PUSH_SCAN` 可指定受信任的扫描脚本，留空时查找本机技能或插件。找不到脚本、扫描异常或发现阻断项时拒绝推送并说明修复方法。
- 推送到默认分支时，主、次版本变化才运行全量测试。首次推送或无法识别版本时也运行，不能确认远端基线时先核对。

先用 `git rev-parse --git-path hooks/pre-push` 定位实际钩子。保留已有钩子及其执行顺序。已有共享目录或管理器时，按项目方式接入，避免改写其他仓库共用的脚本。未配置路径且默认目录没有自定义钩子时，使用 `.githooks/pre-push` 和 `git config --local core.hooksPath .githooks`。已有钩子需迁移时先说明影响并确认。

## 3. 展示草稿

在用户要求先审阅或出现待确认的变更时，展示相关差异：

- 规则文件改动：`AGENTS.md` 的创建或更新、`CLAUDE.md` 的创建或开头加 `@AGENTS.md`，以及将加入 `AGENTS.md` 的 `## Agent skills`。
- `docs/agents/issue-tracker.md`、`docs/agents/domain.md` 和 `docs/agents/layout.md`。
- 将追加到 `.gitignore` 的行，以及需要停止跟踪的已跟踪文件。
- pre-push 钩子的版本号文件、全量命令和写入位置。
- 仅在安装了 `triage` 时，展示 `docs/agents/triage-labels.md`。

## 4. 写入配置

规则文件固定为：`AGENTS.md` 写主体，`CLAUDE.md` 只写 `@AGENTS.md`。

- 确保存在 `AGENTS.md`，不存在则创建。
- `CLAUDE.md` 不存在则创建为只含 `@AGENTS.md`；已存在且不含 `@AGENTS.md` 时，在开头加一行，不迁移原有内容。
- `## Agent skills` 写在 `AGENTS.md`。若原来写在 `CLAUDE.md`，原位保留并提示用户，不擅自搬动。

已有 `## Agent skills` 时原位更新，不重复追加，也不覆盖周围的用户内容。使用以下结构：

```markdown
## Agent skills

### Issue tracker

[one-line summary of where issues are tracked]. See `docs/agents/issue-tracker.md`.

### Triage labels

[one-line summary of the label vocabulary]. See `docs/agents/triage-labels.md`.

### Domain docs

[one-line summary of layout - "single-context" or "multi-context"]. 涉及业务或架构设计时，参阅 `docs/agents/domain.md` 中的资料入口与按需读取规则。

### Document layout

文档放置约定见 `docs/agents/layout.md`。

### Testing

开发时按影响范围运行 [按文件、包或测试名过滤的命令]。复杂验证参考 `/local-test`。项目必检照常完成。推送前扫描敏感内容，向默认分支推送且 `[版本号文件]` 的主、次版本变化或版本未知时，运行 `[全量测试命令]`。

### Commit rules

禁止 `--no-verify`、`git add -A` / `git add .` 和强推。
```

仅在安装了 `triage` 且实际完成选项 B 时，保留 `### Triage labels` 并写入 `docs/agents/triage-labels.md`；否则两者都省略。`### Testing` 和 `### Commit rules` 始终写入。

以下模板作为起点：

- [issue-tracker-github.md](./issue-tracker-github.md)：GitHub。
- [issue-tracker-gitlab.md](./issue-tracker-gitlab.md)：GitLab。
- [issue-tracker-local.md](./issue-tracker-local.md)：本地 Markdown。
- [triage-labels.md](./triage-labels.md)：标签映射，仅在安装 `triage` 时使用。
- [domain.md](./domain.md)：领域文档布局和读取规则。
- [layout.md](./layout.md)：文档布局约定，写入 `docs/agents/layout.md`。
- [pre-push.sh](./pre-push.sh)：先做 safe-push 扫描、再按版本号决定是否运行全量测试的 pre-push 钩子。

其他 tracker 按用户描述编写 `docs/agents/issue-tracker.md`。

## 5. 完成

核对 `git rev-parse --git-path hooks/pre-push` 返回的实际路径及其可执行权限，确认本机能定位扫描器。报告启用状态、未验证项和保留的既有钩子。不要以一次真实推送代替测试。

用户可随时直接修改 `docs/agents/*.md`；只有切换 tracker 或重新配置时，才需再次运行本技能。
