# [SPEC] Game-studio agent scaffolding (.agents/)

## 1. Intent and Executive Summary

**Problem Statement.** The repo carries no game-studio workflow layer: no role definitions, no studio skill cards, no asset/commit/push validation scripts, no session logging. Every session re-establishes studio process ad hoc instead of stepping into a defined one. The studio roles must additionally be dispatchable without modifying the `.opencode/` checkout — a read-only deck mount in this repo — and without loading the main session's context with catalogs only studio work needs.

**Root Cause / Motivation.** The repo is bare (#1). The sibling review (2026-11-30) found the reviewed repo's `.agents/` tree — a TraftG/opencode-game-studio-inspired architecture (directors → leads → specialists; 37 studio skill cards: setup-engine, gate-check, perf-profile, playtest-report, sprint-plan, …; 8 validator/logger scripts: validate-assets, validate-commit, validate-push, session-start, session-stop, log-agent, pre-compact, detect-gaps) — and the developer ordered item 7 incorporated. A design refinement (2026-12-01) reshaped the incorporation under constraints the reviewed architecture does not carry: the main session must absorb only director-tier dispatches (its context window is the constraint); no agent may launch work it cannot see (invisible-dispatch registries are rejected); role cards are visible only to agents whose function matches them; and the registration surface is the repo root because the deck mount is not writable.

**Approach Chosen.** Adapt the reviewed scaffolding to this repo under `.agents/`; register a V2-native studio layer in the repo-root `opencode.jsonc`; register as OpenCode agents only the reviewed org's directors-and-leads tier (11 roles, per the source's own tier table) — every other role is carried as read-at-need guidance linked from its director's role file, never registered; carry the 37 studio skill cards with `studio-` prefixed IDs (auto-discovered by V2 from `.agents/skills/`), closed off for every non-director identity by a top-level `studio-*` skill deny and re-admitted per director by function-matched permission allowlists; adapt the validator/logger scripts standalone-callable; use resolvable relative markdown links for cross-references across role files, cards, rules, and the root AGENTS.md; respect the deck boundary — nothing under `.opencode/` is written.

**Alternatives Considered & Why Discarded.**
- *Carry the full reviewed roster verbatim including the non-Godot engine families* — discarded: `gamemaker-*` (7), `unity-*` (5), `ue-*` (4), and `unreal-specialist` (1) address engines this repo never uses; 17 of 56 reviewed role files are cut on the same ground the original inclusion ordered (the cut names engine families, not judgment cases).
- *Register every carried role and leave it visible everywhere* — discarded: every main session would absorb ~40 subagent descriptions plus 37 card descriptions; the developer's directive is directors-only visibility and a minimally loaded context window.
- *Register the specialist tier `hidden` with launch-by-ID dispatch* — discarded: it makes a launching agent choose work it cannot see; the developer rejected magic launch by ID explicitly, and `hidden` is global — it cannot distinguish the main session's catalog from a director's.
- *Copy the reviewed `opencode.jsonc` registration byte-for-byte* — discarded: its `agent` map, `prompt`, `temperature`/`top_p`/`options` overlays, per-agent `instructions`, and `deny` lists are V1-shaped; V2 documented behavior ignores the sampling overlays and its agent option set excludes per-agent instructions. The registration is adapted (parse- and link-checked), never copied.
- *Set `opencode/autoinvoke: false` on every carried card (zero-ambient disclosure, load by exact ID)* — discarded: cards invisible in every session remove catalog-driven discovery inside studio sessions and move selection onto hand-maintained ID references; per-agent permission scoping gives function-matched visibility without that maintenance tail.
- *Wire the studio validators as a second git-hook system beside the deck's hooks* — discarded: the deck's hook surface (`.opencode/hooks/`, pre-commit/pre-push per the session hook inventory) is a read-only consuming checkout here; a parallel hook wiring risks double-execution and unowned maintenance. Validators ship standalone-callable (studio cards invoke them at the workflow moment), no git-hooks redirection.
- *Write studio registration into the deck's opencode.jsonc (deck mount)* — discarded: deck-consumption boundary — the deck checkout is read-only; studio registrations live in the repo's own root config.

