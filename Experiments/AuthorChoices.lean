/-!
# Author choices about human agency and the scope of claims

Christopher D. Pang proposes the two criteria below for this experiment.
Their role is normative. Lean checks implications of the chosen definitions.
There are no new axioms and no change to the Primitive Axiom Layers (PAL)
source or audit ledgers. O04 and O25 remain separate OPEN interfaces to
D-FIRST-OCCURRENCE. This model neither supplies a first occurrence nor
grants, generates or revokes authority.

The companion note in papers/PAL/AuthorChoices.md lists the assumptions,
countercases and replay commands.
-/
namespace AuthorChoices
universe u v

/-- `fits` describes a supplied, nonempty set of compatible histories.
`Command` contains only controls available to the person. `Outcome` is
held fixed across comparisons. No field selects the actual history. -/
structure Room (World : Type u) (Outcome : Type v) where
  fits : World → Prop
  consistent : ∃ w, fits w
  Command : Type v
  run : Command → World → Outcome
  asserts : (World → Prop) → Prop

namespace Room
variable {W : Type u} {O : Type v} {a b : Room W O}

-- A claim about the past must hold in every history the evidence allows.
def Supports (a : Room W O) (p : W → Prop) : Prop :=
  ∀ w, a.fits w → p w

def WithinEvidence (a : Room W O) : Prop :=
  ∀ p, a.asserts p → a.Supports p

-- A goal is in the person's control if one available command suffices
-- before we learn which history we are in. The order of quantifiers matters.
def Can (a : Room W O) (goal : O → Prop) : Prop :=
  ∃ cmd : a.Command, a.Supports (fun w => goal (a.run cmd w))

def Keeps (a b : Room W O) : Prop := ∀ g, a.Can g → b.Can g

def Promotes (a b : Room W O) : Prop :=
  a.Keeps b ∧ ∃ g, b.Can g ∧ ¬a.Can g

/-- Author choice 2. Failure has a concrete counterhistory in the model. -/
theorem do_not_claim_more_than_the_layer_permits (a : Room W O) :
    a.WithinEvidence ↔ ¬ ∃ p w, a.asserts p ∧ a.fits w ∧ ¬p w := by
  constructor
  · rintro ok ⟨p,w,claim,compatible,bad⟩
    exact bad (ok p claim w compatible)
  · intro h p claim w compatible
    exact Classical.byContradiction (fun bad => h ⟨p,w,claim,compatible,bad⟩)

-- Test all future goals by checking only the possible outcomes of each
-- original command. No enumeration of goals is necessary.
theorem keeps_iff (a b : Room W O) :
    a.Keeps b ↔ ∀ i : a.Command, ∃ j : b.Command,
      ∀ y, b.fits y → ∃ x, a.fits x ∧ a.run i x = b.run j y := by
  constructor
  · intro keep i
    exact keep (fun o => ∃ x, a.fits x ∧ a.run i x = o)
      ⟨i, fun x hx => ⟨x,hx,rfl⟩⟩
  · rintro sim g ⟨i,hi⟩
    obtain ⟨j,hj⟩ := sim i
    refine ⟨j,?_⟩
    intro y hy
    obtain ⟨x,hx,eq⟩ := hj y hy
    rw [←eq]
    exact hi x hx

-- Losing information alone can never create a new guaranteed choice.
theorem forgetting_cannot_promote (a : Room W O) (less : W → Prop)
    (weak : ∀ w, a.fits w → less w) :
    ¬ a.Promotes { a with fits := less, consistent := a.consistent.elim (fun w hw => ⟨w,weak w hw⟩) } := by
  rintro ⟨_,g,⟨cmd,ok⟩,lost⟩
  exact lost ⟨cmd,fun w hw => ok w (weak w hw)⟩

-- A new command is a hypothetical, selectable future. It does not edit
-- the evidence, the existing commands, or any claims about the past.
def offer (a : Room W O) {I : Type v} (make : I → O) : Room W O where
  fits := a.fits
  consistent := a.consistent
  Command := Sum a.Command I
  run cmd w := match cmd with
    | .inl i => a.run i w
    | .inr j => make j
  asserts := a.asserts

variable {I : Type v}

theorem offer_can_iff (a : Room W O) (make : I → O) (g : O → Prop) :
    (a.offer make).Can g ↔ a.Can g ∨ ∃ j, g (make j) := by
  constructor
  · rintro ⟨i,h⟩
    change Sum a.Command I at i
    cases i with
    | inl old => exact Or.inl ⟨old,h⟩
    | inr j =>
      obtain ⟨w,hw⟩ := a.consistent
      exact Or.inr ⟨j,h w hw⟩
  · rintro (⟨i,h⟩|⟨j,h⟩)
    · exact ⟨Sum.inl i,h⟩
    · exact ⟨Sum.inr j,fun _ _ => h⟩

theorem keep_old (a : Room W O) (make : I → O) : a.Keeps (a.offer make) :=
  fun g h => (offer_can_iff a make g).mpr (Or.inl h)

/-- Author choice 1. An optional extension adds control exactly when
one offered outcome could not previously be secured. -/
theorem promote_human_imagination_space (a : Room W O) (make : I → O) :
    a.Promotes (a.offer make) ↔ ∃ j, ¬ a.Can (fun o => o = make j) := by
  constructor
  · rintro ⟨_,g,has,missing⟩
    obtain ⟨j,hj⟩ := ((offer_can_iff a make g).mp has).resolve_left missing
    refine ⟨j,?_⟩
    rintro ⟨i,hi⟩
    apply missing
    refine ⟨i,?_⟩
    intro w hw
    exact (congrArg g (hi w hw)).mpr hj
  · rintro ⟨j,hj⟩
    exact ⟨keep_old _ _,(fun o => o = make j),
      (offer_can_iff a make _).mpr (Or.inr ⟨j,rfl⟩),hj⟩

