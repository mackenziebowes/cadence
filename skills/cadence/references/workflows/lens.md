# Workflow: `lens` *(Anti-Genre World-Modeling Subprocess)*

**Purpose:** Execute a single analytical, VoC, or strategy lens without genre-pattern completion, RLHF vaseline, or future-stage bleed by separating definition, naive drafting, parallel auditing, and locking.

**Prerequisite:** A living `<Artifact Directory Path>/in-flight-truth.md` capturing current ground truth (users, cast/voices, live vs. unbuilt state, and officially culled assumptions).

**Stages:** `define-lens` → `turn.stop` → `naive-draft` → `turn.stop` → `scan-for-dumbs` → `turn.stop` → `lock-section` → `done`

---

## Stage 1: `define-lens` *(planning stage)*

**Gradient:** Pure, buyer-agnostic and product-agnostic disciplinary grounding. Zero project, buyer, or product bleed.

1. Define the discipline and each sub-concept named in the lens.
2. Explain why this lens is needed at this exact point in the sequence, what makes it useful, and the specific ways novices fail at it.
3. Verify zero contamination from prior turns, the specific buyer, or future product/copy stages.
4. Update `<Artifact Directory Path>/cadence-state.json`:
   `{"workflow": "lens", "stage": "naive-draft", "status": "scheduled", "nextPrompt": "write an unpolished Stage 2 naive draft applying the locked lens definitions to the real-world ground truth."}`
5. Hand off the turn (see `references/runtimes.md`) and **end your turn**.

---

## Stage 2: `naive-draft`

**Gradient:** Fast, unpolished first draft applying the lens to the real world. Genre-matching is permitted here; this is raw clay for Stage 3.

1. Read `in-flight-truth.md` and prior locked sections of the target artifact.
2. Draft the section cleanly without product or future-stage prescriptions (keep observation stages product-agnostic).
3. Update `cadence-state.json`:
   `{"workflow": "lens", "stage": "scan-for-dumbs", "status": "scheduled", "nextPrompt": "launch parallel read-only auditors to scan the naive draft against in-flight-truth.md and prior locked sections."}`
4. Hand off the turn (see `references/runtimes.md`) and **end your turn**.

---

## Stage 3: `scan-for-dumbs`

**Gradient:** Parallel, orthogonal adversarial auditing of the naive draft against ground truth.

1. Launch 3–4 parallel read-only research subagents (see `references/runtimes.md`), each auditing the exact Stage 2 draft against `in-flight-truth.md` and prior locked sections from one orthogonal axis (e.g., *Voice & Cast*, *In-Flight Reality*, *Emic/Etic Boundary*, and an *Anti-Vaseline Reality Auditor* explicitly armed against flattering euphemisms).
2. Require each auditor to return a terse, line-by-line Dumbs Report (max 6–8 bullets, concrete defect + exact fix, zero fluff).
3. Update `cadence-state.json` with `"stage": "lock-section"`, `"status": "waiting_subagents"`, and captured `subagentIds`.
4. **End your turn** and wait for all subagents to report back.

---

## Stage 4: `lock-section` *(planning stage)*

**Gradient:** Synthesize all Dumbs Reports, resolve every real defect without RLHF euphemism or stage bleed, and lock the section.

1. Merge the parallel Dumbs Reports, dropping any hallucinated or contradictory flags.
2. Rewrite and write the repaired section into the target artifact (honoring any active formatting and style constraints from `in-flight-truth.md`).
3. Update `cadence-state.json`:
   `{"workflow": "lens", "stage": "done", "status": "done"}`
4. Report the locked section and any newly surfaced truth/roadmap updates, then **end your turn**.
