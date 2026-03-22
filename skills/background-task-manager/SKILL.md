---
name: background-task-manager
description: Use when you need to run long-running bash commands in the background, leave to do other work, and check back later for results. Enables asynchronous task execution with status polling.
---

# Background Task Manager

## Overview

Run bash commands asynchronously, track their status, and retrieve results later. Perfect for long-running tasks where you don't want to block the current session.

**Core principle:** Submit → Execute in background → Poll status → Retrieve result

## When to Use

**Use when:**
- Command takes >30 seconds to complete
- You need to do other work while waiting
- Multiple independent tasks can run simultaneously
- Task output is needed later, not immediately

**Don't use when:**
- Result is needed immediately for next step
- Task requires interactive input
- Task depends on previous task output

## The Pattern

### 1. Submit Task

```bash
# Start a background task
task submit "python train_model.py --epochs 100" --name "model-training"

# Output:
# Task submitted: TASK-20260322-001
# PID: 12345
# Log: ~/.codex/tasks/TASK-20260322-001/output.log
```

### 2. Check Status (Later)

```bash
# List all tasks
task list

# Output:
# TASK-20260322-001  model-training     running    00:05:32
# TASK-20260322-002  data-processing    completed  00:12:45
# TASK-20260322-003  backup             failed     00:01:20

# Check specific task
task status TASK-20260322-001

# Output:
# Task: TASK-20260322-001
# Name: model-training
# Status: running
# Started: 2026-03-22 14:30:00
# Runtime: 00:05:32
# PID: 12345
```

### 3. Get Result

```bash
# View output
task output TASK-20260322-001

# Get final result (waits if still running)
task result TASK-20260322-001
```

### 4. Cleanup

```bash
# Kill running task
task kill TASK-20260322-001

# Remove completed task files
task cleanup TASK-20260322-001
```

## Implementation

### Setup (One-time)

```bash
mkdir -p ~/.codex/tasks ~/.codex/bin
```

The task manager script should be saved to `~/.codex/bin/task`.

## Workflow Example

```bash
# 1. Start a long-running task
task submit "python scripts/train.py --model large" --name "training"
# → Task submitted: TASK-20260322-001

# 2. Do other work...
# (edit files, run tests, etc.)

# 3. Check status after some time
task list
# → TASK-20260322-001  training  running  00:15:42

# 4. View progress
task output TASK-20260322-001

# 5. Wait for completion
task result TASK-20260322-001
```

## Integration with OpenCode

When using OpenCode with background tasks:

```bash
# Start task
task submit "long-running-command"

# Continue with other OpenCode work...
# OpenCode can use tools while task runs

# Later, check task status using bash tool
bash({"command": "task list"})

# Get result when ready
bash({"command": "task result TASK-xxx"})
```

This works because background tasks run independently while OpenCode continues executing tools in the foreground.
