# [SPEC] Project identity and language-content governance — the Modern Mohegan numbers maze (`mukunum-akisuwok-mayuk`)

## 1. Intent and Executive Summary

**Problem Statement.** The new game repo exists (created bare, private, under
Brothertown-Language) with its identity and language rules established across a
session-wide discussion — but none of it is recorded durably in the repo. Without the
record, the next session that touches the repo re-derives (or mis-derives) the title,
the language derivation, the source-canonicity boundary, and the consultation items.

**Root Cause / Motivation.** The identity decisions emerged from live dictionary
arbitration in this session (the Modern Mohegan Dictionary, born-digital 2006 edition),
including a discovered contamination boundary (the dictionary's grammar section carries
improperly-included Wampanoag material per the developer's finding) and a deverbal
nominalization rule sussed from 30+ attested members. The repo must carry these facts as
its founding record before content work starts.

**Approach Chosen.** File this spec in the new repo's issue store (remote tracker
first), recording: fixed identity (name/slug/owner/tagline metadata), the title and its
grammatical derivation, the single coinage with its rule citation, the source-canonicity
and extraction rules, the tribal-property constraint, and the enumerated
custodian-consultation register.

**Alternatives Considered & Why Discarded.**
- *Recording in the README only* — identity facts belong in the issue store where the
  pipeline and audit trail live; README stays a human landing page.
