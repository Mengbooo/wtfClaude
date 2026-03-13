# wtfClaude

个人 Claude Code 配置模板，将全局行为规则、权限控制、命令、技能和子 Agent 统一管理在一处。

[English](README.md)

---

## 概述

Claude Code 从两个位置读取配置：

- `~/.claude/` — 全局配置，对所有项目生效
- `<项目>/.claude/` + `<项目>/CLAUDE.md` — 项目级配置，覆盖全局

`wtfClaude` 是全局层的维护源。运行一次 `install.sh`，之后每个 Claude Code 会话都自动继承这套规则。

---

## 仓库结构

```
wtfClaude/
├── CLAUDE.md                        # 全局行为规则（入口）
├── install.sh                       # 安装脚本（macOS/Linux）
├── install.ps1                      # 安装脚本（Windows）
├── .gitignore
├── README.md
├── README.zh.md
└── .claude/
    ├── settings.json                # 工具权限配置（不含密钥）
    ├── rules/
    │   ├── core.md                  # 语言、代码风格、工具使用
    │   ├── config.md                # 文件结构、命名约定、依赖管理
    │   └── release.md               # 发布流程、版本号、禁止操作
    ├── commands/
    │   ├── runtime-diagnosis.md     # /runtime-diagnosis — 收集日志和状态
    │   ├── incident-triage.md       # /incident-triage — 线上故障分诊
    │   ├── config-migration.md      # /config-migration — 安全配置变更
    │   ├── release-check.md         # /release-check — 发布前检查
    │   └── handoff.md               # /handoff — 生成会话交接文档
    ├── skills/
    │   ├── runtime-diagnosis/       # 自动触发：运行时诊断上下文
    │   ├── incident-triage/         # 自动触发：故障分诊上下文
    │   ├── config-migration/        # 自动触发：配置迁移上下文
    │   ├── release-check/           # 自动触发：发布检查上下文
    │   └── handoff/                 # 自动触发：会话结束提醒
    └── agents/
        ├── reviewer.md              # 子 Agent：代码审查
        └── explorer.md              # 子 Agent：代码库探索
```

### 各层说明

| 层级 | 文件 | 用途 |
|------|------|------|
| 入口 | `CLAUDE.md` | Claude 优先读取的顶层规则 |
| 权限 | `.claude/settings.json` | Shell 命令白名单/黑名单 |
| 规则 | `.claude/rules/*.md` | 按主题拆分的详细行为规则 |
| 命令 | `.claude/commands/*.md` | 用户主动触发的斜杠命令（`/xxx`） |
| 技能 | `.claude/skills/*/SKILL.md` | Claude 根据上下文自动调用 |
| Agent | `.claude/agents/*.md` | 专用子 Agent |

---

## 安装

macOS / Linux：
```bash
git clone https://github.com/YOUR_USERNAME/wtfClaude
cd wtfClaude
bash install.sh
```

Windows（PowerShell）：
```powershell
git clone https://github.com/YOUR_USERNAME/wtfClaude
cd wtfClaude
.\install.ps1
```

脚本会：
1. 创建或合并 `~/.claude/CLAUDE.md`
2. 将 `permissions` 合并到 `~/.claude/settings.json`（保留你现有的 `env` 配置）
3. 可选：将 `rules/`、`skills/`、`agents/`、`commands/` 复制到 `~/.claude/`

> 合并 settings.json 需要 `node` 或 `python3`，两者都没有时会提示手动合并。

### 更新

```bash
git pull
bash install.sh   # Windows 用 .\install.ps1
```

---

## 使用方法

### 斜杠命令

安装后，在任意 Claude Code 会话中直接使用：

