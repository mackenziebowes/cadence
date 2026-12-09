# Workflow: `copy` *(Isolated UI & Landing-Page Copywriting Cadence)*

**Purpose:** Draft, detox, and verify UI and landing-page copy in standalone artifacts before touching JSX/CSS, eliminating diffuse-attention LLM tics.

**Stages:** `voc` → `turn.stop` → `positioning` → `turn.stop` → `beat-map` → `turn.stop` → `angle-divergence` → `turn.stop` → `cut-and-detox` → `turn.stop` → `skeptic-audit` → `turn.stop` → `copy-repair` → `turn.stop` → `wire-ui` → `done`

---

## Stage 1: `voc` *(call `enter_plan_mode` first if available)*

**Gradient:** Pure Voice-of-Customer extraction into `<Artifact Directory Path>/copy-voc.md`. No headlines, offers, layout, or code.

**Active Lenses:**
- *Ethnography:* Emic vs. Etic, Thick Description, verbatim message mining
- *Sociolinguistics:* sociolect, in-group shibboleths, register, code-switching, Face-Threatening Acts (FTAs)
- *Sociology:* Goffman Frontstage vs. Backstage, stigma / shame-avoidance
- *Switch JTBD:* Struggling Moment, Four Forces of Progress (Push, Pull, Anxiety, Inertia)
- *Behavioral Economics:* Loewenstein Hot–Cold Empathy Gap, ego depletion, hyperbolic time discounting, loss aversion
- *Direct Response:* Schwartz Stage of Awareness, 1-star incumbent grievances, raw first-person verbatims

**Handoff:** Set `cadence-state.json` → `{"workflow": "copy", "stage": "positioning", "status": "scheduled", "delaySeconds": 10}`, call `schedule` (`DurationSeconds: 10`, `TimerCondition: "any"`, `Prompt: "[cadence] copy stage positioning: call enter_plan_mode first if available and execute Stage 2 (positioning) into copy-strategy.md."`), **end turn**.

---

## Stage 2: `positioning` *(call `enter_plan_mode` first if available)*

**Gradient:** Competitive positioning, Cliché Graveyard, Unique Mechanism, and Offer Framing into `<Artifact Directory Path>/copy-strategy.md` (grounded in `copy-voc.md`). No page layout, headlines, or code.

**Active Lenses:**
- *Direct Response Strategy:* Schwartz 5 Stages of Market Sophistication, semantic satiation / Cliché Graveyard, Unique Mechanism, Big Idea
- *Positioning & Brand Science:* April Dunford Competitive Alternatives & Positioning Wedge, Ehrenberg-Bass Category Entry Points (CEPs), distinctive vs. differentiated claims
- *Offer Engineering:* Hormozi Value Equation (Dream Outcome, Perceived Likelihood, Time Delay, Effort & Sacrifice), Risk Reversal, Brunson value-anchored lead magnet, price anchoring
- *Behavioral Economics:* Kahneman & Tversky framing effects, reference dependence, Thaler mental accounting, Ariely zero-price effect

**Handoff:** Set `cadence-state.json` → `{"workflow": "copy", "stage": "beat-map", "status": "scheduled", "delaySeconds": 10}`, call `schedule` (`DurationSeconds: 10`, `TimerCondition: "any"`, `Prompt: "[cadence] copy stage beat-map: call enter_plan_mode first if available and execute Stage 3 (beat-map) into copy-deck.md."`), **end turn**.

---

## Stage 3: `beat-map` *(call `enter_plan_mode` first if available)*

**Gradient:** Section sequence, single-job slot map, and strict word budgets into `<Artifact Directory Path>/copy-deck.md`. No finished prose or code.

**Active Lenses:**
- *Information Architecture:* Visual-verbal threading, progressive disclosure, scannability hierarchy, slot-level word budgets
- *Persuasion Sequencing:* Sugarman Slippery Slide, Fogg Behavior Model (Motivation, Ability, Prompt), Zeigarnik open loops, metabolic energy-descent
- *Cognitive Ergonomics:* Hick's Law, Sweller Cognitive Load Theory (intrinsic vs. extraneous load), Paivio dual-coding

**Handoff:** Set `cadence-state.json` → `{"workflow": "copy", "stage": "angle-divergence", "status": "scheduled", "delaySeconds": 10}`, call `schedule` (`DurationSeconds: 10`, `TimerCondition: "any"`, `Prompt: "[cadence] copy stage angle-divergence: call enter_plan_mode first if available and execute Stage 4 (angle-divergence) into copy-deck.md."`), **end turn**.

