[简体中文](README.md)　·　**English**　·　[Download ZIP](https://github.com/nf2huochao/AI-DG/releases/download/v2.0.0/ai-dev-governance-v2.0.0.zip)　·　[Getting started (中文)](docs/FIRST-USE-ONBOARDING.zh-CN.md)　·　[Changelog](CHANGELOG.md)　·　[Report an issue](https://github.com/nf2huochao/AI-DG/issues/new/choose)

# AI Dev Governance · AI开发治理局

**Describe the result you want. See who did the work, who checked it and what still needs your attention.**

AI Dev Governance (`$AIDG`) is an open-source Skill for managing long-running projects in three visible Codex chats. The **Core Architect** keeps the project on course. The **Mission Planner** assigns work, checks results and requests corrections. The **Build Executor** implements changes. An optional **External Advisor** can offer a second opinion. The author cannot sign off on their own work.

![The architect surveys the landscape, the planner maps the work, the executor builds a bridge and the advisor observes from a distance](docs/images/v1/atelier.webp)

[**v2.0.0 Public Beta**](https://github.com/nf2huochao/AI-DG/releases/tag/v2.0.0)　·　[What's new](docs/RELEASE-v2.0.0.md)　·　[Apache-2.0](LICENSE)

**One chat is enough for a small job.** Check the figures in a report or turn a rough idea into a prompt without setting up a team. Start a team when a longer project needs separate people or conversations for implementation and review.

## Three things you control

| What matters | What you might say | What the assistant should do |
| --- | --- | --- |
| Goal | Add autosave to my notes app. I need the text back when I reopen it. | Make the text surviving a restart an explicit acceptance criterion. |
| Decisions | Keep everything local. Ask before adding sync. | Stay within scope. Explain any decision, the recommendation and the consequences. |
| Result | I can't read code. Show me whether this build saved my note. | Show what happened on that build, who reviewed it and what remains untested. |

## Paste this into Codex to install

```text
Install AI Dev Governance (AIDG) from tag v2.0.0 at https://github.com/nf2huochao/AI-DG. First check for AIDG and the old name ai-dev-governance. If either exists, stop and explain its source and backup options. Do not overwrite installations or migrate projects. Otherwise use scripts/install-local-skill.ps1 and tell me how to invoke it in a new chat.
```

Open a new Codex chat, type **`$AIDG`** in uppercase and select **AI开发治理局**. If it does not appear, restart Codex. Windows is the primary tested environment. Without Git, [download the ZIP](https://github.com/nf2huochao/AI-DG/releases/download/v2.0.0/ai-dev-governance-v2.0.0.zip), extract it and ask Codex to run the installer inside the `AIDG` folder.

<details>
<summary>Manual Windows PowerShell install and upgrades</summary>

Requires Git. The installer copies runtime files to `.agents/skills/AIDG` under your home directory by default. It stops if it finds an existing installation.

```powershell
$src = Join-Path $env:TEMP ("ai-dev-governance-" + [guid]::NewGuid())
git clone --depth 1 --branch v2.0.0 https://github.com/nf2huochao/AI-DG.git $src
if ($LASTEXITCODE -ne 0) { throw "GitHub download failed" }
powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $src "scripts\install-local-skill.ps1")
```

If you already have a copy, check which one is loaded. Agree on a backup before moving the old copy outside discovery paths. On active projects, finish the current handoff and compare the rules before deciding whether to migrate.

</details>

## Try one of these requests

**Still exploring an idea?** The built-in Prompt Pioneer (PP) asks one important question at a time. You can skip a question, delegate a choice or ask for the prompt immediately.

> $AIDG Turn my notes app idea into a prompt I can use in a new chat. Don't start development yet.

**Checking a draft?** Attach the source material and the actual deliverable. Review the differences in your current chat.

> $AIDG Check this listing against the spec sheet. Flag incorrect models, unsupported claims and wording I should decide on. Review only. Do not publish.

**Starting a longer project?** Open a separate project folder in Codex and ask for a team.

> $AIDG Set up a team with the default role names. Add local autosave to my notes app. Use test notes and check that the exact text survives a restart. Do not read private notes or upload anything. Verify team communication first, then show me the startup summary.

The original conversation stays the Core Architect. Only the Mission Planner and Build Executor need new chats. The team verifies actual receipt, replies and wakeups before planning. Check the goal, boundaries and acceptance criteria, then say “I approve this summary. Start within the agreed scope.” A prompt-only request ends when the prompt is delivered.

## What counts as evidence?

A “Saved” indicator is easy to see. What matters is whether **you can pick up where you left off**. The planner defines the check first and asks the executor for the steps and results on the actual build.

![Example: enter a note without saving. An empty note after restart needs rework. Retest the fix and check the exact text.](docs/images/v2/acceptance-en.svg)

In this example, the note is blank on the first restart. Keep the failure record, return it for correction and repeat the same test. **That result covers a normal exit.** Recovery after a power failure needs a separate check. If all the reviewer saw was code, runtime behavior remains unverified.

## Three working conversations and an optional reviewer

<table>
<tr>
<td width="50%" valign="top"><img src="docs/images/roles/core-architect.png" width="100%" alt="The Core Architect surveys the landscape"><br><strong>Core Architect · Direction</strong><br>Tracks your goals and limits. When someone proposes cloud sync, the architect checks your instructions before the scope changes.</td>
<td width="50%" valign="top"><img src="docs/images/roles/mission-planner.png" width="100%" alt="The Mission Planner maps out work"><br><strong>Mission Planner · Assignment and review</strong><br>Turns “don't lose text” into a repeatable check. Reviews the delivered version and requests missing evidence or a fix.</td>
</tr>
<tr>
<td valign="top"><img src="docs/images/roles/build-executor.png" width="100%" alt="The Build Executor at work"><br><strong>Build Executor · Implementation</strong><br>Writes code, runs tests, commits and hands work back. This role owns the official changes and cannot approve its own work.</td>
<td valign="top"><img src="docs/images/roles/external-advisor.png" width="100%" alt="The External Advisor observes the sky"><br><strong>External Advisor · Independent challenge</strong><br>Looks for shared blind spots when a decision is disputed. Other tools may perform authorized read-only checks. MCP is optional.</td>
</tr>
</table>

Open any role's chat to see progress or correct a misunderstanding. During a normal handoff, the sender yields control until an actual message or scheduled event arrives. **You do not need to copy every message. The team does not poll other chats.**

## What can continue while you're away?

![Cloud sync needs separate approval. Already authorized offline and restart tests can continue.](docs/images/v2/approval-en.svg)

Pending decisions go into a list for you. Other work toward the same goal may continue if it is authorized, independent and has no conflicting writes. When you return, ask:

> $AIDG Where are we? Show me just the decisions you need from me, your recommendation and the impact. Don't change anything yet.

**Checking progress does not wake the team.** Continued work depends on platform messaging and wakeups. If the client stops, quota runs out or nothing independent remains, work pauses at a recoverable point. Parallel work requires explicit project authorization.

## How v2.0.0 picks up where you left off

- **New conversation.** Open the original workspace and ask to resume from the last verified handoff. Check the goal, deliverable version, review and pending approvals. Resolve conflicts against original records before recreating roles or repeating work.
- **New requirement.** A previous test that clicked Save says nothing about autosave. Recheck the affected conclusions and keep unrelated decisions. Retry a failed approach only with new evidence.
- **New tool.** With your permission, another tool with access to the same local workspace can recheck original files against a redacted brief. Reassess changed sources and withdrawn lessons. **Role identity, permissions and approvals do not travel with the file.**

[Project memory](protocols/project-memory.md) · [Local tool handoff](protocols/work-handoff.md) · [Recovery (中文)](docs/FAILURE-RECOVERY.zh-CN.md)

## Beyond software development

| Work | What the assistant can check | Where judgement matters |
| --- | --- | --- |
| Market research | Compare quotations with saved text, dates and links. Catch swapped sources. | A reviewer assesses credibility, missing evidence and counterexamples. |
| Product copy | Check exact models like AD-20 versus AD-200 and flag unsupported claims. | A specialist checks meaning. You decide tone and publication. |
| Estimates | Recompute specified integer multiples from source data and check units. | A reviewer checks assumptions and omitted costs. You decide whether to rely on the estimate. |

Text checks have limits. Visual quality, runtime behavior and user satisfaction each need their own evidence. [How checks work](protocols/general-work.md)

## Practical limits

**What if I have just one chat?** You can do one-off work. A full team requires separate chats with verifiable identities, two-way messaging and wakeups. If the platform lacks a capability, the assistant must say so. One chat acting out several roles cannot provide independent approval. Installing a Skill cannot add missing client tools.

**What needs my approval?** External messages, publishing, spending, production changes, writing real business data, using credentials, irreversible actions and changing frozen architecture. Approving a draft grants no permission to publish it. Actual isolation depends on the permissions enforced by your tools.

**How far does cross-tool support go?** Codex and Hermes local tools have been tested on the same workspace. Autonomous collaboration between models remains unverified. Team setup depends on client and account capabilities. We are collecting public beta feedback (`EXTERNAL_VALIDATION_IN_PROGRESS`).

<details>
<summary>Technical references and collaboration rules</summary>

[Team setup](references/BOOTSTRAP-RUNBOOK.md) (`TEAM_FIRST_BOOTSTRAP`) · [Prompt Pioneer](references/PROMPT-PIONEER.md) · [Relay](protocols/relay-protocol.md) · [Review](protocols/review-protocol.md) · [Parallel work](protocols/rolling-work.md) · [Watchdog](protocols/watchdog.md) · [Escalation](protocols/escalation-protocol.md) · [Advisor setup](docs/MCP-EXTERNAL-ADVISOR-SETUP.zh-CN.md)

Project records live in `.ai-governance/`. Keep private goals, memory, handoff logs and approval queues out of public reports. Tools requiring lowercase names can install a separate portable `aidg` copy.

</details>

## Version history

| Version | Main changes |
| --- | --- |
| [v2.0.0](https://github.com/nf2huochao/AI-DG/releases/tag/v2.0.0) | Check actual deliverables, separate review from user decisions, surface pending questions and revalidate local handoffs and lessons |
| [v1.2.0](https://github.com/nf2huochao/AI-DG/releases/tag/v1.2.0) | Research, copy and quantity checks, feedback tied to the handoff, opt-in parallel work |
| [v1.1.0](https://github.com/nf2huochao/AI-DG/releases/tag/v1.1.0) | Per-criterion evidence, build and handoff checks, and counterexamples |
| [v1.0.1](https://github.com/nf2huochao/AI-DG/releases/tag/v1.0.1) | Per-input rechecks, evidence changes, binding history and memory trace |
| [v1.0.0](https://github.com/nf2huochao/AI-DG/releases/tag/v1.0.0) | Built-in PP, project memory, change tracking and outcome review |
| [v0.1.7](https://github.com/nf2huochao/AI-DG/releases/tag/v0.1.7) | Optional advisor and the ability to park pending approvals |
| [v0.1.6](https://github.com/nf2huochao/AI-DG/releases/tag/v0.1.6) | Recovery fixes, snapshot reconciliation and installation checks |
| [v0.1.5](https://github.com/nf2huochao/AI-DG/releases/tag/v0.1.5) | Polling audits and checks on the advisor’s target project |
| [v0.1.4](https://github.com/nf2huochao/AI-DG/releases/tag/v0.1.4) | Validation before recording events and distinct levels of delivery evidence |
| [v0.1.3](https://github.com/nf2huochao/AI-DG/releases/tag/v0.1.3) | Thread identity, linked evidence and stopping rules |
| [v0.1.2](https://github.com/nf2huochao/AI-DG/releases/tag/v0.1.2) | Safer role creation retries and history recovery |
| [v0.1.1](https://github.com/nf2huochao/AI-DG/releases/tag/v0.1.1) | Better first-use guidance, installation and evidence boundaries |
| [v0.1.0](https://github.com/nf2huochao/AI-DG/releases/tag/v0.1.0) | First public beta series with four-role collaboration |
| [v0.1.0-beta.1](https://github.com/nf2huochao/AI-DG/releases/tag/v0.1.0-beta.1) | Initial public beta package |

[Full changelog](CHANGELOG.md) · [All releases](https://github.com/nf2huochao/AI-DG/releases) · [Report an issue](https://github.com/nf2huochao/AI-DG/issues/new/choose)

Include the version, reproduction steps and redacted screenshots. Keep credentials, customer information, private code, raw conversations and full logs out of public issues.
