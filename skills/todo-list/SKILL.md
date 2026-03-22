---
name: todo-list
description: Use for managing tasks and tracking progress on multi-step work
---

# Todo List Manager

## Overview

Simple task tracking for any multi-step work.

## Commands

```bash
# Add task
todo add "Task description" [priority:high|medium|low]

# List tasks
todo list

# Mark complete
todo done <id>

# Mark in progress
todo start <id>

# Remove task
todo rm <id>
```

## Storage

Tasks stored in `.todos.md` in current directory.

## Format

```markdown
## Task-001 [pending]
**Desc**: Description
**Priority**: high
**Created**: 2026-03-22

## Task-002 [completed]
**Desc**: Another task
**Priority**: medium
**Completed**: 2026-03-22
```
