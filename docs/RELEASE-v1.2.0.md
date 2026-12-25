# AI开发治理局 v1.2.0 · 通用工作治理 | Public Beta

在 Codex 里输入 `$AIDG`，把原始材料和准备交付的报告一起交给它。只查草稿时，一个对话就能开始。

> $AIDG 帮我审这份商品介绍。请用规格表核对型号和功率，标出没有依据的说法。只给我修改建议，不要发布。

## 本次更新

- **调研**　逐行核对引文与来源链接，避免两家公司的链接贴反。来源是否可靠、有没有遗漏反例仍需人工判断。
- **商品文案**　对照原始规格核对完整型号、版本和数量，避免把 15 W 当成 5 W。禁用短语检查无法判断所有同义改写。
- **测算**　按原始数据复算表中指定行的整数乘积和单位。假设是否合理、成本是否完整仍需复核。
- **交付和恢复**　交接时记录报告版本，恢复时可与上次回执比较。正式 USER 评审需核对本次交付、验收项和获准留存的原话。旧记录可回放，无法核实反馈时保留待验。
- **持续并行**　默认关闭。项目明确授权后可复用空闲执行者，分批交审，优先让原作者返修。实际派发与唤醒取决于平台，本轮未实测真实子智能体协作。

## 安装

将下面一段复制给 Codex。已有项目请在交接完成后再决定是否切换。安装不会自动迁移历史。

```text
请从 https://github.com/nf2huochao/AI-DG 的 v1.2.0 标签安装 AI开发治理局（AIDG），用仓库的 scripts/install-local-skill.ps1 安装运行文件。先检查 AIDG 和旧名 ai-dev-governance，已有版本就停下告诉我来源和备份方案，不要覆盖或迁移项目。完成后告诉我如何在新对话调用。
```

[首次使用](../docs/FIRST-USE-ONBOARDING.zh-CN.md) · [通用工作](../protocols/general-work.md) · [验收协议](../protocols/review-protocol.md) · [反馈问题](https://github.com/nf2huochao/AI-DG/issues)

## English

Use `$AIDG` in a single chat to check a draft against its sources. Pair quotes with actual link destinations, check product specifications and recompute selected integer quantities in simple Markdown tables. The checks do not establish the truth of a source, the quality of a claim or permission to publish.

Formal reviews pin the delivered report. New USER reviews bind each reply to its criterion, build and handoff. Prior history remains readable. Verify the speaker and scope separately. Project-authorized parallel work supports worker reuse and batch review. Live subagent dispatch and wake-up remain unverified.

```text
Install AI Dev Governance (AIDG) from tag v1.2.0 at https://github.com/nf2huochao/AI-DG using scripts/install-local-skill.ps1. Check for both AIDG and the old name ai-dev-governance. If found, stop and explain its location and backup options. Do not overwrite it or migrate any projects. Tell me how to invoke it in a new chat.
```

This public beta keeps the uppercase Codex command `$AIDG`. Tools requiring lowercase skill names may reject it. Keep existing installations separate and change versions only at a task boundary.
