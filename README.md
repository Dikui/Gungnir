# Gungnir

简体中文的工程技能集，覆盖项目开发的完整链路：访谈打磨想法、整理需求与任务、TDD 实现、代码审查、领域建模、缺陷诊断和方法复查。支持 Claude Code、Codex、Grok 和 DeepSeek Harness。

基于 [mattpocock/skills](https://github.com/mattpocock/skills)，MIT 许可，见 [LICENSE](./LICENSE)。

<p align="center">
  <img src="./assets/support_img.png" alt="支持的 AI 工具" width="300">
</p>

## 快速开始

```bash
claude plugin marketplace add Dikui/Gungnir
claude plugin install gungnir@gungnir
```

然后在项目中：

1. 运行 `/gungnir:setup-dikui-skills`，为仓库配置规则文件、issue tracker、分流标签、领域文档和文档布局。每个仓库运行一次。
2. 不确定该用哪个技能时，运行 `/gungnir:ask-dikui`，它会根据当前任务推荐技能和使用顺序。

## 安装

| 平台 | 安装方式 | 调用示例 |
| --- | --- | --- |
| Claude Code（推荐） | 插件市场，见上方快速开始 | `/gungnir:ask-dikui` |
| Codex | `codex plugin marketplace add Dikui/Gungnir`<br>`codex plugin add gungnir@gungnir` | `$ask-dikui` |
| Grok | `grok plugin install Dikui/Gungnir#skills --trust` | — |
| DeepSeek Harness | [安装到 DSH skills](#安装到-dsh-skills) | `/ask-dikui` |
| 其他代理（平铺安装） | `npx skills@latest add Dikui/Gungnir` | 技能原名 |

- 插件安装只复制 `skills/` 目录。Claude Code 插件技能带 `gungnir:` 前缀，不会与其他来源的技能重名；平铺安装使用技能原名，可能重名。
- Grok 必须用 `#skills` 指定插件目录。

### 安装到 DSH skills

在本仓库根目录运行以下命令，将各个技能链接到 `${DSH_HOME:-$HOME/.dsh}/skills/`。技能名称和内部引用保持原名，可用 `/ask-dikui` 调用。

```sh
dsh_skills="${DSH_HOME:-$HOME/.dsh}/skills"
mkdir -p "$dsh_skills"
for skill in "$PWD"/skills/*; do
  [ -f "$skill/SKILL.md" ] || continue
  target="$dsh_skills/$(basename "$skill")"
  if [ -e "$target" ] || [ -L "$target" ]; then
    printf '已存在，跳过 %s\n' "$target"
    continue
  fi
  ln -s "$skill" "$target"
done
```

逐个链接 `skills/` 下的技能，已有同名条目会跳过。

链接依赖当前仓库路径，更新仓库后 DSH 即可读取新内容。安装后在 DSH 中用 `/ask-dikui` 验证加载。

### 本地打包

在仓库根目录打包并安装本地 Claude Code 插件：

```bash
node scripts/package-plugin.mjs
claude plugin marketplace add ./dist
claude plugin install gungnir@gungnir
```

产物位于 `dist/plugins/gungnir/`，同时包含 Claude Code 和 Codex 插件清单，`dist` 中另有对应的本地 marketplace 清单。重复打包时可向脚本传入新的输出目录。

线上和本地 marketplace 都叫 `gungnir`，二者只能选一种，不要同时添加。

## 同步本机安装

`sh scripts/sync-local-installs.sh` 只预览本机已有的同名技能，列出新增和更新路径、源版本及每个客户端的差异摘要。Codex 使用 `${CODEX_HOME:-$HOME/.codex}/skills`。DSH 优先检查 `${DSH_HOME:-$HOME/.dsh}/skills/gungnir`，没有该目录时检查其上级 `skills`。直接指向本仓库的技能链接随源码更新。

核对差异后，按授权选择目标。以下命令中的摘要来自本次预览。

```sh
sh scripts/sync-local-installs.sh --apply codex "替换为 Codex 预览摘要"
sh scripts/sync-local-installs.sh --apply dsh "替换为 DSH 预览摘要"
```

同步使用干净的已提交技能目录。替换前，原文件和包含校验值的 `manifest.json` 保存在 `~/.gungnir/backups/` 的独立子目录。摘要变化时重新预览。同步只更新目标中已安装的同名技能，保留本地独有文件。完成后逐文件核验内容和权限。出现中断时按清单核对已写入的路径，恢复前保留后续编辑。

Claude、Codex、Grok 的插件市场安装另用 `sh scripts/sync-local-installs.sh --plugins`。此命令委托各自的 CLI 更新已安装插件并报告版本，不使用上述平铺副本的备份流程。

## 常用流程

完整的选择指南在 [ask-dikui](./skills/ask-dikui/SKILL.md) 中，这里只列主干。

用户当前的明确指令优先于技能默认流程。先确定要交付什么，只使用与目标相关的技能。

- 讨论设计用 `/grill-me`。需要记录术语或架构决策时，按授权写入项目词汇表或 ADR。
- 整理需求用 `/to-spec`，拆分可独立验收的任务用 `/to-tickets`。仅需要草稿时在对话中交付。
- 按任务单实施用 `/implement`。检查实际差异和受影响的行为，项目要求的检查照常完成。按需选用 `/tdd`、`/local-test` 和 `/diff-review`。
- 提交或推送前用 `/safe-push` 核对变更和目标。仅授权提交时不推送。合并、部署、发布和清理分别依据本次授权执行。

其他起点（缺陷积压、棘手缺陷、大任务规划、方案复查、实现比较、架构诊断）见 [ask-dikui](./skills/ask-dikui/SKILL.md)。

## 技能索引

技能分两层：**User-invoked** 入口技能通常由用户调用，**Skill-invoked** 基础技能通常由入口技能在执行中加载。分组只说明谁通常调用谁，不限制调用：所有技能都允许模型隐式调用，除 `grilling` 外用户也都能直接调用。详见[调用规则](./docs/invocation.md)。

### User-invoked

- **[ablation](./skills/ablation/SKILL.md)**
  逐个去掉机制并测量，确定收益来自哪个机制。
- **[adversarial-review](./skills/adversarial-review/SKILL.md)**
  让独立攻击方寻找计划、需求或代码的反例，核实后报告成立的反例。
- **[ask-dikui](./skills/ask-dikui/SKILL.md)**
  按当前目标推荐适用技能，说明何时使用和何时结束。
- **[cohesion-coupling](./skills/cohesion-coupling/SKILL.md)**
  用职责表、依赖图和共同修改记录，诊断模块的内聚与耦合问题。
- **[diagnosing-bugs](./skills/diagnosing-bugs/SKILL.md)**
  根据真实症状和证据定位故障，区分已验证的原因和待验证假设。
- **[first-principles](./skills/first-principles/SKILL.md)**
  从目标和已验证事实重新推导方案，判断当前方向是否成立。
- **[grill-me](./skills/grill-me/SKILL.md)**
  通过访谈澄清设计取舍，按授权记录术语和架构决策。
- **[handoff](./skills/handoff/SKILL.md)**
  将当前对话整理成交接文档，供其他代理继续工作。
- **[implement](./skills/implement/SKILL.md)**
  按任务依赖实施、验证并交付验收证据。验收通过不自动触发合并、推送或部署。
- **[improve-codebase-architecture](./skills/improve-codebase-architecture/SKILL.md)**
  查找可用小接口封装复杂行为的模块，生成可视化架构报告，再与用户讨论选中的方案。
- **[mockup](./skills/mockup/SKILL.md)**
  生成并维护长期保留的 HTML 界面设计稿，作为前端开发的参照。
- **[occams-razor](./skills/occams-razor/SKILL.md)**
  把方案的每个组成追溯到需求或证据，找出可以删除的部分。
- **[pr-body](./skills/pr-body/SKILL.md)**
  编写 PR 正文时使用。
- **[pursue](./skills/pursue/SKILL.md)**
  围绕一个可测量的目标自主迭代：约定评测命令和达标线后，按评测结果在分析、调研、实现和补评测之间切换，达标或预算用完后请用户验收。
- **[retro](./skills/retro/SKILL.md)**
  复盘一次编码会话。
- **[safe-push](./skills/safe-push/SKILL.md)**
  核对提交范围与推送目标，扫描敏感内容，按授权提交或推送。发布需要单独授权。
- **[setup-dikui-skills](./skills/setup-dikui-skills/SKILL.md)**
  初始化仓库：配置规则文件、issue tracker、分流标签、领域文档、文档布局、测试命令和 pre-push 钩子。
- **[to-spec](./skills/to-spec/SKILL.md)**
  将讨论整理成需求草稿，按授权写入本地文件或发布到项目 tracker。
- **[to-tickets](./skills/to-tickets/SKILL.md)**
  拆分可独立验收的任务，注明依赖，按授权写入 tracker。
- **[triage](./skills/triage/SKILL.md)**
  核验 issue 或外部 PR，给出分类和处理建议，按授权评论或更新状态。
- **[trial](./skills/trial/SKILL.md)**
  在真实后端代码中用同一基准比较方案，保留选择依据，清理前确认范围。
- **[wait-what](./skills/wait-what/SKILL.md)**
  针对理解缺口补充背景，按需用同一案例对比结构、过程或状态变化。
- **[wayfinder](./skills/wayfinder/SKILL.md)**
  为一次会话无法规划清楚的大任务建立决策地图，逐项解决问题，直到实施路径明确。

### Skill-invoked

- **[codebase-design](./skills/codebase-design/SKILL.md)**
  用深模块原则设计接口、选择可替换位置，并提高代码的可测试性和可维护性。
- **[diff-review](./skills/diff-review/SKILL.md)**
  审查指定基准之后的代码变更，分别报告编码规范问题和需求实现问题。
- **[domain-modeling](./skills/domain-modeling/SKILL.md)**
  维护项目的领域术语和模型，并记录重要架构决策。
- **[grilling](./skills/grilling/SKILL.md)**
  围绕计划、决策或想法持续访谈的方法。
- **[local-test](./skills/local-test/SKILL.md)**
  执行与改动直接相关的检查，按需补充测试，保留失败证据并说明未覆盖项。
- **[prototype](./skills/prototype/SKILL.md)**
  用临时原型验证一个设计问题：逻辑和状态是否合理，或界面应该是什么样。
- **[research](./skills/research/SKILL.md)**
  基于一手来源调研问题，并将结论和引用保存为仓库中的 Markdown 文件。
- **[tdd](./skills/tdd/SKILL.md)**
  先写测试，再开发功能或修复缺陷的 red-green 循环。
- **[writing-for-agents](./skills/writing-for-agents/SKILL.md)**
  编写或精简供代理阅读的技能、AGENTS.md、CLAUDE.md 和参考文档。

## 禁止隐式调用

主插件技能都允许模型隐式调用（由 `scripts/check-repo.mjs` 检查）。若在自己的副本中要禁止某个技能被模型自动选用，各平台使用以下参数，设置后用户仍可显式调用：

| 平台 | 参数 | 效果 |
| --- | --- | --- |
| Claude Code | `SKILL.md` frontmatter 中 `disable-model-invocation: true` | 描述不进入模型上下文，模型和其他技能都不能通过 Skill 工具调用；用户仍可用 `/技能名` 调用 |
| Codex | `agents/openai.yaml` 中 `policy.allow_implicit_invocation: false` | 模型不会根据描述自动选用；用户仍可用 `$技能名` 调用 |
| DeepSeek Harness | `SKILL.md` frontmatter 中 `disable-model-invocation: true` | DSH 的目录加载器将其转换为 `invocation.modelInvocable: false`；用户仍可用 `/技能名` 调用 |

这些参数只限制平台的调用机制，模型按路径直接读取 `SKILL.md` 时不受限制。

## 升级说明

### 4.5.0

新增会话启动钩子，注入默认工作流；`/implement` 只有一张任务单时也派子代理；`/setup-dikui-skills` 增加 Testing 一节和按版本号运行全量测试的 pre-push 钩子。

### 3.0.0

插件与 marketplace 统一改名为 `gungnir`。已安装旧插件 `dikui-skills@dikui` 时，先卸载再按上面的命令安装；旧本地插件同样先卸载，再添加新的本地 marketplace。

```bash
claude plugin uninstall dikui-skills@dikui
```

技能 `code-review` 改名为 `diff-review`，`pr` 改名为 `pr-body`。
