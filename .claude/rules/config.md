# config.md — 配置约定

## 文件结构约定
- 项目级 CLAUDE.md 只写该项目特有规则，不重复全局规则
- 敏感信息（token、密钥、env）只放 ~/.claude/settings.json，不进项目仓库
- .claude/settings.json 只含 permissions，不含 env

## 命名约定
- 文件名用 kebab-case（如 my-config.md）
- 变量名遵循项目已有风格，不强行统一
- 新文件命名前先看同目录已有文件的命名风格

## 依赖管理
- 不主动升级依赖版本
- 不主动切换包管理器（npm/pnpm/yarn）
- 安装新依赖前告知我，等确认后再执行
