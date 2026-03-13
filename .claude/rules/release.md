# release.md — 发布规则

## 发布前检查
- 发布前确认所有改动已 commit
- 确认当前分支是正确的发布分支（main/master/release）
- 确认没有未解决的 merge conflict

## 版本号
- 遵循 semver：major.minor.patch
- patch：bug fix
- minor：新功能，向后兼容
- major：破坏性变更

## 禁止操作
- 不在未确认的情况下 push 到 main/master
- 不使用 git push --force，除非我明确要求
- 不跳过 CI/pre-commit hook（--no-verify）

## 发布流程
1. 确认改动、版本号
2. 更新 changelog（如果项目有）
3. 打 tag
4. push
- 以上每步都等我确认后再执行，不自动连续执行
