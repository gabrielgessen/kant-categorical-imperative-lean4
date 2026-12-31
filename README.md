# Kant's Categorical Imperative in Lean 4 (`kant-categorical-imperative-lean4`)

[![Formal Verification CI](https://github.com/gabrielgessen/kant-categorical-imperative-lean4/actions/workflows/verify.yml/badge.svg)](https://github.com/gabrielgessen/kant-categorical-imperative-lean4/actions/workflows/verify.yml)

Machine-checked formal verification, finite countermodels, and equivalence audit of Immanuel Kant's *Groundwork of the Metaphysics of Morals* (1785, GMS 4:393–436) and the 1797 *Murderer at the Door* dilemma in **Lean 4** (`leanprover/lean4:v4.37.1`), including a cross-comparison theorem with Spinoza's *Ethics* (E4P72).

- **16 verified theorems** across 2 Lean 4 modules (`0 sorry`, `0` custom axioms, `0 native_decide` in domain module — **all 12 domain theorems use zero axioms!**)
- **17 verbatim-anchored excerpts** verified at compile time against a SHA-256 frozen copy of T. K. Abbott's public-domain translation (Project Gutenberg #5682)
- **Compiled LaTeX paper:** [`paper/kant_ci_lean4.pdf`](paper/kant_ci_lean4.pdf)

## Key Findings

1. **Kant's Four Groundwork Examples (GMS 4:422–423):**
   - **False Promise (Ex. 2):** `ex2_false_promise_genuine_cc` proves a **100% genuine Contradiction in Conception (`CC`)** — universalized false promises literally destroy the lending institution they rely on.
   - **Suicide from Self-Love (Ex. 1):** `ex1_suicide_no_logical_cc_countermodel` proves **no logical `CC`** exists without Kant's hidden teleological single-purpose axiom (`SingleTelosAxiom`).
   - **Neglecting Talents (Ex. 3) & Refusing Charity (Ex. 4):** Both are logically conceivable (pass `CC`) and fail **Contradiction in Will (`CW`)** only under Kant's Rational Means and Finite Human Vulnerability premises.
2. **Two Structural Bugs in the Formula of Universal Law (`FUL`):**
   - **False Positives (`ful_false_positive_division_of_labor_countermodel`):** The morally innocent maxim *"Buy bread from a baker; never bake bread myself"* triggers a literal **`CC`** under `FUL`, yet passes `FH`.
   - **False Negatives (`ful_false_negative_gerrymandering_countermodel`):** An index-restricted deceptive maxim leaves the majority honest so the institution survives (`PassesFUL = True`), yet deceives a victim (`¬ PassesFH`).
3. **Kant's Equivalence Claim (`FUL ↔ FH`, GMS 4:436) Refuted in Both Directions:**
   - `kant_equivalence_refuted_both_directions` proves neither `FUL → FH` nor `FH → FUL` holds in general.
   - `fh_dominates_ful_on_both_classic_bugs` shows **Formula of Humanity (`FH`, Possible Rational Assent)** avoids *both* FUL bugs simultaneously.
4. **The Murderer at the Door (1797) & The Kant–Spinoza Convergence Theorem:**
   - `murderer_at_door_flat_duty_collision` proves flat unconditional `FH` collides with itself (`False`) when an aggressor's claim to truth clashes with an innocent victim's life.
   - `kant_spinoza_convergence_theorem` proves **Kant (1797) and Spinoza (E4P72)** reach the exact same absolutism paradox from opposite foundations because BOTH rely on the identical hidden axiom: **`ContextBlindRule`**.
   - `prioritized_humanity_resolves_murderer_dilemma` proves that **Prioritized Humanity** resolves the dilemma cleanly while preserving normal social trust.

## Reproduction

```bash
python scripts/build_snapshot.py
python scripts/run_audit.py
```
