#requires -version 5.1
param(
  [Parameter(Position = 0)]
  [string]$Path = ".",

  [switch]$Force,
  [switch]$WithEvals
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

function Write-StarterFile {
  param(
    [Parameter(Mandatory = $true)][string]$Root,
    [Parameter(Mandatory = $true)][string]$RelativePath,
    [Parameter(Mandatory = $true)][string]$Content,
    [switch]$ForceWrite
  )

  $targetPath = Join-Path -Path $Root -ChildPath $RelativePath
  $parent = Split-Path -Path $targetPath -Parent
  if (-not (Test-Path -LiteralPath $parent)) {
    New-Item -ItemType Directory -Path $parent -Force | Out-Null
  }

  if ((Test-Path -LiteralPath $targetPath) -and (-not $ForceWrite)) {
    return [PSCustomObject]@{ Path = $RelativePath; Status = "skipped" }
  }

  Set-Content -LiteralPath $targetPath -Value $Content -Encoding UTF8
  return [PSCustomObject]@{ Path = $RelativePath; Status = "created" }
}

$resolvedPath = $null
if ($Path -ne ".") {
  $resolvedPath = Resolve-Path -LiteralPath $Path -ErrorAction SilentlyContinue
}
$resolvedRoot = if ($Path -eq ".") { (Get-Location).Path } elseif ($resolvedPath) { $resolvedPath.Path } else { $null }
if (-not $resolvedRoot) {
  New-Item -ItemType Directory -Path $Path -Force | Out-Null
  $resolvedRoot = (Resolve-Path -LiteralPath $Path).Path
}

$starterFiles = @{
  "AGENTS.md" = @'
# Project Agent Guide

This project uses OpenCode with project-local standards.

## Workflow
1. Analyze request and propose a short plan.
2. Request approval before execution commands that modify files or run shell commands.
3. Load relevant context files under `.opencode/context/` before code/docs/tests changes.
4. Validate changes and summarize clearly.

## Context Files
- Code: `.opencode/context/core/standards/code-quality.md`
- Docs: `.opencode/context/core/standards/documentation.md`
- Tests: `.opencode/context/core/standards/test-coverage.md`
- Review: `.opencode/context/core/workflows/code-review.md`
- Delegation: `.opencode/context/core/workflows/task-delegation-basics.md`

## Notes
- Keep changes minimal and targeted.
- Stop on failed validation and report first.
'@

  "opencode.jsonc" = @'
{
  "$schema": "https://opencode.ai/config.json",
  "model": "azure/gpt-5.3-codex",
  "small_model": "azure/gpt-5-mini",
  "default_agent": "OpenCoder",
  "instructions": [
    "AGENTS.md",
    ".opencode/context/navigation.md"
  ],
  "permission": {
    "bash": "ask",
    "edit": "ask"
  },
  "command": {
    "bootstrap": {
      "description": "Review project standards and scaffold missing OpenCode files",
      "template": "Read @AGENTS.md and @.opencode/context/navigation.md, then create any missing OpenCode starter files for this project."
    }
  }
}
'@

  ".opencode/context/navigation.md" = @'
# OpenCode Context Navigation

## Core Standards
- `.opencode/context/core/standards/code-quality.md`
- `.opencode/context/core/standards/documentation.md`
- `.opencode/context/core/standards/test-coverage.md`

## Core Workflows
- `.opencode/context/core/workflows/code-review.md`
- `.opencode/context/core/workflows/task-delegation-basics.md`
'@

  ".opencode/context/core/standards/code-quality.md" = @'
# Code Quality Standard

- Prefer small, focused changes.
- Keep naming clear and consistent.
- Avoid dead code and broad refactors unless requested.
- Validate with available lint/build/test commands when applicable.
'@

  ".opencode/context/core/standards/documentation.md" = @'
# Documentation Standard

- Keep docs concise and actionable.
- Include purpose, usage, and examples when helpful.
- Update docs when behavior or commands change.
'@

  ".opencode/context/core/standards/test-coverage.md" = @'
# Test Coverage Standard

- Add tests for new behavior and edge cases where practical.
- Prefer deterministic tests.
- Stop on failures, report findings, then request approval before fixing.
'@

  ".opencode/context/core/workflows/code-review.md" = @'
# Code Review Workflow

Checklist:
- Correctness
- Security and secrets handling
- Readability and maintainability
- Test/validation impact
- Backward compatibility (if relevant)
'@

  ".opencode/context/core/workflows/task-delegation-basics.md" = @'
# Task Delegation Basics

Delegate when task scope is large, multi-step, or specialized.

Template:
1. State objective and success criteria.
2. Provide required context files to load.
3. List constraints and expected output format.
4. Require validation evidence before completion.
'@

  ".opencode/commands/new-project-checklist.md" = @'
---
description: New project setup checklist
agent: OpenAgent
---

Run the new project checklist:
1. Confirm `opencode.jsonc` exists.
2. Confirm context files exist under `.opencode/context/`.
3. Confirm `AGENTS.md` exists.
4. Recommend missing items and create them only after approval.
'@
}

if ($WithEvals) {
  $starterFiles["evals/agents/opencoder/tests/navigation.md"] = @'
# OpenCoder Eval Starter

This is a starter location for agent eval tests.

Suggested categories:
- planning
- context-loading
- implementation
- delegation
- error-handling
- completion
'@
}

$results = New-Object System.Collections.Generic.List[object]
foreach ($entry in $starterFiles.GetEnumerator()) {
  $result = Write-StarterFile -Root $resolvedRoot -RelativePath $entry.Key -Content $entry.Value -ForceWrite:$Force
  $results.Add($result)
}

$created = @($results | Where-Object { $_.Status -eq "created" })
$skipped = @($results | Where-Object { $_.Status -eq "skipped" })

"OpenCode bootstrap complete: $resolvedRoot"
"Created: $($created.Count) | Skipped: $($skipped.Count)"
if ($created.Count -gt 0) {
  "Created files:"
  $created | ForEach-Object { "- $($_.Path)" }
}
if ($skipped.Count -gt 0) {
  "Skipped existing files (use -Force to overwrite):"
  $skipped | ForEach-Object { "- $($_.Path)" }
}