**Key Design Decisions.**
1. Roster cut rule (crisp): carried content is the reviewed 56-role set minus every non-Godot engine-specific family — `gamemaker-*`, `unity-*`, `ue-*`, `unreal-specialist` — leaving 39 role files (counted live 2026-12-01). The cut names engine families, not judgment cases. Tradeoff: no cross-engine portability — the carried roster's expertise all targets the one engine this repo uses, and future engine adoption does not inherit roles from this carry.
2. Directors-as-working-tier: the registered OpenCode agent set is the reviewed org's Tier-1 directors plus Tier-2 leads per its own tier table (WORKFLOW-GUIDE.md Appendix A) — exactly 11 roles — and no other role is registered. Specialist work arrives inside director sessions via function-matched cards and read-at-need specialist guidance. Tradeoff: minimal main-session context and zero invisible dispatch at the cost of the reviewed architecture's deeper subagent fan-out.
3. Progressive-disclosure wiring (crisp): card IDs carry a `studio-` prefix (renames only, content preserved); the registration's top-level `permissions` deny the `studio-*` skill resource, closing it for every identity — registered primaries included; each director's own `permissions` deny all skills then allow its function-matched set (studio cards plus only deck cards whose function matches the director) — agent rules append after global rules and the last match wins, so the directors' allows re-admit exactly their set; directors deny subagent launches; and the carried ruleset is read-at-need with them — no glob include injects it, and the only ambient instruction file is the three-block root AGENTS.md; role files and cards link the rules their work needs, on the same discipline as specialist guidance. Nothing is launched that the launching agent cannot see. Tradeoff: per-entry permission maintenance over catalog noise in every session, and studio rules apply only where a linkage leads to them — a session that never follows a linked path never sees the rules.
4. No model pinning: studio entries carry no `model` field — every role inherits the session's selected model. The main model's vision + coding + tasking profile makes per-role small models a regression here; the reviewed pattern's per-agent sampling lattice has no V2 effect anyway.
5. Markdown linking: cross-references in role files, cards, rules, and the root AGENTS.md are resolvable relative markdown links — machine-checkable, not prose mentions. Tradeoff: link-rot is retired by link checks instead of tolerated as prose drift.
6. Coexistence rule: this repo's deck (`.opencode/`) remains authoritative for floor-level agent function (hooks, floor, skills); the studio layer is repo-local content registered via the repo-root opencode.jsonc. Studio validators never replace deck hooks. Tradeoff: no automatic git-moment studio validation — validators run only when a studio workflow invokes them, so a commit that skips the workflow skips the check.
7. Skill cards are adapted, not copied blind: repo-specific references (paths, engine version, studio names) generalize to this repo. The card *set* is carried; card *content* targets this repo. Tradeoff: content divergence from the reviewed originals — upstream card improvements do not flow in automatically; the divergence is the price of cards whose references actually resolve here.

**User Intent / Original Prompt.**

All 2026-11-30, prior session, verbatim:
- "review sibling repo `catacomb-paws` for godot tooling for use by the agent for development work. discuss."
- "add specs to incorporate items 1, 2, 3, 4, 5, 7, and 8 [group/split as appropriate]" — item 7 per the review's inventory: "Studio scaffolding (.agents/) — TraftG-style game-studio org: 54 subagents, 36 skill cards (setup-engine.md, perf-profile.md, playtest-report.md, gate-check.md…), and hook scripts (validate-assets.sh, validate-commit.sh, validate-push.sh) — engine-adjacent workflow tooling, not Godot-specific". (The inventory's 36 stands as quoted; the live count is 37.)

All 2026-12-01, this session, verbatim:
- "this repo needs to use 'game-studio' custom agents in addition to the .opencode/ sub-repo which can't be altered. the root repo can have an opencode jsonc file add if that will fix the need to include the agent files."
- "no pinning. the main model supports both vision and coding and tasking"
- "assume the file will exist or that the spec should have an SC to create it if missing."
- "excluding the other engines is correct. all non-Godot engine families out."
- "is this spec'ed setup proper for progressive disclosure? I'm not wanting to overload the main session with long lists of skills that should only be visible to a sub-agent being tasked"
- "the agent will need a way to know which agents are available that have access to the skills"
- "directors only visible. we do not want to overload the context window."
- "main agent => directors only / directors => need access to skill cards that match their function at the very least"
- "I do not want magic launch by id"
- "the directors should have the perms adjusted in their own config to be able to use the needed skill cards"
- "use proper markdown linking in the agent/skill cards and configurations. revise spec based on this so I can review it via github issues"

