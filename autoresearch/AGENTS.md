# Agent Guidelines for autoresearch

Guidelines for AI coding agents working in this repository.

## CRITICAL: Background Task Rule

**ALL long-running operations MUST use the background-task-manager skill.**

### When to Use Background Tasks
- **MUST**: Any command taking >30 seconds
- **MUST**: File searches in large directories (>10k files)
- **MUST**: Network downloads/uploads
- **MUST**: Model training/inference
- **MUST**: Bulk data processing
- **MUST**: Git operations on large repos

### How to Use

```bash
# 1. Submit task to background
task submit "python train_model.py --epochs 100" --name "training"
# → Task ID: TASK-20260322-001

# 2. Continue with other work immediately
# (Don't wait - do other tasks)

# 3. Check status periodically
task list
task status TASK-20260322-001

# 4. Get results when done
task output TASK-20260322-001
task result TASK-20260322-001
```

### Progress Monitoring Rule

**MUST check background task progress every 10 seconds**

When running long tasks (downloads, training, etc.):
1. Check status every 10 seconds
2. Report progress to user
3. Watch for errors or hangs
4. If stuck for >2 min, investigate

```bash
# Monitor loop example
while true; do
    task status TASK-xxx
    task output TASK-xxx 20
    sleep 10
done
```

### Optimization Rule

If a background task takes too long (>5 min), **OPTIMIZE**:

1. **First attempt**: Basic implementation (run in background)
2. **If slow**: Check if you're searching too broadly
   - Use `grep` instead of reading whole files
   - Use `find -name` patterns instead of listing all
   - Use parallel processing where possible
3. **If still slow**: Consider alternative approaches
   - Cache results
   - Use indexes
   - Split into smaller batches

## CRITICAL: Download and Mirror Rule

**ALL downloads MUST use background tasks AND mirrors when available.**

### Mandatory Background Downloads
- **npm install** (global packages)
- **pip install** (large packages)
- **git clone** (large repos)
- **huggingface-cli download**
- **docker pull**
- **wget/curl** large files

```bash
# BAD - blocks terminal
npm install -g @anthropic-ai/claude-code

# GOOD - background with status check
task submit 'npm install -g @anthropic-ai/claude-code' --name "install-claude"
task status TASK-xxx  # Check every 10 seconds
```

### Mandatory Mirror Usage
**If download is slow (>30s), USE MIRRORS:**

| Tool | Mirror/Proxy |
|------|-------------|
| **npm** | `registry.npmmirror.com` or `--registry` |
| **pip** | `-i https://pypi.tuna.tsinghua.edu.cn/simple` |
| **huggingface** | `export HF_ENDPOINT=https://hf-mirror.com` |
| **git** | `--depth 1` (shallow clone) |
| **apt** | `mirrors.tuna.tsinghua.edu.cn` |

```bash
# Examples
npm install --registry=https://registry.npmmirror.com
pip install -i https://pypi.tuna.tsinghua.edu.cn/simple
git clone --depth 1 https://github.com/...
HF_ENDPOINT=https://hf-mirror.com huggingface-cli download
```

### Workflow
1. Start download in background
2. If slow after 30s → **cancel and use mirror**
3. Report mirror usage to user
4. Never wait for downloads

## Quick Commands

### Testing
```bash
# Run all tests
pytest

# Run single test
pytest tests/test_file.py::test_function -v

# Run with coverage
pytest --cov=src --cov-report=term-missing
```

### Lint & Format
```bash
# Ruff (already configured)
ruff check --fix .
ruff format .

# Type check
pyright
```

## Code Style

### Python
- **Formatter**: ruff format (Black style)
- **Line length**: 88 chars
- **Python**: 3.10+
- **Types**: Required on all functions

### Imports
```python
# 1. stdlib
import os
from pathlib import Path
from typing import Optional, Dict, Any

# 2. third-party
import requests

# 3. local
from .utils import helper
```

### Naming
- `snake_case` for functions/vars
- `PascalCase` for classes
- `_private` for internal

### Error Handling
```python
def load_config(path: str) -> dict:
    try:
        with open(path) as f:
            return json.load(f)
    except FileNotFoundError:
        raise ConfigError(f"Missing: {path}")
    except json.JSONDecodeError as e:
        raise ConfigError(f"Invalid JSON: {e}") from e
```

## Project Context

### Cluster Environment
- `opencode` runs on `login002`
- Global skills live in `~/.codex/skills/`
- Project code may run on shared workspace

### Key Patterns
- Use `pathlib.Path` for files
- Prefer `subprocess.run(capture_output=True)` over os.system
- Log with `logging` not print
- Always check host compatibility for binaries

## Subagent/Wrapper Code

When writing agent runners:

```python
import subprocess
from pathlib import Path

def run_subagent(prompt: str, task_id: str) -> str:
    """Run opencode subagent on compatible host."""
    # Verify host before execution
    result = subprocess.run(
        ["hostname"],
        capture_output=True,
        text=True,
        check=True
    )
    if "login002" not in result.stdout:
        raise RuntimeError("Must run on login002")
    
    # Execute task
    cmd = ["opencode", "--task", task_id, "--prompt", prompt]
    result = subprocess.run(cmd, capture_output=True, text=True)
    return result.stdout
```

## Skill Development

Skills go in `~/.codex/skills/<skill-name>/SKILL.md`:

```markdown
---
name: skill-name
description: What this skill does
---

# Skill Title

## When to Use
- Use when X happens
- Don't use when Y

## Pattern
1. Step one
2. Step two
```

## Git

```bash
# Pre-commit
ruff check --fix . && ruff format . && pytest

# Commit style:
# feat: add feature
# fix: bug fix
# docs: documentation
# refactor: code change
```

## Best Practices

1. Test on `login002` for opencode compatibility
2. Keep skills global, runners in project
3. Small focused functions
4. Docstrings for public APIs
5. Type hints everywhere
