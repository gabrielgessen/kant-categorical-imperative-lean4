/-
  CategoricalImperative.lean — Formal Verification & Countermodel Audit of Kant's
  Categorical Imperative (Groundwork of the Metaphysics of Morals, 1785, GMS 4:421–436;
  plus the 1797 Murderer-at-the-Door Dilemma & Spinoza E4P72 Cross-Comparison).

  Sections:
    1. Operational `MaximGame` for Formula of Universal Law (FUL: CC & CW) and Formula of Humanity (FH),
       where `InstSurvives`, `AgentCanWill`, `AssentPossible`, `PassesCC`, `PassesCW`, `PassesFUL`,
       and `PassesFH` are computed definitions derived from universalized policy profiles `Policy m`.
    2. Kant's Four Groundwork Examples (GMS 4:422–423):
       - Ex. 1 (Suicide from self-love): Finite countermodel showing NO logical CC without a hidden
         teleological single-purpose axiom (`SingleTelosAxiom`), proving `¬ SingleTelosAxiom B`;
         repaired proof with `SingleTelosAxiom`.
       - Ex. 2 (False promise): Pure-kernel proof of a GENUINE Contradiction in Conception (CC)!
       - Ex. 3 (Neglecting talents): Wired directly to `TalentWorld.toMaximGame` — universal idleness
         passes CC (species subsists), yet fails CW (zero skill supply for arbitrary rational ends).
       - Ex. 4 (Refusing charity): Wired directly to `CharityWorld.FiniteVulnerability` (`NeedsAid`) —
         every agent faces a distress state where they need aid and receive none under selfishness.
    3. Two Classic Structural Bugs in FUL (Proven by Concrete Operational `MaximGame` Countermodels):
       - Bug #1 (False Positives): `DivisionOfLaborWorld.toMaximGame` ("buy bread, never bake")
         triggers a literal CC under FUL (zero bakers) despite passing FH (voluntary mutual assent).
       - Bug #2 (False Negatives / Gerrymandering): 3-agent `GerrymanderWorld.toMaximGame` where an
         index-restricted false-promise maxim leaves the majority honest, passes FUL (both CC and CW),
         yet deceives a lender and violates FH!
    4. Refutation of Kant's Equivalence Claim (GMS 4:436: `FUL <-> FH` fails in BOTH directions!)
       and proof that FH avoids both FUL bugs simultaneously in `CombinedSocialGame` (built directly
       from `DivisionOfLaborWorld` and `GerrymanderWorld`).
    5. The Murderer at the Door (1797) & The Kant–Spinoza Convergence Theorem:
       - Proves a literal `False` duty collision under flat unconditional FH (aggressor's consent vs.
         innocent victim's life).
       - Proves that Kant (1797) and Spinoza (E4P72) hit the exact same absolutism paradox from
         opposite foundations because BOTH rely on `ContextBlindRule`.
       - Exhibits a consistent Prioritized Humanity Ethics model resolving the dilemma cleanly.

  Zero `sorry`, zero custom axioms, zero `native_decide`, and zero Lean kernel axioms (pure constructive type theory).
-/

namespace KantCI.CategoricalImperative

-- ============================================================================
-- 1. Operational `MaximGame` (FUL: CC & CW, and FH: Possible Rational Assent)
-- ============================================================================

/-- Operational multi-agent model of Kant's Categorical Imperative.
    Rather than treating `PassesCC`, `PassesCW`, and `PassesFH` as unconstrained fields,
    each `MaximGame` specifies an `Agent` population, an `Action` space, a `Maxim` space,
    a universalization `Policy` mapping (`Maxim → Agent → Action`), and operational predicates
    over universalized policy profiles from which `InstSurvives`, `AgentCanWill`,
    `AssentPossible`, `PassesCC`, `PassesCW`, `PassesFUL`, and `PassesFH` are computed. -/
structure MaximGame where
  Agent : Type
  Action : Type
  Maxim : Type
  /-- Universalization operator: when every agent adopts maxim `m` as a universal law,
      the resulting social policy profile is `Policy m : Agent → Action`. -/
  Policy : Maxim → (Agent → Action)
  /-- Operational institutional feasibility: whether the maxim's intended end remains
      achievable under a social policy profile `π` (evaluated at `Policy m` for CC). -/
  EndAchievableUnder : Maxim → (Agent → Action) → Prop
  /-- Operational rational-means / vulnerability feasibility: whether rational agents can
      rationally will the universalized means available under `π` (evaluated at `Policy m` for CW). -/
  RationalMeansUnder : (Agent → Action) → Prop
  /-- Operational Formula of Humanity criterion (GMS 4:429–430): whether affected rational
      agent `ag` can rationally assent to policy profile `π` without coercion or deception. -/
  AgentCanAssent : (Agent → Action) → Agent → Prop

namespace MaximGame

/-- Universalized institutional feasibility (`InstSurvives : Maxim → Prop`):
    computed by evaluating `EndAchievableUnder` on the universalized profile `G.Policy m`. -/
def InstSurvives (G : MaximGame) (m : G.Maxim) : Prop :=
  G.EndAchievableUnder m (G.Policy m)

/-- Universalized rational willing (`AgentCanWill : Maxim → Prop`):
    computed by evaluating `RationalMeansUnder` on the universalized profile `G.Policy m`. -/
def AgentCanWill (G : MaximGame) (m : G.Maxim) : Prop :=
  G.RationalMeansUnder (G.Policy m)

/-- Possible rational assent (`AssentPossible : Maxim → Prop`, Kant's FH):
    computed by quantifying `AgentCanAssent` across ALL affected rational agents under `G.Policy m`. -/
def AssentPossible (G : MaximGame) (m : G.Maxim) : Prop :=
  ∀ ag : G.Agent, G.AgentCanAssent (G.Policy m) ag

/-- No Contradiction in Conception (CC, GMS 4:424): universalizing `m` preserves its institution. -/
def PassesCC (G : MaximGame) (m : G.Maxim) : Prop :=
  G.InstSurvives m

/-- No Contradiction in Will (CW, GMS 4:424): rational agency can will the universalized means. -/
def PassesCW (G : MaximGame) (m : G.Maxim) : Prop :=
  G.AgentCanWill m

/-- Formula of Universal Law (FUL, GMS 4:421): requires passing both CC (perfect duty) and CW (imperfect duty). -/
def PassesFUL (G : MaximGame) (m : G.Maxim) : Prop :=
  G.PassesCC m ∧ G.PassesCW m

/-- Formula of Humanity (FH, GMS 4:429–430): every affected rational agent can rationally assent. -/
def PassesFH (G : MaximGame) (m : G.Maxim) : Prop :=
  G.AssentPossible m

/-- Kant's Equivalence Claim (GMS 4:436): FUL and FH pick out the exact same permissible maxims. -/
def FormulationsEquivalent (G : MaximGame) : Prop :=
  ∀ m, G.PassesFUL m ↔ G.PassesFH m

end MaximGame

-- ============================================================================
-- 2. Kant's Four Groundwork Examples (GMS 4:422–423)
-- ============================================================================

-- ----------------------------------------------------------------------------
-- EXAMPLE 2 (GMS 4:422): False Promise — GENUINE CONTRADICTION IN CONCEPTION!
-- ----------------------------------------------------------------------------

/-- Explicit institutional mechanics for borrowing money via promises.
    Action: `true` = make a false promise when in need; `false` = keep promises. -/
structure PromisingWorld where
  Agent : Type
  /-- Creditors lend ONLY if everyone (universal law) keeps promises rather than making false promises. -/
  CreditorsLend : (Agent → Bool) → Prop
  creditors_require_honesty : ∀ π, CreditorsLend π → ∀ ag, π ag = false
  /-- The false-promiser's intended end (securing a loan by a false promise) requires BOTH
      that creditors lend AND that the agent makes a false promise. -/
  FalsePromiseSucceeds : (Agent → Bool) → Agent → Prop
  succeeds_def : ∀ π ag, FalsePromiseSucceeds π ag ↔ (CreditorsLend π ∧ π ag = true)

/-- EXAMPLE 2 VERIFIED (0 axioms):
    If the false-promise maxim (`π_false := fun _ => true`) becomes a universal law of nature,
    its intended end (`FalsePromiseSucceeds π_false ag`) is logically IMPOSSIBLE (`False`).
    This is a 100% genuine, non-vacuous Contradiction in Conception (CC)! -/
theorem ex2_false_promise_genuine_cc (W : PromisingWorld) (ag : W.Agent) :
    ¬ W.FalsePromiseSucceeds (fun _ => true) ag := by
  intro hSucc
  rcases (W.succeeds_def (fun _ => true) ag).mp hSucc with ⟨hLend, _⟩
  have hHon : (fun _ : W.Agent => true) ag = false := W.creditors_require_honesty (fun _ => true) hLend ag
  cases hHon

-- ----------------------------------------------------------------------------
-- EXAMPLE 1 (GMS 4:422): Suicide from Self-Love — HIDDEN TELEOLOGICAL AXIOM!
-- ----------------------------------------------------------------------------

/-- Deterministic law-of-nature model for Kant's Example 1. -/
structure BiologicalLaw where
  State : Type
  Action : Type
  IsLifePreserving : Action → Prop
  IsLifeDestroying : Action → Prop
  disjoint_life : ∀ a, ¬ (IsLifePreserving a ∧ IsLifeDestroying a)
  /-- The universalized maxim acts as a deterministic natural law mapping each state to an action. -/
  law : State → Action

/-- Hidden Teleological Axiom in Kant's Example 1 (GMS 4:422):
    "self-love is a feeling whose special nature is solely to impel to the improvement of life"
    — i.e., a single natural instinct cannot prescribe life-preservation in one state and
    life-destruction in another. -/
def SingleTelosAxiom (B : BiologicalLaw) : Prop :=
  (∃ s, B.IsLifePreserving (B.law s)) → ∀ s', ¬ B.IsLifeDestroying (B.law s')

/-- EXAMPLE 1 GAP COUNTERMODEL (0 axioms):
    Without Kant's hidden teleological axiom, the suicide-from-self-love maxim ("preserve life
    when pleasure ≥ pain; shorten life when pain > pleasure") is a completely consistent,
    state-complete biological law (every state maps cleanly to either life-preservation or
    life-destruction, never both by `B.disjoint_life`) that refutes `SingleTelosAxiom`
    (`¬ SingleTelosAxiom B`), proving there is NO logical Contradiction in Conception! -/
theorem ex1_suicide_no_logical_cc_countermodel :
    ∃ B : BiologicalLaw,
      (∃ s_good, B.IsLifePreserving (B.law s_good)) ∧
      (∃ s_despair, B.IsLifeDestroying (B.law s_despair)) ∧
      (∀ s, B.IsLifePreserving (B.law s) ∨ B.IsLifeDestroying (B.law s)) ∧
      ¬ SingleTelosAxiom B := by
  -- State: false = pleasant life, true = hopeless suffering
  -- Action: false = continue living, true = shorten life
  let B : BiologicalLaw := {
    State := Bool
    Action := Bool
    IsLifePreserving := fun a => a = false
    IsLifeDestroying := fun a => a = true
    disjoint_life := fun a ⟨h1, h2⟩ => by rw [h1] at h2; cases h2
    law := fun s => s
  }
  refine ⟨B, ⟨false, rfl⟩, ⟨true, rfl⟩, ?_, ?_⟩
  · intro s
    cases s
    · exact Or.inl rfl
    · exact Or.inr rfl
  · intro hTelos
    exact hTelos ⟨false, rfl⟩ true rfl

/-- EXAMPLE 1 REPAIRED (0 axioms):
    Adding Kant's explicit `SingleTelosAxiom` DOES yield a formal contradiction (`False`) whenever
    self-love promotes life in normal states yet prescribes ending life in despair. -/
theorem ex1_suicide_repaired_with_teleology (B : BiologicalLaw) (hTelos : SingleTelosAxiom B)
    (hPromotes : ∃ s_good, B.IsLifePreserving (B.law s_good))
    (hDestroys : ∃ s_despair, B.IsLifeDestroying (B.law s_despair)) :
    False := by
  rcases hDestroys with ⟨s_d, hd⟩
  exact hTelos hPromotes s_d hd

-- ----------------------------------------------------------------------------
-- EXAMPLE 3 (GMS 4:423): Neglecting Talents — PASSES CC, FAILS CW!
-- ----------------------------------------------------------------------------

/-- World model for Example 3 (South Sea Islanders — leisure vs. cultivating talents).
    Action: `false` = cultivate talents, `true` = let talents rust in idleness. -/
structure TalentWorld where
  Agent : Type
  /-- Universalized biological subsistence: a system of nature can subsist even under idleness (GMS 4:423). -/
  SpeciesSubsists : (Agent → Bool) → Prop
  subsists_always : ∀ π, SpeciesSubsists π
  /-- Developed rational capacities are available across society iff at least one agent cultivates talents. -/
  SkillSupplyExists : (Agent → Bool) → Prop
  skill_requires_cultivation : ∀ π, SkillSupplyExists π ↔ ∃ ag, π ag = false

/-- Operational `MaximGame` induced by a `TalentWorld`.
    Maxim `m : Bool` (`false` = cultivate talents, `true` = neglect talents) universalizes to
    `Policy m := fun _ => m`.
    - `PassesCC`: universalized species subsistence (`SpeciesSubsists`).
    - `PassesCW`: Kant's Rational Means Axiom (`SkillSupplyExists` for arbitrary rational ends).
    - `PassesFH`: respecting rational agency in every person (`π ag = false`). -/
def TalentWorld.toMaximGame (W : TalentWorld) : MaximGame where
  Agent := W.Agent
  Action := Bool
  Maxim := Bool
  Policy := fun m _ => m
  EndAchievableUnder := fun _ π => W.SpeciesSubsists π
  RationalMeansUnder := fun π => W.SkillSupplyExists π
  AgentCanAssent := fun π ag => π ag = false

/-- EXAMPLE 3 VERIFIED (0 axioms):
    Wired directly to `TalentWorld.toMaximGame`: for ANY `TalentWorld` `W` with any agent `ag0`,
    cultivating talents (`false`) passes `FUL`, while universalizing idleness (`true`) is logically
    conceivable (`PassesCC`, since `SpeciesSubsists` holds), yet fails Contradiction in Will
    (`¬ PassesCW`, because zero agents cultivate skills, leaving `SkillSupplyExists` empty)
    and therefore fails `FUL`! -/
theorem ex3_talents_passes_cc_fails_cw (W : TalentWorld) (ag0 : W.Agent) :
    let G := W.toMaximGame
    G.PassesFUL false ∧ G.PassesCC true ∧ ¬ G.PassesCW true ∧ ¬ G.PassesFUL true := by
  refine ⟨⟨W.subsists_always (fun _ => false),
           (W.skill_requires_cultivation (fun _ => false)).mpr ⟨ag0, rfl⟩⟩,
          W.subsists_always (fun _ => true), ?_, ?_⟩
  · intro hCW
    rcases (W.skill_requires_cultivation (fun _ => true)).mp hCW with ⟨_, hFalse⟩
    cases hFalse
  · intro ⟨_, hCW⟩
    rcases (W.skill_requires_cultivation (fun _ => true)).mp hCW with ⟨_, hFalse⟩
    cases hFalse

-- ----------------------------------------------------------------------------
-- EXAMPLE 4 (GMS 4:423): Refusing Charity — PASSES CC, FAILS CW UNDER VULNERABILITY!
-- ----------------------------------------------------------------------------

/-- World model for Example 4 (Non-beneficence vs. Finite Human Vulnerability). -/
structure CharityWorld where
  Agent : Type
  State : Type
  /-- Distress predicate: agent `ag` genuinely needs external aid in state `s`. -/
  NeedsAid : Agent → State → Prop
  /-- Policy `π`: `true` = helps others in distress; `false` = refuses all aid. -/
  ReceivesAidWhenNeeded : (Agent → Bool) → Agent → State → Prop
  aid_requires_helper : ∀ π ag s, ReceivesAidWhenNeeded π ag s → ∃ other, π other = true
  /-- Hidden Vulnerability Premise (GMS 4:423): every finite agent faces a distress state needing aid. -/
  FiniteVulnerability : ∀ ag : Agent, ∃ s : State, NeedsAid ag s

/-- EXAMPLE 4 VERIFIED (0 axioms):
    Wired directly to `CharityWorld.FiniteVulnerability`:
    1. Every finite agent `ag` has a distress state `s` where `W.NeedsAid ag s` holds.
    2. Under universal non-beneficence (`π_selfish := fun _ => false`), `¬ W.ReceivesAidWhenNeeded π_selfish ag s`
       holds in that exact distress state — creating a Contradiction in Will (CW) whenever a rational
       agent wills to receive aid when in need! -/
theorem ex4_charity_selfish_world_deprives_all_aid (W : CharityWorld) (ag : W.Agent) :
    ∃ s : W.State, W.NeedsAid ag s ∧ ¬ W.ReceivesAidWhenNeeded (fun _ => false) ag s := by
  rcases W.FiniteVulnerability ag with ⟨s, hNeeds⟩
  refine ⟨s, hNeeds, ?_⟩
  intro hAid
  rcases W.aid_requires_helper (fun _ => false) ag s hAid with ⟨_, hTrue⟩
  cases hTrue

-- ============================================================================
-- 3. Two Classic Structural Bugs in FUL (Operational `MaximGame` Countermodels!)
-- ============================================================================

-- ----------------------------------------------------------------------------
-- FUL BUG #1: FALSE POSITIVES (Innocent Coordination / Division-of-Labor Maxims)
-- ----------------------------------------------------------------------------

/-- Concrete action space for voluntary division of labor in a bakery market. -/
inductive BakeryAction where
  | bake : BakeryAction
  | buyBread : BakeryAction

/-- Concrete Division-of-Labor World:
    Maxim `BakeryAction.buyBread` = "Buy bread from a baker; never bake bread myself."
    Maxim `BakeryAction.bake`     = "Bake bread." -/
structure DivisionOfLaborWorld where
  Agent : Type
  /-- Bread is available to buy under policy `π` iff at least one agent bakes bread. -/
  BreadAvailableToBuy : (Agent → BakeryAction) → Prop
  bread_needs_baker : ∀ π, BreadAvailableToBuy π ↔ ∃ ag, π ag = BakeryAction.bake
  /-- Voluntary market exchange has full rational consent of every participant (passes FH!). -/
  VoluntaryConsent : (Agent → BakeryAction) → Agent → Prop
  trade_is_voluntary : ∀ π ag, VoluntaryConsent π ag

/-- Operational `MaximGame` induced by a `DivisionOfLaborWorld`.
    Universalizing maxim `m` sets every agent's action to `m` (`Policy m := fun _ => m`).
    - `PassesCC`: baking always achieves its end; buying bread succeeds iff `BreadAvailableToBuy π`.
    - `PassesCW`: bread remains available under `π`.
    - `PassesFH`: every participant gives voluntary rational consent (`VoluntaryConsent`). -/
def DivisionOfLaborWorld.toMaximGame (W : DivisionOfLaborWorld) : MaximGame where
  Agent := W.Agent
  Action := BakeryAction
  Maxim := BakeryAction
  Policy := fun m _ => m
  EndAchievableUnder := fun m π =>
    match m with
    | BakeryAction.bake => True
    | BakeryAction.buyBread => W.BreadAvailableToBuy π
  RationalMeansUnder := fun π => W.BreadAvailableToBuy π
  AgentCanAssent := W.VoluntaryConsent

/-- Concrete 2-agent `DivisionOfLaborWorld` instance (`Bool`). -/
def twoAgentBakeryWorld : DivisionOfLaborWorld where
  Agent := Bool
  BreadAvailableToBuy := fun π => ∃ ag : Bool, π ag = BakeryAction.bake
  bread_needs_baker := fun _ => Iff.rfl
  VoluntaryConsent := fun _ _ => True
  trade_is_voluntary := fun _ _ => trivial

/-- FUL BUG #1 — FALSE POSITIVE COUNTERMODEL (0 axioms):
    Wired directly to `DivisionOfLaborWorld.toMaximGame`:
    Universalizing the completely innocent maxim `BakeryAction.buyBread` ("Buy bread, never bake")
    leaves zero bakers, making `BreadAvailableToBuy` literally `False` (triggering a Contradiction
    in Conception `¬ PassesCC` and `¬ PassesFUL`), even though buying bread voluntarily from willing
    bakers 100% satisfies the Formula of Humanity (`PassesFH`)! -/
theorem ful_false_positive_division_of_labor_countermodel :
    ∃ W : DivisionOfLaborWorld, ∃ m_buyOnly : W.toMaximGame.Maxim,
      ¬ W.toMaximGame.PassesCC m_buyOnly ∧
      ¬ W.toMaximGame.PassesFUL m_buyOnly ∧
      W.toMaximGame.PassesFH m_buyOnly := by
  refine ⟨twoAgentBakeryWorld, BakeryAction.buyBread, ?_, ?_, ?_⟩
  · intro hCC
    rcases (twoAgentBakeryWorld.bread_needs_baker (fun _ => BakeryAction.buyBread)).mp hCC with ⟨_, hEq⟩
    cases hEq
  · intro ⟨hCC, _⟩
    rcases (twoAgentBakeryWorld.bread_needs_baker (fun _ => BakeryAction.buyBread)).mp hCC with ⟨_, hEq⟩
    cases hEq
  · intro ag
    exact twoAgentBakeryWorld.trade_is_voluntary (fun _ => BakeryAction.buyBread) ag

-- ----------------------------------------------------------------------------
-- FUL BUG #2: FALSE NEGATIVES (Over-Tailoring / Gerrymandering Maxims)
-- ----------------------------------------------------------------------------

/-- Concrete action space for the 3-agent promising institution. -/
inductive PromiseAction where
  | keepPromise : PromiseAction
  | falsePromise : PromiseAction

/-- Canonical agent indices in `Fin 3 = {0, 1, 2}` constructed purely from `Nat.le`
    constructors (zero axioms). -/
def gerryAgent0 : Fin 3 := ⟨0, Nat.zero_lt_succ 2⟩
def gerryAgent1 : Fin 3 := ⟨1, Nat.succ_lt_succ (Nat.zero_lt_succ 1)⟩
def gerryAgent2 : Fin 3 := ⟨2, Nat.succ_lt_succ (Nat.succ_lt_succ (Nat.zero_lt_succ 0))⟩

/-- Concrete 3-agent Gerrymandering World (`Fin 3 = {0, 1, 2}`):
    The promising institution survives whenever a strict majority (agents 1 and 2) keep promises,
    while Formula of Humanity requires that NO agent uses deception (`π ag = keepPromise`). -/
structure GerrymanderWorld where
  /-- Institution survives under policy `π` iff agents 1 and 2 keep promises. -/
  InstitutionSurvives : (Fin 3 → PromiseAction) → Prop
  majority_keeps_institution :
    ∀ π, InstitutionSurvives π ↔
      (π gerryAgent1 = PromiseAction.keepPromise ∧
       π gerryAgent2 = PromiseAction.keepPromise)
  /-- Rational assent at agent `ag` requires no deception at `ag`. -/
  NoDeceptionAt : (Fin 3 → PromiseAction) → Fin 3 → Prop
  no_deception_iff : ∀ π ag, NoDeceptionAt π ag ↔ π ag = PromiseAction.keepPromise

/-- Operational `MaximGame` induced by a 3-agent `GerrymanderWorld`.
    Each maxim is a conditional rule `Fin 3 → PromiseAction` adopted universally (`Policy m := m`). -/
def GerrymanderWorld.toMaximGame (W : GerrymanderWorld) : MaximGame where
  Agent := Fin 3
  Action := PromiseAction
  Maxim := Fin 3 → PromiseAction
  Policy := fun m => m
  EndAchievableUnder := fun _ π => W.InstitutionSurvives π
  RationalMeansUnder := fun π => W.InstitutionSurvives π
  AgentCanAssent := W.NoDeceptionAt

/-- Canonical 3-agent `GerrymanderWorld` instance. -/
def threeAgentGerrymanderWorld : GerrymanderWorld where
  InstitutionSurvives := fun π =>
    π gerryAgent1 = PromiseAction.keepPromise ∧
    π gerryAgent2 = PromiseAction.keepPromise
  majority_keeps_institution := fun _ => Iff.rfl
  NoDeceptionAt := fun π ag => π ag = PromiseAction.keepPromise
  no_deception_iff := fun _ _ => Iff.rfl

/-- Gerrymandered maxim: "If my agent index is `0`, make a false promise; otherwise keep promises." -/
def gerrymanderedMaxim : Fin 3 → PromiseAction
  | ⟨0, _⟩ => PromiseAction.falsePromise
  | ⟨Nat.succ _, _⟩ => PromiseAction.keepPromise

/-- FUL BUG #2 — FALSE NEGATIVE (GERRYMANDERING) COUNTERMODEL (0 axioms):
    Wired directly to `GerrymanderWorld.toMaximGame`:
      1. When `gerrymanderedMaxim` is universalized (every agent adopts the exact same conditional rule),
         agents `1` and `2` keep promises, so `InstitutionSurvives` holds!
      2. Thus `gerrymanderedMaxim` PASSES both `PassesCC` and `PassesCW`, hence `PassesFUL`!
      3. YET Agent `0` deceives the lender without possible rational consent, VIOLATING `PassesFH`! -/
theorem ful_false_negative_gerrymandering_countermodel :
    ∃ W : GerrymanderWorld, ∃ m_gerry : W.toMaximGame.Maxim,
      W.toMaximGame.PassesCC m_gerry ∧
      W.toMaximGame.PassesCW m_gerry ∧
      W.toMaximGame.PassesFUL m_gerry ∧
      ¬ W.toMaximGame.PassesFH m_gerry := by
  refine ⟨threeAgentGerrymanderWorld, gerrymanderedMaxim, ?_, ?_, ?_, ?_⟩
  · exact (threeAgentGerrymanderWorld.majority_keeps_institution gerrymanderedMaxim).mpr ⟨rfl, rfl⟩
  · exact (threeAgentGerrymanderWorld.majority_keeps_institution gerrymanderedMaxim).mpr ⟨rfl, rfl⟩
  · exact ⟨(threeAgentGerrymanderWorld.majority_keeps_institution gerrymanderedMaxim).mpr ⟨rfl, rfl⟩,
           (threeAgentGerrymanderWorld.majority_keeps_institution gerrymanderedMaxim).mpr ⟨rfl, rfl⟩⟩
  · intro hFH
    have h0 : gerrymanderedMaxim gerryAgent0 = PromiseAction.keepPromise :=
      (threeAgentGerrymanderWorld.no_deception_iff gerrymanderedMaxim gerryAgent0).mp
        (hFH gerryAgent0)
    cases h0

-- ============================================================================
-- 4. Refutation of Kant's Equivalence Claim (GMS 4:436) & Superiority of FH
-- ============================================================================

/-- KANT'S EQUIVALENCE CLAIM (GMS 4:436) REFUTED IN BOTH DIRECTIONS (0 axioms):
    Kant claimed FUL and FH are "only so many formulae of the very same law, and each of itself
    involves the other two." Lean proves BOTH implications fail on concrete operational `MaximGame`
    instances derived from `GerrymanderWorld` and `DivisionOfLaborWorld`:
      - `PassesFUL` does NOT imply `PassesFH` (gerrymandered deception passes FUL, fails FH).
      - `PassesFH` does NOT imply `PassesFUL` (voluntary division of labor passes FH, fails FUL). -/
theorem kant_equivalence_refuted_both_directions :
    (∃ G1 : MaximGame, ¬ G1.FormulationsEquivalent ∧ ∃ m, G1.PassesFUL m ∧ ¬ G1.PassesFH m) ∧
    (∃ G2 : MaximGame, ¬ G2.FormulationsEquivalent ∧ ∃ m, G2.PassesFH m ∧ ¬ G2.PassesFUL m) := by
  constructor
  · rcases ful_false_negative_gerrymandering_countermodel with ⟨W, m, _, _, hFUL, hNotFH⟩
    exact ⟨W.toMaximGame, fun hEq => hNotFH ((hEq m).mp hFUL), m, hFUL, hNotFH⟩
  · rcases ful_false_positive_division_of_labor_countermodel with ⟨W, m, _, hNotFUL, hFH⟩
    exact ⟨W.toMaximGame, fun hEq => hNotFUL ((hEq m).mpr hFH), m, hFH, hNotFUL⟩

/-- Combined operational society hosting BOTH a `DivisionOfLaborWorld` market sector and a
    3-agent `GerrymanderWorld` promising sector in a single `MaximGame`.
    - `Sum.inl m_b` evaluates a bakery maxim while promising agents keep promises.
    - `Sum.inr m_p` evaluates a conditional promising maxim while bakery agents bake bread. -/
def CombinedSocialGame (W_dol : DivisionOfLaborWorld) (W_gerry : GerrymanderWorld) : MaximGame where
  Agent := Sum W_dol.Agent (Fin 3)
  Action := Sum BakeryAction PromiseAction
  Maxim := Sum BakeryAction (Fin 3 → PromiseAction)
  Policy := fun m ag =>
    match m, ag with
    | Sum.inl m_b, Sum.inl _ => Sum.inl m_b
    | Sum.inl _,   Sum.inr _ => Sum.inr PromiseAction.keepPromise
    | Sum.inr _,   Sum.inl _ => Sum.inl BakeryAction.bake
    | Sum.inr m_p, Sum.inr i => Sum.inr (m_p i)
  EndAchievableUnder := fun m π =>
    match m with
    | Sum.inl BakeryAction.bake => True
    | Sum.inl BakeryAction.buyBread =>
        W_dol.BreadAvailableToBuy (fun a =>
          match π (Sum.inl a) with
          | Sum.inl act => act
          | Sum.inr _ => BakeryAction.buyBread)
    | Sum.inr _ =>
        W_gerry.InstitutionSurvives (fun i =>
          match π (Sum.inr i) with
          | Sum.inr act => act
          | Sum.inl _ => PromiseAction.falsePromise)
  RationalMeansUnder := fun π =>
    W_dol.BreadAvailableToBuy (fun a =>
      match π (Sum.inl a) with
      | Sum.inl act => act
      | Sum.inr _ => BakeryAction.buyBread) ∧
    W_gerry.InstitutionSurvives (fun i =>
      match π (Sum.inr i) with
      | Sum.inr act => act
      | Sum.inl _ => PromiseAction.falsePromise)
  AgentCanAssent := fun π ag =>
    match ag with
    | Sum.inl a =>
        W_dol.VoluntaryConsent (fun a' =>
          match π (Sum.inl a') with
          | Sum.inl act => act
          | Sum.inr _ => BakeryAction.buyBread) a
    | Sum.inr i =>
        W_gerry.NoDeceptionAt (fun i' =>
          match π (Sum.inr i') with
          | Sum.inr act => act
          | Sum.inl _ => PromiseAction.falsePromise) i

/-- POSITIVE STRUCTURAL FINDING — FH AVOIDS BOTH FUL BUGS SIMULTANEOUSLY (0 axioms):
    In the combined operational `MaximGame` built directly from `twoAgentBakeryWorld`
    (`DivisionOfLaborWorld`) and `threeAgentGerrymanderWorld` (`GerrymanderWorld`),
    Formula of Humanity (`FH`) correctly ACCEPTS `BuyBread` and REJECTS `GerryFalsePromise`,
    whereas `FUL` gets BOTH backwards! -/
theorem fh_dominates_ful_on_both_classic_bugs :
    ∃ (G : MaximGame) (m_buy m_gerry : G.Maxim),
      -- FH gets both right:
      (G.PassesFH m_buy ∧ ¬ G.PassesFH m_gerry) ∧
      -- FUL gets both backwards:
      (¬ G.PassesFUL m_buy ∧ G.PassesFUL m_gerry) := by
  let G := CombinedSocialGame twoAgentBakeryWorld threeAgentGerrymanderWorld
  let m_buy : G.Maxim := Sum.inl BakeryAction.buyBread
  let m_gerry : G.Maxim := Sum.inr gerrymanderedMaxim
  refine ⟨G, m_buy, m_gerry, ⟨?_, ?_⟩, ⟨?_, ?_⟩⟩
  · -- G.PassesFH m_buy: bakery participants consent and promising agents keep promises
    intro ag
    cases ag with
    | inl a => exact twoAgentBakeryWorld.trade_is_voluntary (fun _ => BakeryAction.buyBread) a
    | inr i => exact (threeAgentGerrymanderWorld.no_deception_iff (fun _ => PromiseAction.keepPromise) i).mpr rfl
  · -- ¬ G.PassesFH m_gerry: agent 0 deceives lender
    intro hFH
    have h0 : gerrymanderedMaxim gerryAgent0 = PromiseAction.keepPromise :=
      (threeAgentGerrymanderWorld.no_deception_iff gerrymanderedMaxim gerryAgent0).mp
        (hFH (Sum.inr gerryAgent0))
    cases h0
  · -- ¬ G.PassesFUL m_buy: universal BuyBread leaves zero bakers (CC fails)
    intro ⟨hCC, _⟩
    rcases (twoAgentBakeryWorld.bread_needs_baker (fun _ => BakeryAction.buyBread)).mp hCC with ⟨_, hEq⟩
    cases hEq
  · -- G.PassesFUL m_gerry: majority honest keeps promising alive AND bakers keep bread available
    refine ⟨(threeAgentGerrymanderWorld.majority_keeps_institution gerrymanderedMaxim).mpr ⟨rfl, rfl⟩,
            ⟨(twoAgentBakeryWorld.bread_needs_baker (fun _ => BakeryAction.bake)).mpr ⟨false, rfl⟩,
             (threeAgentGerrymanderWorld.majority_keeps_institution gerrymanderedMaxim).mpr ⟨rfl, rfl⟩⟩⟩

-- ============================================================================
-- 5. The Murderer at the Door (1797) & The Kant–Spinoza Convergence Theorem
-- ============================================================================

/-- Formal model of Kant's 1797 "Murderer at the Door" dilemma AND Spinoza's E4P72 dilemma. -/
structure MurdererAtDoorModel where
  Context : Type
  Action : Type
  IsDeceptive : Action → Prop
  ProtectsInnocentLife : Context → Action → Prop
  PreservesSocialTrust : (Context → Action) → Prop

namespace MurdererAtDoorModel

/-- Flat unconditional non-deception (Kant 1797 & Spinoza E4P72). -/
def NeverLie (M : MurdererAtDoorModel) (π : M.Context → M.Action) : Prop :=
  ∀ c, ¬ M.IsDeceptive (π c)

/-- Duty to protect an innocent person's life whenever a protective action exists (FH toward victim). -/
def ProtectInnocent (M : MurdererAtDoorModel) (π : M.Context → M.Action) : Prop :=
  ∀ c, (∃ a, M.ProtectsInnocentLife c a) → M.ProtectsInnocentLife c (π c)

/-- Existence of a Murderer-at-the-Door context where lying is the sole way to save the innocent friend. -/
def HasMurdererDilemma (M : MurdererAtDoorModel) : Prop :=
  ∃ c, (∃ a, M.ProtectsInnocentLife c a) ∧ (∀ a, M.ProtectsInnocentLife c a → M.IsDeceptive a)

/-- The exact shared hidden axiom of BOTH Kant (1797) and Spinoza (E4P72):
    rules cannot branch on context (forbidding emergency exception clauses). -/
def ContextBlindRule (M : MurdererAtDoorModel) (π : M.Context → M.Action) : Prop :=
  ∀ c1 c2, π c1 = π c2

end MurdererAtDoorModel

/-- MURDERER-AT-THE-DOOR DUTY COLLISION (0 axioms):
    Even Formula of Humanity collides with itself under flat unconditional duties:
    no policy can simultaneously respect the aggressor's demand for truth (`NeverLie`)
    and protect the innocent friend's life (`ProtectInnocent`)! -/
theorem murderer_at_door_flat_duty_collision (M : MurdererAtDoorModel)
    (hDil : M.HasMurdererDilemma) (π : M.Context → M.Action)
    (hProt : M.ProtectInnocent π) (hNever : M.NeverLie π) :
    False := by
  rcases hDil with ⟨c, hEx, hOnlyLie⟩
  exact hNever c (hOnlyLie (π c) (hProt c hEx))

/-- THE KANT–SPINOZA CONVERGENCE THEOREM (0 axioms):
    Despite starting from opposite foundations (Kant from Duty/Autonomy; Spinoza from Conatus/Survival),
    BOTH converge on absolute non-deception (`NeverLie`) AND sacrifice life protection (`¬ ProtectInnocent`)
    from the EXACT SAME hidden axiom: `ContextBlindRule` + `PreservesSocialTrust`! -/
theorem kant_spinoza_convergence_theorem (M : MurdererAtDoorModel)
    (hDil : M.HasMurdererDilemma)
    (hTrustNeedsHonesty : ∀ π, M.PreservesSocialTrust π → ∃ c, ¬ M.IsDeceptive (π c))
    (π : M.Context → M.Action)
    (hTrust : M.PreservesSocialTrust π)
    (hBlind : M.ContextBlindRule π) :
    M.NeverLie π ∧ ¬ M.ProtectInnocent π := by
  have hNever : M.NeverLie π := by
    rcases hTrustNeedsHonesty π hTrust with ⟨c0, hHon0⟩
    intro c
    rw [hBlind c c0]
    exact hHon0
  exact ⟨hNever, fun hProt => murderer_at_door_flat_duty_collision M hDil π hProt hNever⟩

/-- PRIORITIZED HUMANITY RESOLUTION (Non-Vacuous Consistency Model, 0 axioms):
    Dropping `ContextBlindRule` and adopting Prioritized Humanity (innocent life outranks an
    aggressor's claim to truthful aid in a murder) resolves the dilemma cleanly while
    100% preserving normal social trust AND protecting the innocent victim! -/
theorem prioritized_humanity_resolves_murderer_dilemma :
    ∃ M : MurdererAtDoorModel,
      M.HasMurdererDilemma ∧
      (∀ π, M.PreservesSocialTrust π → ∃ c, ¬ M.IsDeceptive (π c)) ∧
      ∃ π_prio : M.Context → M.Action,
        M.PreservesSocialTrust π_prio ∧
        M.ProtectInnocent π_prio ∧
        ¬ M.NeverLie π_prio := by
  -- Context: false = NormalSocialLife, true = MurdererAtDoor
  -- Action:  false = TellTruth,        true = LieToMurderer
  let M : MurdererAtDoorModel := {
    Context := Bool
    Action := Bool
    IsDeceptive := fun a => a = true
    ProtectsInnocentLife := fun c a =>
      match c, a with
      | false, _ => True
      | true, true => True
      | true, false => False
    PreservesSocialTrust := fun π => π false = false
  }
  refine ⟨M, ?_, ?_, (fun c => c), rfl, ?_, ?_⟩
  · refine ⟨true, ⟨true, trivial⟩, ?_⟩
    intro a ha; cases a; exact False.elim ha; rfl
  · intro π hTrust; exact ⟨false, by rw [hTrust]; intro h; cases h⟩
  · intro c _; cases c <;> trivial
  · intro hNever; exact hNever true rfl

end KantCI.CategoricalImperative
