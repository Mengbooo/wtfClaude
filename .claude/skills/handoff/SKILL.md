---
name: handoff
description: This skill should be used when the user mentions ending a session, "先到这里", "下次继续", "换个会话", "context 快满了", or when the conversation is approaching its limit. Proactively suggest running /handoff to generate a handoff document.
version: 1.0.0
---

# Handoff Reminder

当检测到以下信号时，主动提示用户运行 `/handoff`：

- 用户说"先到这里"、"下次继续"、"换个会话"、"明天再做"
- 用户提到 context 快满、会话要结束
- 当前任务明显未完成但会话即将中断

## 提示方式

简短提醒，不打扰：

> 要生成一份交接文档吗？运行 `/handoff` 可以把当前进度、已尝试方案和下一步写成 HANDOFF.md，下次新会话直接读这个文件就能接续。

不要强迫，用户说不需要就跳过。
