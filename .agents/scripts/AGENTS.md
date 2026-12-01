# Scripts Reference

This file documents the 8 bash utility scripts in `.agents/scripts/`. These scripts provide agent workflow automation — session lifecycle, validation, gap detection, and audit logging. They are plain shell scripts (not OpenCode hooks) and are called by agents when relevant skills reference them.

## session-start.sh

**Purpose**: Prints branch name, recent commits, active sprint/milestone, bug count, code health stats, and recovers active session state at session start.

**Invocation**: `bash .agents/scripts/session-start.sh`

**When to Call**: At the beginning of every agent session, after the agent has loaded its context and before any implementation work begins.

**Input**: None (stdin ignored).

## session-stop.sh

**Purpose**: Logs recent commits and uncommitted changes to the session log, then archives and removes the active session state file.

**Invocation**: `bash .agents/scripts/session-stop.sh`

**When to Call**: At the end of every agent session, after all implementation work is complete and before the agent halts.

**Input**: None (stdin ignored).

## detect-gaps.sh

**Purpose**: Scans the project for undocumented code, prototypes without README files, core systems without architecture docs, and gameplay systems without design docs.

**Invocation**: `bash .agents/scripts/detect-gaps.sh`

**When to Call**: After making project changes (adding new scripts, prototypes, or systems) to check for missing documentation.

**Input**: None (stdin ignored).

## log-agent.sh

**Purpose**: Logs the agent name and invocation timestamp to the agent audit log file.

**Invocation**: `echo '{"agent_name":"..."}' | bash .agents/scripts/log-agent.sh`

**When to Call**: On every agent invocation, immediately after session start, to record which agent is working and when.

**Input**: JSON object with an `agent_name` field (string).

## pre-compact.sh

**Purpose**: Dumps active session state, list of modified files, WIP design docs, and a compaction event marker to the session log before context compaction.

**Invocation**: `bash .agents/scripts/pre-compact.sh`

**When to Call**: Before any context compaction operation, to preserve session state that would otherwise be lost.

**Input**: None (stdin ignored).

## validate-assets.sh

**Purpose**: Validates asset naming conventions and checks JSON data files for syntactic validity.

**Invocation**: `echo '{"tool_input":{"file_path":"..."}}' | bash .agents/scripts/validate-assets.sh`

**When to Call**: After any tool use that creates or modifies asset files (textures, audio, data JSON), to ensure they follow project conventions.

**Input**: JSON object with a `tool_input.file_path` field (string path to the asset file).

## validate-commit.sh

**Purpose**: Checks design doc sections are complete, validates JSON files, and flags hardcoded values and TODO/FIXME comments without an owner.

**Invocation**: `echo '{"tool_input":{"command":"git commit -m ..."}}' | bash .agents/scripts/validate-commit.sh`

**When to Call**: Before any `git commit` operation, to catch documentation gaps and code quality issues before they enter the commit history.

**Input**: JSON object with a `tool_input.command` field (string containing the full git commit command).

## validate-push.sh

**Purpose**: Warns when pushing to protected branches (main, master, develop) to prevent accidental direct pushes.

**Invocation**: `echo '{"tool_input":{"command":"git push origin main"}}' | bash .agents/scripts/validate-push.sh`

**When to Call**: Before any `git push` operation, to catch accidental pushes to protected branches.

**Input**: JSON object with a `tool_input.command` field (string containing the full git push command).
