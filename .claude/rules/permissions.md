# permissions 配置说明

## 格式

```json
{
  "permissions": {
    "allow": ["Bash(command pattern)"],
    "deny":  ["Bash(command pattern)"]
  }
}
```

## Glob 模式规则

| 模式 | 匹配 | 不匹配 |
|------|------|--------|
| `Bash(git *)` | `git status`、`git log --oneline` | `git`（无参数） |
| `Bash(git*)` | `git`、`git status`、`gitk` | — |
| `Bash(npm run *)` | `npm run dev`、`npm run build` | `npm install` |
| `Bash(rm -rf *)` | `rm -rf /tmp/foo` | `rm -rf`（无参数） |

关键区别：
- `git *`（有空格）— 匹配 git 后跟空格再跟任意内容，要求必须有参数
- `git*`（无空格）— 匹配以 git 开头的任意字符串，包括无参数和其他命令名

## deny 优先于 allow

同一条命令同时匹配 allow 和 deny 时，deny 生效。

## 建议写法

```json
{
  "permissions": {
    "allow": [
      "Bash(git status)",
      "Bash(git diff*)",
      "Bash(git log*)",
      "Bash(git branch*)",
      "Bash(npm run *)",
      "Bash(pnpm run *)",
      "Bash(yarn run *)",
      "Bash(node *)",
      "Bash(python *)",
      "Bash(ls *)",
      "Bash(pwd)"
    ],
    "deny": [
      "Bash(rm -rf *)",
      "Bash(git push --force*)",
      "Bash(git reset --hard*)",
      "Bash(git clean -f*)",
      "Bash(DROP *)",
      "Bash(DELETE FROM *)"
    ]
  }
}
```

## 注意事项

- allow 列表为空时，所有命令都需要用户手动确认
- deny 列表只拦截精确匹配的模式，不能替代 allow 的细粒度控制
- 项目级 `.claude/settings.json` 的 permissions 会与全局合并，两者的 allow/deny 都生效
