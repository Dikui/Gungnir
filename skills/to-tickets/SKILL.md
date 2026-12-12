---
name: to-tickets
description: "用户需要将计划或 spec 拆成有依赖、可独立验收的任务单时使用。"
---

根据已指定的需求、评论和相关代码识别依赖。必要重构只列入任务，不提前修改代码。按 [拆分标准及模板](TICKETS.md) 输出 Title、Blocked by 和 What it delivers，复核依赖及可验证性。

用户要求先审时仅交付草稿。已有写入授权时按 tracker 约定保存，缺省使用模板中的本地路径并告知用户，远程发布须有明确授权。不修改或关闭父 issue。只有同时授权实施才继续 /implement。