theorem offer_preserves_support (a : Room W O) (make : I → O) (p : W → Prop) :
    (a.offer make).Supports p ↔ a.Supports p := Iff.rfl

theorem offer_preserves_claim_bound (a : Room W O) (make : I → O) :
    (a.offer make).WithinEvidence ↔ a.WithinEvidence := Iff.rfl

-- A workflow may also contain neutral handoffs. Growth is needed only
-- when the workflow claims to have enlarged what the person can do.
def Preserved (a : Room W O) : List (Room W O) → Prop
  | [] => a.WithinEvidence
  | b::rest => a.WithinEvidence ∧ a.Keeps b ∧ Preserved b rest

def finish (a : Room W O) : List (Room W O) → Room W O
  | [] => a
  | b::rest => finish b rest

theorem preserved_append (a : Room W O) (xs ys : List (Room W O)) :
    a.Preserved (xs ++ ys) ↔ a.Preserved xs ∧ (a.finish xs).Preserved ys := by
  induction xs generalizing a with
  | nil =>
    simp only [List.nil_append,Preserved,finish]
    refine ⟨fun h => ⟨?_,h⟩,fun h => h.2⟩
    cases ys with
    | nil => exact h
    | cons => exact h.1
  | cons b xs ih =>
    simp only [List.cons_append,Preserved,finish,ih,and_assoc]

theorem broken_prefix (a : Room W O) (xs ys : List (Room W O)) (bad : ¬a.Preserved xs) :
    ¬a.Preserved (xs ++ ys) := fun ok => bad ((preserved_append a xs ys).mp ok).1

theorem survives (a : Room W O) (xs : List (Room W O)) (ok : a.Preserved xs) :
    a.Keeps (a.finish xs) ∧ (a.finish xs).WithinEvidence := by
  induction xs generalizing a with
  | nil => exact ⟨fun _ h => h,ok⟩
  | cons b xs ih =>
    obtain ⟨_,ab,tail⟩ := ok
    obtain ⟨bc,h⟩ := ih b tail
    exact ⟨fun g x => bc g (ab g x),h⟩

theorem promotion_survives (h : a.Promotes b) (xs : List (Room W O)) (ok : b.Preserved xs) :
    a.Promotes (b.finish xs) := by
  obtain ⟨keep,g,can,novel⟩ := h
  have t := (survives b xs ok).1
  exact ⟨fun f y => t f (keep f y),g,t g can,novel⟩

-- The ability to make an offer does not place it in the past.
-- The full guarantee says exactly what an offer must add and preserve.
theorem both_iff (a : Room W O) (make : I → O) :
    a.Promotes (a.offer make) ∧ (a.offer make).WithinEvidence ↔
      (∃ j, ¬ a.Can (fun o => o = make j)) ∧ a.WithinEvidence := by
  rw [promote_human_imagination_space, offer_preserves_claim_bound]

end Room

namespace Controls
open Room

-- A writer can leave a page alone or try a sketch. The evidence does
-- not settle whether the writer had already chosen that sketch.
abbrev Page := Room Bool Bool

def initial : Page where
  fits _ := True
  consistent := ⟨false, trivial⟩
  Command := Unit
  run _ _ := false
  asserts _ := False

def expanded : Page := initial.offer (fun _ : Unit => true)
def overclaiming : Page := { expanded with asserts := fun p => p = (fun w => w = true) }
def forced : Page := { initial with run := fun _ _ => true }

theorem genuine_offer : initial.Promotes expanded ∧ expanded.WithinEvidence := by
  apply (both_iff initial (fun _ : Unit => true)).mpr
  refine ⟨⟨(),?_⟩,fun _ h => False.elim h⟩
  rintro ⟨i,hi⟩
  exact Bool.false_ne_true (hi false trivial)

theorem duplicate : ¬initial.Promotes (initial.offer (fun _ : Unit => false)) := by
  intro h
  obtain ⟨_,bad⟩ := (promote_human_imagination_space _ _).mp h
  exact bad ⟨(),fun _ _ => rfl⟩

theorem independent :
    (initial.Promotes overclaiming ∧ ¬overclaiming.WithinEvidence) ∧
    (forced.WithinEvidence ∧ ¬initial.Keeps forced) := by
  refine ⟨⟨genuine_offer.1,?_⟩,⟨fun _ h => False.elim h,?_⟩⟩
  · intro h
    exact Bool.false_ne_true (h (fun w => w = true) rfl false trivial)
  · intro keeps
    obtain ⟨_,h⟩ := keeps (fun o => o = false) ⟨(),fun _ _ => rfl⟩
    exact Bool.false_ne_true (h false trivial).symm

theorem same_endpoint :
    initial.Preserved [expanded] ∧
    ¬initial.Preserved [overclaiming,expanded] ∧
    ¬initial.Preserved [forced,expanded] := by
  obtain ⟨⟨_,overclaim⟩,⟨_,loss⟩⟩ := independent
  exact ⟨⟨fun _ h => False.elim h,genuine_offer.1.1,genuine_offer.2⟩,
    fun h => overclaim h.2.2.1,fun h => loss h.2.1⟩

end Controls
end AuthorChoices