## 2. Not Included

- The non-Godot engine families of the reviewed roster: 7 `gamemaker-*`, 5 `unity-*`, 4 `ue-*` role files and `unreal-specialist` — engine mismatch (17 of 56).
- Registration of any role file below the director/function-lead tier as an OpenCode agent — specialist depth ships as read-at-need guidance, not as registered subagents.
- The reviewed tree's top-level `change_model.sh` (a per-agent-model batch rewriter) — dead under the no-model-pinning decision; not carried.
- Any modification under `.opencode/` (deck read-only in this consuming checkout).
- Model/provider pinning or per-agent sampling in the studio registration — sessions' own model applies.
- CI pipelines — none exist; studio validators run at the workflow moment, not in CI.
- Changes to the founding record or the deck itself.

## 3. Requirements

- **R-1.** The `.agents/` tree SHALL exist with agents/ (39 adapted role files), skills/ (37 adapted cards, each directory ID prefixed `studio-`), rules/, scripts/ (the 8 adapted validator/logger scripts), and the adapted log/doc structure: `.agents/session-log/` (the loggers' read/write store) and `.agents/docs/` (the carried documentation set).
- **R-2.** The repo-root `opencode.jsonc` SHALL register the studio layer in native V2 shape: (a) exactly the 11 working-tier roster entries — art-director, audio-director, creative-director, game-designer, lead-programmer, localization-lead, narrative-director, producer, qa-lead, release-manager, technical-director — each with `description` whose first sentence states its function domain and which lists its function-matched `studio-` card IDs, `mode: subagent`, `system` referencing its carried role file via a `{file:}` reference, a `permissions` array of `{action,resource,effect}` rules — skill-deny-all then function-matched allows plus subagent-deny-all — and no `model` field, no sampling fields, no other V1-era fields; (b) an `instructions` array whose sole entry is the `./AGENTS.md` pointer — the carried ruleset is read-at-need per KD-3, never glob-injected; (c) a top-level `permissions` entry whose `studio-*` skill deny closes studio-card visibility for every non-director identity, registered primaries included.
- **R-3.** The validator scripts (`validate-assets.sh`, `validate-commit.sh`, `validate-push.sh`) and session loggers (`session-start.sh`, `session-stop.sh`, `log-agent.sh`, `pre-compact.sh`, `detect-gaps.sh`) SHALL be adapted and callable standalone, each exiting non-fatally with informative output on an empty/quiet state.
- **R-4.** The studio skill cards SHALL be carried into `.agents/skills/` with `studio-` prefixed directory IDs and repo-specific references generalized from the sibling repo to this repo.
- **R-5.** The studio scaffolding SHALL NOT modify anything under `.opencode/` (deck read-only boundary); studio registrations live in the repo-root opencode.jsonc only.
- **R-6.** Every carried role file BELOW the working tier (28 specialist files) SHALL be reachable — markdown-linked from at least one registered role file or carried card, and never only from another specialist file; every carried rules file SHALL be reachable under the same linking discipline; every registered director role file SHALL markdown-link specialist guidance for its work; the root `AGENTS.md` SHALL exist (created if missing) and SHALL consist of exactly three blocks — the deck-floor pointer, links to the studio layer surfaces, and project build/test command pointers — with no additional sections; cross-references across registered role files, cards, rules, and the root AGENTS.md SHALL be resolvable relative markdown links.

## 4. Success criteria

| ID | Criterion | Class | Instrument |
|---|---|---|---|
| SC-1 | `.agents/` structure present per R-1: 39 adapted files under agents/, 37 `studio-`-prefixed card directories under skills/, rules/ and scripts/ populated, `.agents/session-log/` and `.agents/docs/` present | structural | glob the tree; count agents/*.md against 39; count skills/ card directories against 37; verify every card directory ID carries the `studio-` prefix; verify rules/ and scripts/ non-empty; assert both log/doc directories exist |
| SC-2 | The registration matches R-2's shape, in V2 rule form: opencode.jsonc parses jsonc-valid; the studio agent map contains exactly the 11 enumerated IDs; every studio entry's `system` `{file:}` reference resolves to an existing file; the registration's top-level `permissions` carries the `studio-*` skill deny; the `instructions` array contains exactly the `./AGENTS.md` pointer and no other entry, and that pointer's target resolves; every studio entry's `permissions` is an array of `{action,resource,effect}` rules carrying a skill deny-all, ≥1 function-matched allow, and a subagent deny-all; each entry's `description` opens with a non-empty domain sentence, lists ≥1 `studio-` card ID, and covers every allow-listed `studio-` ID; zero `model`, `temperature`, `top_p`, `options`, `prompt`, `permission`, `tools`, `deny`, `disable`, `maxSteps`, or per-agent `instructions` keys inside studio entries | structural | parse the jsonc; list and compare agent IDs; resolve every referenced path; assert the top-level permissions carry the `studio-*` deny; parse the instructions array — exactly one entry, the pointer, target resolved; assert each `permissions` value is a rule-object array and extract its deny-all/allow/subagent rules; parse each description's first sentence and `studio-` references and cross-check against the allow list; grep entries for the prohibited-key set |
| SC-3 | Each adapted validator/logger executes on an empty/quiet state without unhandled failure | behavioral | run each of the 8 scripts once; observe exit status and output |
| SC-4 | Roster cut enforced: no file or directory NAME under `.agents/` matches the excluded family patterns (`gamemaker-*`, `unity-*`, `ue-*`, `unreal`), and the registration carries zero excluded-family IDs | structural | enumerate every path name under `.agents/` and match against the four family patterns — zero matches (legitimate content references inside adapted cards are out of scope here); compare the registration's studio agent IDs against R-2's 11-name list |
| SC-5 | No writes under `.opencode/` attributable to this work — working tree and committed changes alike | behavioral | git status confined to `.agents/`, repo-root config, and root AGENTS.md; and the working branch's diff against its base contains no `.opencode/` paths — `.opencode/` clean across both |
| SC-6 | The root AGENTS.md exists; its content is exactly the three mandated blocks — deck-floor pointer, studio-layer links, build/test command pointers — with no additional sections; its cross-references resolve | structural | assert file existence post-run; extract its headings, links, and command lines and compare against the three-block inventory; resolve each link target |
| SC-7 | No `studio-*` card is accessible to any non-director identity: under the runtime-composed configuration, build (the primary) and every non-director subagent identity resolve every `studio-` card ID to deny, and the resolved advertised set names no `studio-` card | behavioral | engine-resolution instrument — the consuming repo runs no opencode model-session tests (developer direction 2026-12-01): compose the branch tip with the deck mount at its production SHA, run the permission engine's own resolution output (`opencode debug agents`), and resolve each identity's effective per-card effect by last-match over its resolved rule list; observe build and one non-director subagent identity (`general`) each resolve all 37 `studio-` IDs to deny with zero allows, and no `studio-` card in the resolved advertised rules |
| SC-8 | Director card scoping holds at resolution: for each registered director, every allow-listed `studio-` card resolves to allow, every non-allowed `studio-` card resolves to deny, and the fixed negative deck card (`email-management` — a deck governance card no director allowlist admits) resolves to deny | behavioral | engine-resolution instrument (developer direction 2026-12-01, no model-session probes): resolve each registered director's effective per-card effect by last-match over its resolved rule list (`opencode debug agents`); the observed resolved map equals the entry's allow map exactly |
| SC-9 | Specialist rules and guidance reachability and content generalization: every specialist role file resolves from at least one markdown link in a registered role file or carried card (never only from another specialist file); every carried rules file is covered by the same source restriction; every registered director role file links at least one specialist file; every markdown link across `.agents/` and the root AGENTS.md resolves to an existing file; and zero sibling-repo literals survive in adapted content — the substring forms `catacomb-paws` and `my-game` (slash optional), prose mentions included | structural | extract all relative links with their source files; build the source-restricted target map; assert zero dead links; assert the specialist file set and the rules file set are each covered by links from registered role files and cards only; assert ≥1 specialist link per registered director role file; grep `.agents/**` and the root AGENTS.md for the substring literals `catacomb-paws` and `my-game` — zero matches |
| SC-10 | Downward dispatch is closed at resolution: every registered director's `subagent` permission resolves to deny-all | behavioral | engine-resolution instrument (developer direction 2026-12-01, no model-session probes): from `opencode debug agents`, observe each registered director's resolved `subagent` rules carrying the `*:deny` deny-all |

## 5. Dependencies

| Reference | Relationship | Status |
|---|---|---|
| Review of `catacomb-paws/.agents/` | pattern + content source — 39 carried role files split 11 working-tier / 28 specialist (56 counted live 2026-11-30 and 2026-12-01; the 17-role cut per the non-Godot engine-family filter (KD-1), the 11/28 split per the source's tier table (KD-2)), 37 skill cards (counted live 2026-11-30 and 2026-12-01), 8 validator/logger scripts | satisfied (listed + read live; counts verified 2026-12-01) |
| Reviewed opencode.jsonc registration | registration pattern — read as V1-shaped (agent map, `prompt` file refs, sampling overlays, per-agent instructions, deny lists); registration here adapts it | satisfied (read live 2026-11-30; V1 field set confirmed 2026-12-01) |
| OpenCode V2 behavior docs (agents, skills, permissions, instructions, config) | load-bearing mechanics: config `agents`/`instructions`/`permissions` surfaces; `.agents/skills` auto-discovery; `{file:}` system references; skill deny hides from the model and is per-agent; agent catalog pruning is global-only; subagent permissions gate launches; instructions combine across config documents | satisfied (fetched and read live 2026-12-01) |
| Deck (`.opencode/`) | boundary only — no dependency on deck content; deck remains authoritative for floor functions | satisfied (read-only; boundary recorded) |
| #2 (dev environment) | the setup-engine/gate-check cards reference the environment's surfaces (binary path, launcher, gdmcp) — sequencing at adaptation time, not a blocker of R-1..R-6 | pending (not blocking) |

## 6. Traceability

| Requirement | Success criteria |
|---|---|
| R-1 | SC-1 |
| R-2 | SC-2, SC-4, SC-7, SC-8, SC-10 |
| R-3 | SC-3 |
| R-4 | SC-1 (prefixed card set), SC-9 (card links resolve) |
| R-5 | SC-5 |
| R-6 | SC-6, SC-9 |

## 7. Documentation Sources

| Source | Type | Location | Verification |
|---|---|---|---|
| Reviewed `.agents/` tree | pattern + content source | `catacomb-paws/.agents/` (agents/, skills/, rules/, scripts/, hooks/, docs/) | `ls`/count live 2026-12-01 (56 role files: 7 gamemaker-, 5 unity-, 4 ue-, 1 unreal; 37 skill cards; 8 scripts; rules/ populated) |
| Reviewed tier taxonomy | working-tier source | `catacomb-paws/.agents/docs/WORKFLOW-GUIDE.md` Appendix A tier table (Tier 1 directors, Tier 2 leads incl. game-designer) — the registered 11-role set's ground | read live 2026-12-01 (tier table grepped; game-designer's Tier-2 routing verified) |
| Reviewed README studio claim | framing source | `catacomb-paws/README.md` §AI Agent Architecture | read live 2026-11-30 ("54 coordinated subagents across a 3-tier hierarchy … inspired by TraftG/opencode-game-studio") |
| Registration pattern | spec source | `catacomb-paws/opencode.jsonc` (V1-shaped: `agent` map, `prompt`/`{file:}` refs, `temperature`/`top_p`/`options`, per-agent `instructions`, `deny` lists, `permission` map) | read live 2026-12-01 |
| OpenCode V2 agents guide | mechanics source | https://opencode.ai/docs/agents/ | fetched live 2026-11-30 and 2026-12-01 (locations, V2 option set, `hidden` global semantics, subagent permission semantics, merging) |
| OpenCode V2 skills guide | mechanics source | https://opencode.ai/docs/skills/ | fetched live 2026-12-01 (discovery incl. the `.agents/skills` project-compatibility source, card loading, skill permission effects — deny hides from the model and rejects loading — and their per-agent placement) |
| OpenCode V2 permissions guide | mechanics source | https://opencode.ai/docs/permissions/ | fetched live 2026-12-01 (rule ordering, last-match-wins, per-agent append, default allow base policy, `subagent`/`skill` actions) |
| OpenCode V2 instructions + migration guides | mechanics source | https://opencode.ai/docs/instructions/ , https://opencode.ai/docs/migrate-v1/ | fetched live 2026-11-30 and 2026-12-01 (instructions combine across config documents; V1→V2 field mapping) |
| Active `{file:}` template usage | behavior evidence | this repo's `.opencode/opencode.jsonc` (`agents.build`/`agents.plan` `system` refs) | read live 2026-12-01 (in-repo proof of file-referenced system prompts under V2) |
| Validator scripts | adapted-script source | `catacomb-paws/.agents/scripts/` (8 shell scripts) | listed live 2026-12-01 |
| Hook inventory | boundary evidence | this repo's session-init hook inventory (`.opencode/hooks/` pre-commit/pre-push) | session-init output, 2026-11-30 |
| Repo root state | fact claim | this repo's root | `ls` live 2026-12-01 (no `opencode.jsonc`, no `AGENTS.md`) |

## 8. Cost Frame

- SC-1/SC-2/SC-4: tree + parse + link + key checks — minutes; skipping them leaves a scaffolding whose registration points at missing files or carries engine-mismatched roles (every dispatch targeting it fails on first use).
- SC-3: one run per script (8 scripts) — minutes; skipping it ships process tools never proven runnable — discovered broken only at the stress moment that needs them (the runbook principle: exact commands, verified).
- SC-5: git status — seconds; skipping it risks deck-integrity violation (the deck-consumption boundary's one hard line).
- SC-6/SC-9: link extraction + resolution — minutes; skipping them ships markdown linking that looks right in prose but fails on first click, the exact defect the linking requirement exists to retire.
- SC-7/SC-8/SC-10: per-primary, per-director, and one non-director identity load-attempt probes plus one launch attempt — minutes each; skipping them ships unverified catalog composition — the context-overload defect the refinement exists to prevent would surface only inside a real session after the fact, and a silent downward-dispatch leak would contradict the no-invisible-dispatch decision.

## 9. Edge Cases

| Condition | Expected behavior | Resolution |
|---|---|---|
| A studio card references sibling-repo paths | adaptation generalizes the reference to this repo's surface at carry time; SC-9's link and content-literal checks catch them as links or as prose | R-4 |
| opencode.jsonc schema drift vs the reviewed file | registration is validated at parse + link + key level (SC-2), never byte-copied; V1 surfaces are adapted to the V2 shape, not normalized in place | R-2 |
| A validator needs staged content that doesn't exist yet | validators exit non-fatally on empty state (runnable, informative — the pre-compact/detect-gaps pattern) | R-3 |
| A future studio card is added | the `studio-` prefix plus the top-level `studio-*` deny keep it out of every non-director session automatically; director allowlists gain it only via revision | KD-3, SC-7 |
| A future specialist or rules file is added | R-6's reachability check holds: unlinked specialist or rules files fail SC-9 | R-6, SC-9 |
| A director's function legitimately needs a deck card | the function-matching license admits it as an exception allow in that director's entry; the admitted set stays visible in SC-8's probe comparison | R-2(a) |
| A later need for subagent dispatch below the working tier | out of this design's scope by the no-invisible-dispatch decision; it requires a spec revision, not an implementation-time choice | KD-2, Not Included |
| A future card wants engine-mismatched scope | the cut rule (non-Godot engine families out) is the filter; the card set is engine-adjacent and stays | R-4 |

## 10. Completion gate

Every success criterion (SC-1 … SC-10) passes before the deliverable is complete; partial implementation is not permitted.

🤖 Co-authored with AI: OpenCode (huggingface/zai-org/GLM-5.3-Flash)
