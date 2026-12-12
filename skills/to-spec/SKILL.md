---
name: to-spec
description: "将已讨论的需求整理成 spec 或按授权写入项目 tracker 时使用。"
---

根据对话、现有代码和相关 ADR 整理需求，不重新访谈。使用 [需求模板](SPEC.md)，说明可观察的测试边界，优先沿用现有接口，标明尚缺的决定。

仅请求草稿时在会话交付。已授权落盘时按项目约定，缺省用 `.scratch/<feature-slug>/spec.md`，顶部保留 `Status: ready-for-agent`。获得发布授权后才写远程 tracker 并加 `ready-for-agent` 标签。只在请求含拆单时继续 /to-tickets。