- *Separate specs per topic (identity / language / contamination)* — the developer
  ordered one founding record of the discussions ("file the first spec representing all
  of these discussions"); the contamination record proper remains a separate artifact
  for the dictionary repo (out of this spec's scope, named as a dependency).
- *Naming the repo `Akisuwok` alone* — developer rejected: too broad in scope,
  category-name rather than app-name.

**Key Design Decisions.**
1. The title is the three-word attested-shape sentence `Mukunumsh Akisuwôkansh Máyuk`
   ("Gather the counts on the road!") — verb + inanimate object + locative — chosen for
   mechanic-place fusion; each piece's attestation status is recorded explicitly.
2. Exactly one coinage underlies the whole identity system: `akisuwôk` (and its plural
   `akisuwôkansh`), derived by the sussed deverbal `-wôk` rule (`micu-`→`micuwôk`
   u-join precedent; consonant-final epenthesis `kipunum-`→`kipunumuwôk`; locative
   `-wôkanuk`; plural `-wôkansh`). All other pieces (`mukunumsh`, `máyuk`, `náyuwáyu-`,
   `tátupi`, `cahs-`) are dictionary-attested surface forms.
3. The coinage remains **certification-pending** until the language
   custodian/community ruling; the repo does not treat it as settled canon before that
   verdict (the near-homophone `akitu­su-` "he reads" is flagged into the same ruling).
4. Source-canonicity: game language content derives **only** from the Modern Mohegan
   Dictionary's entry sections (Mohegan→English pp. 56–121; Word Finder pp. 122–152)
   per the developer's contamination finding locating Wampanoag-included material in the
   grammar section (pp. 11–55, incl. the Numbers material at pp. 54–55). Born-digital
   extraction is the default; OCR only for genuinely scanned sources, marked lossy.
5. Tribal-property constraint: the 2006 dictionary front matter marks the dictionary as
   property of the Mohegan Tribe; shipping Mohegan content (audio/words) rides the
   permission thread — it is a gating dependency for release work, recorded here.

**User Intent / Original Prompt.** (all 2026-11-30, this session, verbatim)
- "brainstorm for a new repo for a modern mohegan numbers maze. it needs to be based on
  this repo, but not be a fork. the details for the aws voicing is available in
  ../mohiks-audio-lessons-generator but it will need adjustment to use the correct
  stress rhythm and correct /IPA/ values, it should be assumed the audio lessons
  generator repo is not 100% correct for both."
- "check the modern mohegan dictionary for words"
- "why are you using OCR for a digital first doc?"
- "there are two sets of numerals in the material, one is not modern mohegan but is
  instead improperly included wampanoag."
- "the dictionary contains two parts, a grammar and the actual dictionary entries. the
  grammar section contains the wampanoag contanimation."
- "does the modern mohegan dictionary contain terms suitable for indicating something
  like 'numbers maze' or 'numbers journey' or 'numbers ???'…"
- "let's look at using akisu- stem in combination with máy for read/path/way"
- "so we could use náyuwáyu + mukunum- + Akisuwôk?" / "or from two of the three" /
  "look deeper at item a"
- "why this single word? it is rather broad in scope and implies any and all other
  count related possible learning apps?"
- "máy is short can it be combined correctly with Mukunum-Akisuwok?"
- "I like the 3 word form. the slug needs to be lowercased. create the repo. assign
  full rights to the new repo that match snea-phonetics and algonquian-library"
- "owner: Brothertown-Language"
- "the repo needs to be public"
- "the tagline also needs to be included for the appropriate repo metadata"
- "then file the first spec representing all of these discussions to record it in the
  repo."

## 2. Not Included

- The contamination record proper (sibling AGENTS.md beside the dictionary sources) —
  separate spec, dictionary-repo ownership per the developer's ruling — named as a
  dependency, not built here.
- Implementation of the game (engine port, audio pipeline, dice/maze content) — later
  specs stage work from this record.
- The custodian ruling itself — the record enumerates the consultation items; the
  ruling is the community's.
- AWS/Polly pipeline adjustments of the mohiks-audio-lessons-generator — separate repo.

## 3. Requirements

- **R-1.** The repo identity SHALL be: full name `Brothertown-Language/mukunum-akisuwok-mayuk`;
  visibility **public** (developer order 2026-11-30 — deliberately deviating from the
  private template repos); collaborator rights replicated from the same two templates
  (michael-conrad: admin, TaikutsuBosatsu: admin, Bedoingy: triage, cwyTommylee: read)
  plus the org-team grants found on both templates, each applied 1:1 to the new repo:
  `proto-snea` (triage), `proto-snea-admin` (maintain), `proto-snea-viewer` (pull).
- **R-2.** The repo metadata SHALL carry the tagline: the Mohegan sentence
  `Mukunumsh akisuwôkansh máyuk` with its English gloss *"Gather the counts on the
  road!"* in the repository description.
- **R-3.** The in-app title SHALL be the three-word form `Mukunumsh Akisuwôkansh Máyuk`;
  the slug SHALL be lowercase ASCII `mukunum-akisuwok-mayuk` (diacritics preserved only
  in in-app text, never in slugs).
- **R-4.** The coinage register SHALL record the `akisuwôk` derivation with its rule
  citation (u-final join per `micu-`→`micuwôk` L3534→3544; epenthetic u for
  consonant-final stems per `kipunum-`→`kipunumuwôk` L3265→3268; plural `-wôkansh` per
  `micuwôkansh` L6214; locative `-wôkanuk`) and mark it **unattested — pending
  custodian/community ruling**, carrying the `akitusu-` "he reads" homophone note.
- **R-5.** All Mohegan language content for this game SHALL derive only from the
  entry-canonical material of the Modern Mohegan Dictionary (Mohegan→English pp. 56–121;
  Word Finder pp. 122–152); the grammar section (pp. 11–55) SHALL NOT be treated as
  canon for numerals or morphology, per the developer's contamination finding.
- **R-6.** Extraction from sources SHALL be born-digital-first (PDF/doc text layers);
  OCR SHALL be used only for genuinely scanned material and marked as lossy.
- **R-7.** The custodian-consultation register SHALL enumerate: (a) `akisuwôk`
  certification + `akitusu-` homophone disambiguation; (b) object-number surface for
  gathered items (`-kansh` definite plural vs `-sh` indefinite per entry usage
  L3736–3737); (c) the game-piece word (attested `sunsh` "stones", the `kusawasu-`
  gambling-game frame, or a custodian coinage for "dice"); (d) the full mechanic-slogan
  surface (`náyuwáyu` + `mukunum` + `tátupi` + `akisu-` family composition).
- **R-8.** Mohegan audio/word shipping SHALL be gated on the tribal-property
  permission thread (dictionary "Property of the Mohegan Tribe" front matter) before
  release work.

## 4. Success criteria

| ID | Criterion | Class | Instrument |
|---|---|---|---|
| SC-1 | Repo `Brothertown-Language/mukunum-akisuwok-mayuk` is public and carries the bilingual tagline in its description | structural | live `gh api repos/…` field check |
| SC-2 | Collaborator matrix on the repo matches the template repos' roles | structural | `gh api …/collaborators` role comparison to snea-phonetics/algonquian-library |
| SC-3 | The store record states the title, slug, and the lowercase-ASCII/diacritic rule | structural | grep the spec store artifact for `Mukunumsh Akisuwôkansh Máyuk`, `mukunum-akisuwok-mayuk` |
| SC-4 | The coinage register shows the derivation rule, its three exemplar citations, and the pending-ruling + homophone marks | structural | grep for `micuwôk`, `kipunumuwôk`, `wôkansh`, `unattested`, `akitusu-` |
| SC-5 | The canonicity rule names the entry sections as canon and the grammar section as excluded | structural | grep for `pp. 11–55` / `pp. 56–121` exclusions |
| SC-6 | The born-digital-first and lossy-OCR rules are stated | structural | grep for `born-digital` and `lossy` |
| SC-7 | The consultation register contains items (a)–(d) | structural | grep for the four item keys |
| SC-8 | The tribal-property gate is recorded as a release dependency | structural | grep for `Property of the Mohegan Tribe` gating statement |

## 5. Dependencies

| Reference | Relationship | Status |
|---|---|---|
| Remote repo `Brothertown-Language/mukunum-akisuwok-mayuk` | store host for this record | satisfied (created 2026-11-30; public; rights + team grants applied) |
| Template repos snea-phonetics / algonquian-library | rights + visibility template | satisfied (read live: private, main; identical collaborator matrix) |
| Modern Mohegan Dictionary born-digital PDF (snea-grammar mirror) | the language record's arbitration source | satisfied |
| Dictionary contamination findings (developer, 2026-11-30) | basis of R-5 | satisfied |
| Retraction of misfiled `snea-grammar#11` | precondition for clean filing state on the dictionary-repo record | pending developer word |

## 6. Traceability

| Requirement | Success criteria |
|---|---|
| R-1 | SC-1, SC-2 |
| R-2 | SC-1 |
| R-3 | SC-3 |
| R-4 | SC-4 |
| R-5 | SC-5 |
| R-6 | SC-6 |
| R-7 | SC-7 |
| R-8 | SC-8 |

## 7. Documentation Sources

| Source | Type | Location | Verification |
|---|---|---|---|
| A Modern Mohegan Dictionary (Fielding & Costa 2006), born-digital PDF | primary source | `snea-grammar/corpus/docs/research/sources/mohegan-dictionary.pdf` | `pdfinfo` (Word/Quartz, 152 pp.) + `pdftotext -layout` session extraction 2026-11-30; all L-cites in this spec refer to that extraction |
| Template repos | rights template (visibility deviates by developer order: repo is public, templates are private) | `gh api repos/Brothertown-Language/snea-phonetics` and `algonquian-library` | live read 2026-11-30: both private, main, identical collaborator roles; team grants `proto-snea`/`proto-snea-admin`/`proto-snea-viewer` replicated |
| itch.io page `cherokee-language.itch.io/cherokee-numbers-maze` | visual-identity reference | 5 gameplay screenshots | sub-agent vision pass 2026-11-30 (GLM-5.3-Flash provenance, YAML report cached in `/tmp/opencode/itch-shots/`) |

## 8. Cost Frame

- Acting: one live API check per SC — minutes, all during filing.
- Skipping: identity drift between sessions (title/slug changes without record),
  contamination re-litigation, unattested forms treated as canon — each costs a
  correction cycle and risks wrong-language content shipping.

## 9. Edge Cases

| Condition | Expected behavior | Resolution |
|---|---|---|
| Custodian rules against `akisuwôk` | R-3/R-4 surfaces re-derive (the ruling changes the noun; the verb/locative pieces stand) | pending-ruling marking prevents canon drift in the interim |
| Team grants differ from direct collaborators on the templates | R-1's rights replication includes team grants found at creation | template read covers direct matrix; team check runs at filing |
| A dictionary form has two entries (e.g., `pásuq` one/hundred note) | entry-internal ambiguity routes to the consultation register, not to in-app canon | R-7 register |
| Repo description edited outside this spec | drift detected by SC-1 re-run | identity fixed here first |

## 10. Completion gate

Every success criterion (SC-1 … SC-8) passes before the deliverable is complete; partial
implementation is not permitted.

🤖 Co-authored with AI: OpenCode (huggingface/zai-org/GLM-5.3-Flash)