| 命令 | 功能 |
|------|------|
| `/runtime-diagnosis` | 收集进程状态、日志、依赖健康情况，输出诊断报告 |
| `/incident-triage` | 线上故障分诊——最近发布记录、错误日志、资源使用、可能原因 |
| `/config-migration` | 备份配置、执行变更、校验结果、失败时自动回滚 |
| `/release-check` | 发布前检查——git 状态、版本号、changelog、lock 文件同步 |
| `/handoff` | 生成 `HANDOFF.md`——记录当前进度、尝试过的方案、死路和下一步，让下一个 Claude 会话直接接续 |

### 推荐的第三方 Skill

```bash
npx skills add tw93/claude-health
```

系统性审查 Claude Code 配置的健康状况，覆盖所有层级（CLAUDE.md、rules、skills、hooks、MCP）。定期运行或感觉协作不顺时使用，通过 `/health` 触发。

### Agents

Claude 会在任务匹配时自动调用对应 Agent，也可以直接描述需求触发：

- **reviewer** — 让 Claude "review 这个文件"，会按正确性、安全性、简洁性、一致性四个维度输出审查结论
- **explorer** — 让 Claude "探索这个代码库"，会输出项目结构、入口文件、核心文件清单的结构化报告

---

## 项目级自定义

每个项目可以有自己的 `CLAUDE.md` 来补充或覆盖全局规则。Claude 会同时加载全局和项目级配置并合并。规则冲突时项目级通常优先，但 Claude 可能尝试同时满足两者——冲突规则应写得明确清晰，避免歧义：

```markdown
# 项目特有规则
- 包管理器只用 pnpm
- 不要修改 src/generated/ 下的文件
- 提交前必须运行 pnpm lint
```

也可以添加项目专属命令：

```
my-project/
└── .claude/
    └── commands/
        └── db-migrate.md    # /db-migrate — ��目专属命令
```

---

## 添加或修改内容

### 添加新规则

编辑 `.claude/rules/` 下的对应文件，或新建一个，然后重新运行 `install.sh`。

### 添加新命令

创建 `.claude/commands/my-command.md`，需要 frontmatter：

```markdown
---
description: 命令的用途说明
allowed-tools: [Read, Bash]
---

# My Command

告诉 Claude 收到此命令时应该做什么...
```

### 添加新 Skill

创建 `.claude/skills/my-skill/SKILL.md`，需要 frontmatter：

```markdown
---
name: my-skill
description: Claude 应该在什么情况下自动调用这个 skill...
version: 1.0.0
---
```

### 添加新 Agent

创建 `.claude/agents/my-agent.md`，需要 frontmatter：

```markdown
---
name: my-agent
description: 什么情况下调用这个 agent...
tools: Read, Glob, Grep
model: sonnet
color: blue
---
```

### 修改权限

编辑 `.claude/settings.json`。注意：`Bash(git *)` （有空格）要求命令必须有参数，`Bash(git*)` （无空格）匹配所有以 git 开头的字符串。

---

## 密钥与环境变量

API token 等敏感信息不存入本仓库，保存在 `~/.claude/settings.json` 的 `env` 字段中：

```json
{
  "env": {
    "ANTHROPIC_AUTH_TOKEN": "your-token-here",
    "ANTHROPIC_BASE_URL": "https://..."
  },
  "permissions": { ... }
}
```

`install.sh` 不会修改 `env` 字段，更新配置时密钥不会丢失。

---

## 注意事项

- `CLAUDE.md` 和 `.claude/rules/` 中的规则是给 Claude 的指令，不是程序强制执行的约束。Claude 偶尔可能不完全遵守。
- `settings.json` 中的权限由 Claude Code 强制执行，被拒绝的命令无论 Claude 是否想执行都会被拦截。
- 项目级和全局 `CLAUDE.md` 会被同时加载并合并。规则冲突时项目级通常优先，但 Claude 可能尝试同时满足两者——冲突规则应写得明确清晰。
- 安装到 `~/.claude/` 的命令、skills 和 agents 全局可用。如果只想在某个项目中使用，放到该项目的 `.claude/` 下即可。
- 修改 `wtfClaude` 中的文件后，需要重新运行 `install.sh` 才能同步到 `~/.claude/`。
