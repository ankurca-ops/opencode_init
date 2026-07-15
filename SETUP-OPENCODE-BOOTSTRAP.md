# OpenCode New Project Bootstrap

This setup gives you a reusable command to scaffold required OpenCode files in any new folder.

## Files Added

- `scripts/new-oc-project.ps1` - creates starter OpenCode files in a target directory
- `scripts/install-new-oc-project.ps1` - installs a global `new-oc-project` PowerShell function

## One-Time Install

From this repository root, run:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\install-new-oc-project.ps1
```

Then reload shell:

```powershell
. $PROFILE
```

## Usage

Create required files in current folder:

```powershell
new-oc-project
```

Create required files in a new folder:

```powershell
new-oc-project "C:\path\to\MyNewProject"
```

Include eval starter folder:

```powershell
new-oc-project "C:\path\to\MyNewProject" -WithEvals
```

Overwrite existing starter files:

```powershell
new-oc-project "C:\path\to\MyNewProject" -Force
```

## What Gets Scaffolded

- `AGENTS.md`
- `opencode.jsonc`
- `.opencode/context/navigation.md`
- `.opencode/context/core/standards/*.md`
- `.opencode/context/core/workflows/*.md`
- `.opencode/commands/new-project-checklist.md`
- Optional: `evals/agents/opencoder/tests/navigation.md` (with `-WithEvals`)

## Plugin Requirements

No additional plugin is required.

Optional (nice-to-have):
- VS Code Project Templates extension
- Cookiecutter/Copier templating tools