---

## Stage 4: `angle-divergence` *(call `enter_plan_mode` first if available)*

**Gradient:** Multi-angle hook exploration and plain-text ugly first draft across all slots in `<Artifact Directory Path>/copy-deck.md`. No JSX, CSS, or polishing.

**Active Lenses:**
- *Creative Divergence:* Ogilvy / Sugarman multi-angle hook generation (12–15 distinct angles), lateral reframing, belief inversion
- *Selection & Drafting:* Logo-Swap culling, verbatim harvesting from `copy-voc.md`, unpolished plain-text draft

**Handoff:** Set `cadence-state.json` → `{"workflow": "copy", "stage": "cut-and-detox", "status": "scheduled", "delaySeconds": 10}`, call `schedule` (`DurationSeconds: 10`, `TimerCondition: "any"`, `Prompt: "[cadence] copy stage cut-and-detox: execute Stage 5 (cut-and-detox) on copy-deck.md."`), **end turn**.

---

## Stage 5: `cut-and-detox`

**Gradient:** Ruthless compression and dedicated anti-LLM-tic detox on `<Artifact Directory Path>/copy-deck.md`.

**Active Lenses:**
- *Editorial Compression:* Zinsser clutter removal, Strunk & White economy, Orwell *Politics and the English Language*, Hayakawa ladder of abstraction, 40–50% word reduction against slot budgets
- *Prosody & Rhetoric:* syllable stress, breath length, cadence, active voice, de-nominalization
- *Anti-LLM-Tic Detox:* contrastive negation / prenegation tic, stock empathy melodrama, generic SaaS/ed-tech jargon, affirmative direct restatement

**Handoff:** Set `cadence-state.json` → `{"workflow": "copy", "stage": "skeptic-audit", "status": "scheduled", "delaySeconds": 10}`, call `schedule` (`DurationSeconds: 10`, `TimerCondition: "any"`, `Prompt: "[cadence] copy stage skeptic-audit: call enter_plan_mode first if available and execute Stage 6 (skeptic-audit) on copy-deck.md."`), **end turn**.

---

## Stage 6: `skeptic-audit` *(call `enter_plan_mode` first if available)*

**Gradient:** Adversarial hot-state buyer audit appending defects and rewrite directives to `<Artifact Directory Path>/copy-deck.md`. Zero code edits.

**Active Lenses:**
- *Pragmatics & Epistemics:* Gricean Maxims (Quantity, Quality, Relation, Manner), burden of proof, epistemic calibration
- *Falsifiable Micro-Tests:* Roommate Text Test, Logo-Swap Test, Margin *"So What? / Prove It"* Test, Headlines-Only Scan Test

**Handoff:** Set `cadence-state.json` → `{"workflow": "copy", "stage": "copy-repair", "status": "scheduled", "delaySeconds": 10}`, call `schedule` (`DurationSeconds: 10`, `TimerCondition: "any"`, `Prompt: "[cadence] copy stage copy-repair: execute Stage 7 (copy-repair) on copy-deck.md."`), **end turn**.

---

## Stage 7: `copy-repair`

**Gradient:** Resolve every `skeptic-audit` defect in `<Artifact Directory Path>/copy-deck.md` without re-introducing prenegation, bloat, or jargon; verify all 4 micro-tests pass.

**Handoff:** Set `cadence-state.json` → `{"workflow": "copy", "stage": "wire-ui", "status": "scheduled", "delaySeconds": 10}`, call `schedule` (`DurationSeconds: 10`, `TimerCondition: "any"`, `Prompt: "[cadence] copy stage wire-ui: drop locked copy from copy-deck.md into UI components, verify mobile/desktop line wraps, and run repo checks."`), **end turn**.

---

## Stage 8: `wire-ui`

**Gradient:** Drop locked strings from `<Artifact Directory Path>/copy-deck.md` into UI components/copy SSOT with zero copy re-invention; verify mobile (`390px`) and desktop (`1440px`) line wraps and run repo lint/build/tests.

**Handoff:** Set `cadence-state.json` → `{"workflow": "copy", "stage": "done", "status": "done", "delaySeconds": 10}`, report locked copy and verification results, **end turn**.
