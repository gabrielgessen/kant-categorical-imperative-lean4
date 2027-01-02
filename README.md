# Kant's Categorical Imperative in Lean 4 (`kant-categorical-imperative-lean4`)

[![Formal Verification CI](https://github.com/gabrielgessen/kant-categorical-imperative-lean4/actions/workflows/verify.yml/badge.svg)](https://github.com/gabrielgessen/kant-categorical-imperative-lean4/actions/workflows/verify.yml)

Machine-checked formal verification, operational `MaximGame` countermodels, and equivalence audit of Immanuel Kant's *Groundwork of the Metaphysics of Morals* (1785, GMS 4:393–436) and the 1797 *Murderer at the Door* dilemma (Ak. 8:423–430) in **Lean 4** (`leanprover/lean4:v4.37.1`), including a cross-comparison theorem with Spinoza's *Ethics* (E4P72).

- **16 verified theorems** across 2 Lean 4 modules (`0 sorry`, `0` custom axioms, `0 native_decide` in `CategoricalImperative.lean` — **all 12/12 domain theorems depend on literally zero Lean axioms!**)
- **Two-layer frozen-corpus provenance:**
  - **Layer 1A (`lean/Provenance.lean`, 4 theorems):** Embeds `data/snapshot.json` at compile time and verifies schema validity, 64-hex SHA-256 format, unique IDs, `rawCharStart < rawCharEnd`, and exact 0-based Unicode passage offsets (with `native_decide` strictly isolated to `frozenSnapshotVerified`).
  - **Layer 1B (`scripts/run_audit.py` + `.gitattributes`):** Verifies live disk SHA-256 and byte length of `corpus/kant_groundwork_abbott_pg5682.txt` (Project Gutenberg #5682, T. K. Abbott translation), checks every `passageText` verbatim against the normalized raw corpus, and verifies for all 17 claims that `normalize_ws(raw_corpus[rawCharStart:rawCharEnd]) == quote`, plus full `#print axioms` verification of both Lean modules.
- **Compiled LaTeX paper:** [`paper/kant_ci_lean4.pdf`](paper/kant_ci_lean4.pdf)

## Key Findings

1. **Operational `MaximGame` Framework (`lean/CategoricalImperative.lean`):**
   - `MaximGame` specifies an `Agent` population, an `Action` space, a `Maxim` space, a universalization `Policy : Maxim → Agent → Action`, and operational game predicates (`EndAchievableUnder`, `RationalMeansUnder`, `AgentCanAssent`).
   - `InstSurvives`, `AgentCanWill`, `AssentPossible`, `PassesCC`, `PassesCW`, `PassesFUL`, `PassesFH`, and `FormulationsEquivalent` are **computed definitions** derived from universalized policy profiles rather than unconstrained boolean fields.
2. **Kant's Four Groundwork Examples (GMS 4:422–423):**
   - **False Promise (Ex. 2):** `ex2_false_promise_genuine_cc` proves a **100% genuine Contradiction in Conception (`CC`)** — universalized false promises destroy the lending institution in `PromisingWorld`.
   - **Suicide from Self-Love (Ex. 1):** `ex1_suicide_no_logical_cc_countermodel` constructs a state-complete `BiologicalLaw` that explicitly refutes Kant's hidden teleological single-purpose axiom (`¬ SingleTelosAxiom B`), while `ex1_suicide_repaired_with_teleology` restores the contradiction once `SingleTelosAxiom` is added.
   - **Neglecting Talents (Ex. 3):** Wired directly to `TalentWorld.toMaximGame`, `ex3_talents_passes_cc_fails_cw` proves cultivating talents passes `FUL` while universal idleness passes `CC` (species subsists) yet fails `CW` (zero skill supply).
   - **Refusing Charity (Ex. 4):** Wired directly to `CharityWorld.FiniteVulnerability` (`NeedsAid`), `ex4_charity_selfish_world_deprives_all_aid` proves every agent has a distress state where they need aid and receive none under universal selfishness.
3. **Two Structural Bugs in Unconstrained Syntactic `FUL`:**
   - **False Positives (`ful_false_positive_division_of_labor_countermodel`):** Wired to `DivisionOfLaborWorld.toMaximGame` (`twoAgentBakeryWorld`), the innocent maxim `BakeryAction.buyBread` (*"Buy bread from a baker; never bake bread myself"*) leaves zero bakers when universalized (`¬ PassesCC`, `¬ PassesFUL`), yet passes `FH` via `VoluntaryConsent`.
   - **False Negatives (`ful_false_negative_gerrymandering_countermodel`):** Wired to 3-agent `GerrymanderWorld.toMaximGame` (`threeAgentGerrymanderWorld`), `gerrymanderedMaxim` leaves agents 1 and 2 honest so the promising institution survives (`PassesFUL`), yet agent 0 deceives a lender (`¬ PassesFH`).
4. **Kant's Equivalence Claim (`FUL ↔ FH`, GMS 4:436) Refuted in Both Directions:**
   - `kant_equivalence_refuted_both_directions` proves neither `FUL → FH` nor `FH → FUL` holds over `MaximGame` without an explicit maxim-admissibility restriction (cf. O'Neill 1989; Korsgaard 1996).
   - `fh_dominates_ful_on_both_classic_bugs` composes `twoAgentBakeryWorld` and `threeAgentGerrymanderWorld` into a single `CombinedSocialGame` and proves **Formula of Humanity (`FH`, Possible Rational Assent)** avoids *both* `FUL` bugs simultaneously.
5. **The Murderer at the Door (1797, Ak. 8:423–430) & The Kant–Spinoza Convergence Theorem:**
   - Formalized as a complementary audit outside the 1785 *Groundwork* corpus (noting Kant's 1797 juridical *Recht* framing at Ak. 8:426).
   - `murderer_at_door_flat_duty_collision` proves flat unconditional `NeverLie` and `ProtectInnocent` collide (`False`).
   - `kant_spinoza_convergence_theorem` proves **Kant (1797) and Spinoza (E4P72)** reach the exact same absolutism paradox from opposite foundations because BOTH rely on **`ContextBlindRule`**.
   - `prioritized_humanity_resolves_murderer_dilemma` proves that **Prioritized Humanity** resolves the dilemma cleanly while preserving normal social trust.

## Reproduction

```bash
python scripts/build_snapshot.py
python scripts/run_audit.py
```
