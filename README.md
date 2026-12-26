[**English**](README.en.md)　·　简体中文　·　[下载运行包](https://github.com/nf2huochao/AI-DG/releases/download/v2.0.0/ai-dev-governance-v2.0.0.zip)　·　[首次使用](docs/FIRST-USE-ONBOARDING.zh-CN.md)　·　[更新记录](CHANGELOG.md)　·　[反馈问题](https://github.com/nf2huochao/AI-DG/issues/new/choose)

# AI开发治理局 · AI Dev Governance

**你说清想要的结果，AI 分工去做。谁做了什么、谁验过、哪里还卡着，你随时都能看。**

AI开发治理局（`$AIDG`）是一款开源 Skill。它让你在 Codex 里用三个看得见的独立对话管理长期项目。**天枢核**守住目标，**司策令**拆任务、验收和退修，**执造者**动手实现。需要第二意见时，还可以请**外参师**独立复核。写代码的 AI 不能给自己签字通过。

[![天枢核远眺，外参师观星，司策令推演，执造者在案前制作机关](https://cdn.jsdelivr.net/gh/nf2huochao/AI-DG@0249b8a2382fa96367122dbe0b84f3071719cf7d/docs/images/readme/four-roles-banner.webp)](docs/images/four-roles-banner.png)

[**v2.0.0 公开测试版**](https://github.com/nf2huochao/AI-DG/releases/tag/v2.0.0)　·　[这次更新了什么](docs/RELEASE-v2.0.0.md)　·　[Apache-2.0](LICENSE)

**小事，一个对话就能做。** 拿一份报告来核数字，或让 AI 把想法整理成提示词，都不用先建团队。只有长期工作需要持续分工、独立验收时，再启用完整接力。

## 你只需要说清这三件事

| 你关心的事 | 你可以直接这样说 | AI 应该怎么做 |
| --- | --- | --- |
| 目标 | 给笔记工具加自动保存，关掉再打开不能丢字。 | 把“重开后原文还在”写进验收要求。 |
| 决定 | 先做本地版，不上传。涉及同步再问我。 | 只处理已授权的工作。需要批准时，说明建议、理由和影响。 |
| 结果 | 我看不懂代码，给我看这版到底有没有保存成功。 | 对照同一版软件的实际操作和结果，说明谁复核了、还有什么没验证。 |

## 复制给 Codex 安装

```text
请从 https://github.com/nf2huochao/AI-DG 的 v2.0.0 标签安装 AI开发治理局（AIDG）。先检查 AIDG 和旧名 ai-dev-governance，已有版本就停下说明来源和备份方案，不覆盖或迁移项目。没有旧版时用 scripts/install-local-skill.ps1 安装，完成后告诉我如何在新对话调用。
```

新建 Codex 对话，输入 **`$AIDG`**，选择 **AI开发治理局**。如果没有显示，重启 Codex 再试。首次使用建议在 Windows 上操作。没有 Git 可以[下载 ZIP](https://github.com/nf2huochao/AI-DG/releases/download/v2.0.0/ai-dev-governance-v2.0.0.zip)，解压后让 Codex 在 `AIDG` 文件夹运行安装脚本。

<details>
<summary>Windows PowerShell 手动安装和旧版更新</summary>

需要 Git。安装器默认将运行文件复制到当前用户的 `.agents/skills/AIDG`。检测到同名安装会停止。

```powershell
$src = Join-Path $env:TEMP ("ai-dev-governance-" + [guid]::NewGuid())
git clone --depth 1 --branch v2.0.0 https://github.com/nf2huochao/AI-DG.git $src
if ($LASTEXITCODE -ne 0) { throw "GitHub download failed" }
powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $src "scripts\install-local-skill.ps1")
```

已有版本时，先核实当前加载位置，确认备份方案后再把旧版移出技能扫描目录。正在进行的项目应先完成交接，核对规则差异后再决定是否迁移。

</details>

## 第一次用，挑一句发出去

**还没想清楚要什么**　内置提示词先行者（PP）一次只问一个影响结果的问题。你可以跳过、让它决定或直接生成。

> $AIDG 帮我把笔记工具的想法整理成一份能交给新对话的提示词。先不开发。

**只想检查一份成稿**　附上原始材料和最终文件。在当前对话查看差异。

> $AIDG 对照这份规格表检查商品页。列出型号错误、缺少依据的卖点和需要我决定的措辞。只审稿，不上架。

**准备长期开发**　在独立的项目目录打开 Codex，明确需要团队。

> $AIDG 用默认角色名建立团队，为现有笔记工具加本地自动保存。用测试笔记验证，关掉重开后原文还在。不读私人笔记，不上传。先核实团队通信，再给我看启动摘要。

原对话保留为天枢核，只另建司策令与执造者。三个对话须先验证真实收发和回唤。核对摘要里的目标、范围和验收方法后，你可以说“批准这版摘要，在约定范围内开工”。只生成提示词时到交稿就停。

## 三个对话接力，谁来判断做得对不对？

同样一句“给笔记加上自动保存”，四个角色关注的是四件不同的事。

<a href="docs/images/roles/core-architect.png"><img src="https://cdn.jsdelivr.net/gh/nf2huochao/AI-DG@0249b8a2382fa96367122dbe0b84f3071719cf7d/docs/images/readme/core-architect.webp" align="left" width="48%" alt="天枢核"></a>

### 天枢核 · 定方向

天枢核记住你最关心的事。关掉应用再打开，刚写的字还得在。

**只做本地保存，用测试笔记验证。没有批准就不能上传数据。**

<br clear="all">
<br>

<a href="docs/images/roles/mission-planner.png"><img src="https://cdn.jsdelivr.net/gh/nf2huochao/AI-DG@0249b8a2382fa96367122dbe0b84f3071719cf7d/docs/images/readme/mission-planner.webp" align="right" width="48%" alt="司策令"></a>

### 司策令 · 拆任务，验结果

司策令先写好验收办法，再把任务交给执造者。交付回来后，由它查验实际结果。

**输入“周五 10 点交稿”，不点保存就退出。重开后这行字还在吗？**

<br clear="all">
<br>

<a href="docs/images/roles/build-executor.png"><img src="https://cdn.jsdelivr.net/gh/nf2huochao/AI-DG@0249b8a2382fa96367122dbe0b84f3071719cf7d/docs/images/readme/build-executor.webp" align="left" width="48%" alt="执造者"></a>

### 执造者 · 写代码，交证据

执造者负责改代码、测试和交接。只有执造者能改正式业务代码，验收由司策令负责。

**如果界面提示“已保存”，重开却是空白，就交回失败记录，修复后按原步骤再测。**

<br clear="all">
<br>

<a href="docs/images/roles/external-advisor.png"><img src="https://cdn.jsdelivr.net/gh/nf2huochao/AI-DG@0249b8a2382fa96367122dbe0b84f3071719cf7d/docs/images/readme/external-advisor.webp" align="right" width="48%" alt="外参师"></a>

### 外参师 · 独立复核

遇到分歧或影响重大的结论，可以请外参师独立复核。经授权可用其他工具只读检查，MCP 可选。

**正常退出测过了，断电呢？没测过，就标明“尚未验证”。**

<br clear="all">
<br>

你随时可以进入对应对话看进度、指出误解。正常接力由角色发送消息，发完让出执行权，等真实回复再继续。**不用你逐条复制，也不靠反复查询对方来维持进度。**

## 你离开电脑后，哪些事能继续？

比如，你只批准了本地保存。**云同步先挂起，本地测试照常做。** 团队把“是否允许上传笔记”记入《等你回来批》，先完成已获准的断网保存和重开测试。只有原范围内、互不依赖且没有写入冲突的工作可以继续。你回来后可以直接问：

> $AIDG 现在做到了哪一步？只列出要我决定的事、你的建议和影响。先别改东西。

**只问进度不会唤醒团队。** 真正持续运行需要平台能收发消息和回唤。客户端停止、额度用尽或没有独立任务时，工作会停在可恢复的位置。并行分线须另有项目授权。

## v2.0.0 如何接着上次做？

- **换对话。** 在原工作区说“按最后一次真实交接继续”。先查目标、交付版本、评审和待批项。记录冲突就核对原件，避免重建团队或重做旧任务。
- **换要求。** 原来点“保存”后重开成功，不能证明现在不点也能保存。只重验受影响的结论，保留已有决定。失败过的办法要有新依据才重试。
- **换工具。** 经你允许，另一个能访问同一本地工作区的工具可以用脱敏摘要复查原件。资料变化或经验撤回后须重新核对。**角色、权限和批准不会随文件传过去。**

[项目记忆](protocols/project-memory.md) · [本地跨工具交接](protocols/work-handoff.md) · [中断恢复](docs/FAILURE-RECOVERY.zh-CN.md)

## 除了开发，还能交给它什么？

| 工作 | 能查到什么 | 还需要谁判断 |
| --- | --- | --- |
| 市场调研 | 对照保存的原文、日期和链接，检查引文有没有贴错来源 | 审查者判断来源可靠性、反例和遗漏 |
| 商品介绍 | 对照原始规格，区分 AD-20 和 AD-200，指出缺少支持的说法 | 专业人员判断功能表述，你决定语气和是否上架 |
| 数量测算 | 按原始数值复算指定倍数，检查结果和单位 | 审查者核对假设和遗漏成本，你决定是否采纳 |

文本核对有明确范围。图片效果、软件能否运行、用户是否满意，都需要对应的实际证据。[查看核对方法](protocols/general-work.md)

## 使用前要知道的边界

**只有一个对话可以用吗？** 可以完成单次工作。完整团队需要可核实身份的独立对话、双向通信和回唤。缺少能力时会说明缺口，不能让同一对话扮演多个角色来签字。安装 Skill 不会增加客户端没有的能力。

**哪些事需要我批准？** 对外发送、公开发布、付费、操作生产环境、写入真实业务数据、使用凭据、不可逆操作和改变已冻结的架构。认可草稿不代表授权发布。实际隔离仍由工具和权限设置保障。

**跨工具验证到了哪一步？** 已用 Codex 和 Hermes 的本地工具验证同一工作区的交接与复查。没有验证两个模型自动协作，也不保证所有客户端、账户都能自动建队。公开测试仍在收集反馈（`EXTERNAL_VALIDATION_IN_PROGRESS`）。

<details>
<summary>技术文档与完整协作规则</summary>

[团队启动](references/BOOTSTRAP-RUNBOOK.md)（`TEAM_FIRST_BOOTSTRAP`） · [提示词先行者](references/PROMPT-PIONEER.md) · [接力](protocols/relay-protocol.md) · [验收](protocols/review-protocol.md) · [并行](protocols/rolling-work.md) · [巡检](protocols/watchdog.md) · [异常升级](protocols/escalation-protocol.md) · [外参师接入](docs/MCP-EXTERNAL-ADVISOR-SETUP.zh-CN.md)

项目记录保存在 `.ai-governance/`。工作目标、项目记忆、交接日志和待批清单可能包含私密信息，请勿公开上传。需要小写名称的独立工具可在单独目录安装 `aidg` 便携副本。

</details>

## 历史版本

| 版本 | 主要变化 |
| --- | --- |
| [v2.0.0](https://github.com/nf2huochao/AI-DG/releases/tag/v2.0.0) | 按目标核对成品、区分待审和待决定、查看挂起事项、本地跨工具接续与经验复核 |
| [v1.2.0](https://github.com/nf2huochao/AI-DG/releases/tag/v1.2.0) | 调研、商品文案和测算核对，交付稿与用户反馈版本核验，按授权持续并行 |
| [v1.1.0](https://github.com/nf2huochao/AI-DG/releases/tag/v1.1.0) | 独立质量治理，逐项核对交付版本、原始结果与反例 |
| [v1.0.1](https://github.com/nf2huochao/AI-DG/releases/tag/v1.0.1) | 按依据逐项复核、验收文件变更检测、历史身份恢复和记忆追溯 |
| [v1.0.0](https://github.com/nf2huochao/AI-DG/releases/tag/v1.0.0) | 内置 PP、项目记忆、变更追溯和按用户结果验收 |
| [v0.1.7](https://github.com/nf2huochao/AI-DG/releases/tag/v0.1.7) | 外参师改为可选，待批任务可以挂起 |
| [v0.1.6](https://github.com/nf2huochao/AI-DG/releases/tag/v0.1.6) | 修复恢复误判，核对任务快照和安装来源 |
| [v0.1.5](https://github.com/nf2huochao/AI-DG/releases/tag/v0.1.5) | 检查交接后的轮询，核对外参师连接目标 |
| [v0.1.4](https://github.com/nf2huochao/AI-DG/releases/tag/v0.1.4) | 写入前校验，区分实现、测试、真实接通和用户验收 |
| [v0.1.3](https://github.com/nf2huochao/AI-DG/releases/tag/v0.1.3) | 核对线程身份、交付证据和任务结束条件 |
| [v0.1.2](https://github.com/nf2huochao/AI-DG/releases/tag/v0.1.2) | 修复角色创建重试和历史记录恢复 |
| [v0.1.1](https://github.com/nf2huochao/AI-DG/releases/tag/v0.1.1) | 改进首次引导、安装和证据说明 |
| [v0.1.0](https://github.com/nf2huochao/AI-DG/releases/tag/v0.1.0) | 首个公开测试系列，建立四角色接力规则 |
| [v0.1.0-beta.1](https://github.com/nf2huochao/AI-DG/releases/tag/v0.1.0-beta.1) | 最初的公开测试包 |

[完整更新记录](CHANGELOG.md) · [版本发布页](https://github.com/nf2huochao/AI-DG/releases) · [提交使用反馈](https://github.com/nf2huochao/AI-DG/issues/new/choose)

反馈时请提供版本、复现步骤和脱敏截图。请勿上传凭据、客户资料、私有源码、聊天原文或完整日志。
