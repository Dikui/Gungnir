# 场景索引

- 需要访谈时选 /grill-me，比较临时交互时选 /prototype，长期维护界面稿时选 /mockup。
- 多轮规划用 /wayfinder，需求成文用 /to-spec，独立拆单用 /to-tickets，按任务实施用 /implement。
- 工单分流用 /triage，难以复现的问题用 /diagnosing-bugs，按固定指标迭代用 /pursue。
- 测试驱动用 /tdd，受影响范围验证用 /local-test，按基线审查用 /diff-review。PR 正文用 /pr-body，提交或推送用 /safe-push，复盘用 /retro。
- 说明仍有理解障碍时选 /wait-what，需保存一手调研笔记时选 /research，整理技能和项目说明时选 /writing-for-agents。只有明确要配置仓库时使用 /setup-dikui-skills。

## 遇到问题时选方法

遇到下列情况时，推荐对应技能，由用户调用。

| 触发信号 | 技能 | 调用前准备 |
| --- | --- | --- |
| 怀疑解决方向选错，方案主要依赖“大家都这样做” | `/first-principles` | 当前方案 |
| 想找出计划、需求或代码的反例 | `/adversarial-review` | 审查对象；代码需提供基准 |
| 方案越来越复杂，说不清每个部分为什么存在 | `/occams-razor` | 需求文档或需求清单 |
| 需要在真实后端代码中比较几种实现（布局、分配、锁、吞吐等） | `/trial` | 要回答的问题、候选方案、比较指标 |
| 加了多项优化或机制，不清楚收益来自哪个 | `/ablation` | 可量化指标和可重复的测量命令 |
| 模块职责和依赖混乱，改一处牵动多处 | `/cohesion-coupling` | 要分析的模块或目录 |

- `/grill-me` 通过用户回答问题打磨方案；`/first-principles` 由代理查证前提、从头推导，给出保持、调整或换方向的结论。
- `/diff-review` 按编码规范和需求审查代码差异；`/adversarial-review` 由与作者隔离的攻击方针对主张找反例并逐条核实，也能审查计划和需求文档。
- Claude Code 自带的 `/simplify` 简化代码写法；`/occams-razor` 判断方案各组成是否有需求或证据依据。
- `/improve-codebase-architecture` 寻找可深化的模块并讨论改造方案；`/cohesion-coupling` 提供职责、依赖和共同修改的证据与重组方向，不讨论具体接口设计。
- `/diagnosing-bugs` 定位缺陷或性能回退的原因；`/ablation` 在收益已存在时测量各机制的贡献。
- `/prototype` 用临时代码验证逻辑或界面，不写测试；`/trial` 在真实代码中实现几个方案，用同一组测试和测量选出一版。

## 架构维护与术语

- `/improve-codebase-architecture`：维护时查找可深化的模块。需要先拿到职责、依赖和共同修改的证据时，先用 `/cohesion-coupling`。选中的方向回到 `/grill-me` 讨论；具体接口设计用 `/codebase-design`。
- `/domain-modeling`：术语模糊、一词多义，或有难以逆转的决策要记成 ADR 时使用。
