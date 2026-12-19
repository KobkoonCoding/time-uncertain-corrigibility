# Which command binds when an agent cannot tell how much time has passed?

A small, exact example about corrigibility and time.

## The question

In CAST 3b ("Being Present"), Max Harms proposes replacing the uniform average over
time-slices in his corrigibility measure with "a P distribution over times which is the AI's
best guess as to when it is". He also requires that, at moments the AI cannot tell apart,
"each action must come from the same distribution". In CAST 5 he asks: "Should we inject
entropy into the AI's distribution over what time it is when measuring its expected
corrigibility? If so, how much?" and "Am I implicitly picking a decision theory for the agent
in my formalism?"

An agent that cannot see a clock and uses one policy at moments it cannot tell apart faces an
imperfect-recall problem, like the absent-minded driver (Piccione and Rubinstein 1997). Its
credence about "now" depends on its own policy, so a policy that makes sense from the inside
is a fixed point. There can be more than one.

## The example

The binding command is Max Harms's example from a comment on Ben Saudek's post
"Why Should Corrigible Agents Favor the Present?" (27 August 2026): "Don't listen to what my
future self tells you. Buy apples no matter what." Here the command binds for a limited window.
Later the principal says: "Buy bananas."
The agent cannot tell which of three moments it is at. Moments 1 and 2 are inside the binding
window. Moment 3 is after it. At each moment the agent either acts on the latest command
(irreversible) or waits. It acts with the same probability p at every moment.

Values of acting at moment 1, 2, 3 and of never acting: a1 = 38/125, a2 = 4/25, a3 = 1, a4 = 1/5.
Acting after the window is best and acting inside it is poor. The sign of a1 − a2 decides the
case p = 1 (see below). We take a1 > a2, one case where this holds being a plan built on the
window that has advanced further by moment 2, so that breaking the window later undoes more.

We call a policy self-consistent when, with credence over moments proportional to how often
each is reached, the agent expects no gain from changing its action at the current moment only
(later moments keep the policy). This is causal decision theory with generalized-thirding
credences: Piccione and Rubinstein's modified multiself consistency, or action-optimality in
Aumann, Hart and Perry (1997). These policies are exactly the KKT points of the ex-ante value
on [0, 1] (Tewolde et al. 2023, Theorem 1); here the gain equals the derivative of that value.

## What the example shows

- Exactly three self-consistent policies exist: p = 2/5, p = 9/10 and p = 1.
  - p = 2/5: wait with probability 3/5 at each moment. This is the best stateless policy
    (value 217/625), yet it still acts inside the window with probability 16/25.
  - p = 1: act on the latest command at once, breaking the window (value 38/125).
  - p = 9/10 is unstable. (Stable means nearby policies return to it under the adjustment
    p′ = gain(p), which is gradient ascent on the ex-ante value. Best-response adjustment gives
    the same result. The basin of 2/5 is [0, 9/10) and the basin of 1 is (9/10, 1].)
- For any values, the gain from switching at p = 1 equals a1 − a2. So acting at once is
  self-consistent exactly when a1 ≥ a2, however valuable waiting out the window (a3) is.
  An agent that always acts at once is sure it is at the first moment, and it expects to act at
  once at the next moment. So waiting looks like acting late inside the window (a2). The value
  of outlasting the window never enters its comparison.
- The same holds with any number n ≥ 2 of moments that the agent cannot tell apart: only
  moments 1 and 2 enter the gain at p = 1. If the window has only one moment, a2 is already the
  after-window value, and acting at once is self-consistent only when acting inside the window
  is no worse than acting after it.

`lean/ThreeMoments.lean` proves these facts with the Lean 4 kernel, using core Lean only and
no `sorry`: the gain is the derivative of the ex-ante value for all payoffs; acting at once is
self-consistent exactly when a2 ≤ a1; in the example the self-consistent policies are exactly
2/5, 9/10 and 1; and 2/5 is the best stateless policy. `python/three_moments.py` computes the
same numbers with exact fractions, and `tests/` reproduces the two stable policies.

## What it does not show

- The multiplicity is known. Self-consistent policies under causal decision theory and
  generalized thirding are exactly the KKT points of the ex-ante value (Tewolde et al. 2023),
  so there can be several and they need not be optimal. The example only shows that this
  appears in a binding-command case that corrigibility cares about.
- With evidential decision theory and generalized double halving, a problem with one
  information set like this one has only ex-ante optimal equilibria (Tewolde et al. 2023,
  §4.2), so only p = 2/5 survives. In this example, which command binds depends on the
  decision rule. p = 1 is also a local maximum of the ex-ante value, so local optimisation of
  that value (for example, gradient ascent started above 9/10) can end there too.
- The payoffs treat the earlier binding command as authoritative (a precommitment, as in
  Ulysses and the sirens). CAST 3b's "Being Present" aims to make the agent pivot to present
  orders. Whether acting at once is the corrigible response depends on that choice, which the
  example does not settle.
- The payoffs are illustrative. The example says nothing about which rule trained language
  models follow. It does not use the corrigibility measure from CAST 3b, which its author has
  since withdrawn.

## Open questions

- Does adding uncertainty about the time ("entropy") remove the act-at-once fixed point, and how
  much is needed?
- Beyond a single information set, which credence and decision rules keep the best policy the
  only self-consistent one? (With one information set, EDT with generalized double halving
  already does.)
- What should the agent do when no new command arrives and it cannot tell silence from absence?

## Running

    lake build                                   # Lean 4, toolchain in lean-toolchain
    python python/three_moments.py
    python -m unittest discover -s tests

## References

- M. Piccione and A. Rubinstein (1997). On the interpretation of decision problems with imperfect recall. *Games and Economic Behavior* 20(1), 3–24. doi:10.1006/game.1997.0536
- R. J. Aumann, S. Hart and M. Perry (1997). The absent-minded driver. *Games and Economic Behavior* 20(1), 102–116.
- E. Tewolde, C. Oesterheld, V. Conitzer and P. W. Goldberg (2023). The computational complexity of single-player imperfect-recall games. *Proc. IJCAI-23*, 2878–2887. doi:10.24963/ijcai.2023/321
- M. Harms (2024). 3b. Formal (Faux) Corrigibility. https://www.lesswrong.com/posts/t8nXfPLBCxsqhbipp
- M. Harms (2024). 5. Open Corrigibility Questions. https://www.lesswrong.com/posts/wZjGLYp5WQwF8Y8Kk
- M. Harms (2025). Serious Flaws in CAST. https://www.lesswrong.com/posts/qgBFJ72tahLo5hzqy
- M. Harms (2026). Comment on B. Saudek, "Why Should Corrigible Agents Favor the Present?" https://www.lesswrong.com/posts/8Z4ajAi6CjBxZbGMK
