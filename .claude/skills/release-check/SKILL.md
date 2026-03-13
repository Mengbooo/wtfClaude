---
name: release-check
description: This skill should be used when the user is about to release or deploy, mentions "发布", "上线", "release", "deploy", or needs a pre-release checklist verification.
version: 1.0.0
---

# release-check

收到 `/release-check` 指令时，按以下步骤执行：

1. 代码状态检查
   - `git status`：确认没有未提交的改动
   - `git log --oneline -5`：确认最近提交内容符合预期
   - 确认当前分支正确

2. 版本号检查
   - 读取 package.json / pyproject.toml / 对应版本文件
   - 确认版本号已更新，符合 semver
   - 确认 changelog 已更新（如果项目有）

3. 依赖检查
   - 确认 lock 文件与 package.json 同步
   - 检查是否有已知安全漏洞（如果有 audit 工具）

4. 输出发布清单
   - 本次发布的改动摘要
   - 版本号
   - 待确认事项列表

全部检查完成后输出结论，等我确认后再执行打 tag 和 push。
