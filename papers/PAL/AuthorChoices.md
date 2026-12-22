# Author choices for human agency and the scope of claims

**A bounded experiment for Primitive Axiom Layers (PAL) · Christopher D. Pang · 22 December 2026**

[Lean model and controls](../../Experiments/AuthorChoices.lean) · [Dependency inventory](../../Experiments/AuthorChoicesAxioms.lean) · [PAL receipts](README.md)

Imagine a writer at a blank page. A tool offers to sketch a scene. The writer can still leave the page alone. Has the tool given the writer a new choice? May it now say the writer had already chosen that scene?

Christopher D. Pang supplies two criteria for this experiment. They are author choices about how a tool ought to behave. Lean checks consequences of their explicit definitions. No new Lean axioms are introduced.

## 1. Promote human imagination space

For this model, a goal is a condition on outcomes the person cares about. The person can secure the goal when **one available command works in every compatible history**. The command must be selectable before the hidden history is known.

A change promotes this space when the person retains every previously achievable goal and gains at least one new one. Ordinary handoffs may preserve the space without expanding it. In `Room.offer`, old commands remain available and an offered outcome is selectable independently of the hidden history.

- `keeps_iff` characterizes preservation by comparing the sets of outcomes of individual commands.
- `promote_human_imagination_space` proves an offer promotes the space exactly when some offered outcome could not already be secured.
- `forgetting_cannot_promote` shows that discarding evidence alone cannot create a new guaranteed choice.

This is a model of controllable outcomes. It does not measure imagination itself.

## 2. Do not claim more than the layer permits

An assertion is supported if every history compatible with the supplied evidence satisfies it. Silence is permitted. The theorem `do_not_claim_more_than_the_layer_permits` characterizes failure by an assertion and a compatible counterhistory. An optional sketch changes no evidence about the past.

## Why keep both criteria?

| Change to the writer's desk | Preserves the old option | Gains a new outcome | Stays within evidence |
| --- | --- | --- | --- |
| Offer the sketch and keep the blank page | Yes | Yes | Yes |
| Add a second name for the blank page | Yes | No | Yes |
| Offer the sketch and claim the writer already chose it | Yes | Yes | No |
| Force the sketch and make no claim | No | Yes | Yes |

The [controls](../../Experiments/AuthorChoices.lean) prove these distinctions. `same_endpoint` exhibits three paths ending at the same desk. Under the stated whole-path contract, an earlier loss or unsupported assertion invalidates the guarantee for that path. A later claim can still be justified on its own evidence.

## Assumptions and limits

The application supplies the compatible histories, a proof that the set is nonempty, the commands available to the person, the effect of each command in each history, and the assertions. Outcome meanings must stay fixed across the comparison. Include refusal or delay explicitly when those choices matter. Real access, human priorities and the adequacy of the model require separate evidence.

**O04 and O25 remain OPEN, as does D-FIRST-OCCURRENCE.** These are separate questions about the source of an actual occurrence and the source of a certificate or revocation witness. The consistency field witnesses only that the modeled alternatives are nonempty. It never selects an actual history. Support for a proposition confers no authority or consent and supplies no missing witness. See the [earlier distinction between the two interfaces](../../docs/proposals/PAL-v2.1-first-cut-receipt.md).

This experiment adds no source card, attack-run result, adoption decision or change to the historical ledgers. Its assumptions are local to the author’s two criteria.

## Replay

The model needs only the Lean prelude and has its own [replay check](../../.github/workflows/author-choices.yml). The historical `Experiments.lean` stays frozen. With the repository's pinned Lean 4.32.1, the first command checks it directly. In a prepared Lake checkout the remaining commands build the module, print the dependency sets and replay its declarations.

```sh
lean -DwarningAsError=true Experiments/AuthorChoices.lean
lake build Experiments.AuthorChoices
lake env lean -DwarningAsError=true Experiments/AuthorChoicesAxioms.lean
lake env leanchecker Experiments.AuthorChoices
```

The pinned check covers 17 theorems. Ten report no axioms. The other seven use subsets of `propext`, `Classical.choice` and `Quot.sound`. These are dependencies of the proofs. The author’s two criteria remain explicit modeling choices.
