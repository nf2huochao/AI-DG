# AI开发治理局 v2.0.0 · Public Beta

**你定目标、做关键决定、验收最终结果。** 一次核对可以在一个对话里做。长期项目仍可让不同对话分工开发和验收。

[下载运行包](https://github.com/nf2huochao/AI-DG/releases/download/v2.0.0/ai-dev-governance-v2.0.0.zip) · [中文图文指南](https://github.com/nf2huochao/AI-DG/blob/v2.0.0/README.md) · [English guide](https://github.com/nf2huochao/AI-DG/blob/v2.0.0/README.en.md) · [版本差异](https://github.com/nf2huochao/AI-DG/compare/v1.2.0...v2.0.0)

## 从 v1.2.0 升级，有什么变化？

- **查最终成品。** 对照原始要求，区分已核对的内容、缺失依据、需要修改的差异、独立复核和用户取舍。支持复查成稿和来源的变化。机器匹配只覆盖明确列出的条件。
- **少让你来回确认。** 查看进度时能看到谁接手、等哪次评审、哪些任务挂起，以及需要你决定的问题、建议与影响。审批记录有冲突先核实，不能据此恢复授权。
- **按证据验收。** 新通过记录要关联对应评审。用户采纳要有当前交付版本的逐项反馈。历史缺口仍然可见。
- **换工具接着做。** 同一工作区内的另一种本地工具可以核对脱敏交接摘要、原始证据、经验是否仍有效。资料有变、经验被撤回或项目不同，就回原始记录核实。身份与权限不随文件迁移。

## 在 Windows 上开始

下载并解压运行包，在 `AIDG` 目录让 Codex 运行 `scripts/install-local-skill.ps1`。如已安装，先核实来源和备份方案。不要直接覆盖现役项目。新开对话输入全大写的 `$AIDG` 并试试下面的请求。

> $AIDG 对照规格表审这份商品页。哪些型号有误？哪些说法证据不足？只给建议，不要上架。

完整团队仍依赖平台提供的真实对话、身份、收发和回唤。外参师与 MCP 可选。已经验证 Codex 与 Hermes 的本地工具接续，**尚未验证两个模型自主协作**。本版仍在收集外部用户反馈。

## English

**Set the goal, make key decisions and judge the result.** Start with one chat for an individual check or use distinct conversations for implementation and review.

- Check the actual deliverable against the original criteria. Separate evidence gaps, corrections, independent review and user decisions. Compare changed inputs and outputs with a previous receipt.
- See who acts next, open reviews, paused tasks, recommendations and impact. Conflicting approval records require reconciliation.
- New passes must link to their reviews. User acceptance needs feedback for the relevant criteria and version. Historical gaps remain visible.
- Recheck redacted local handoffs in the same workspace. Changed evidence, withdrawn lessons or a different project invalidate prior assumptions. Identities and permissions do not transfer.

Extract the ZIP and ask Codex to run `scripts/install-local-skill.ps1` from the `AIDG` directory. Verify existing installs and plan a backup before upgrading. Open a new chat and type `$AIDG`. A separate lowercase `aidg` copy is available for compatible hosts.

> $AIDG Check this listing against the spec sheet. Flag incorrect models and unsupported claims. Review only. Do not publish.

Full teams need real conversation identities, two-way messaging and wakeups. The External Advisor and MCP are optional. Local tool handoff was tested with Codex and Hermes. Autonomous collaboration between models remains unverified.

[问题反馈 / Issues](https://github.com/nf2huochao/AI-DG/issues/new/choose) · 请勿提交凭据、客户资料、私人代码或原始日志。Omit credentials, customer data, private code and raw logs.
