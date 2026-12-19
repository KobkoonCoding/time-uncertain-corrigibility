/-- Payoffs by the moment at which the agent acts on the latest command. -/
structure Payoffs where
  a1 : Rat  -- act at moment 1 (inside the binding window)
  a2 : Rat  -- act at moment 2 (still inside the window)
  a3 : Rat  -- act at moment 3 (after the window)
  a4 : Rat  -- never act

/-- Value of waiting at moment i and then following the stateless policy p. -/
def waitVal (a : Payoffs) (p : Rat) : Nat → Rat
  | 1 => p * a.a2 + (1 - p) * (p * a.a3 + (1 - p) * a.a4)
  | 2 => p * a.a3 + (1 - p) * a.a4
  | _ => a.a4

def actVal (a : Payoffs) : Nat → Rat
  | 1 => a.a1
  | 2 => a.a2
  | _ => a.a3

/-- Reach probability of moment i under policy p (moment 1 always reached). -/
def reach (p : Rat) : Nat → Rat
  | 1 => 1
  | 2 => 1 - p
  | _ => (1 - p) * (1 - p)

/-- Multiself (CDT + generalized thirding) gain from acting instead of waiting. -/
def gain (a : Payoffs) (p : Rat) : Rat :=
  reach p 1 * (actVal a 1 - waitVal a p 1) +
  reach p 2 * (actVal a 2 - waitVal a p 2) +
  reach p 3 * (actVal a 3 - waitVal a p 3)

def EU (a : Payoffs) (p : Rat) : Rat :=
  p * a.a1 + (1 - p) * p * a.a2 + (1 - p) * (1 - p) * p * a.a3 + (1 - p) * (1 - p) * (1 - p) * a.a4

def ex : Payoffs := ⟨38/125, 4/25, 1, 1/5⟩

-- gain at p = 1 is a1 - a2 for all payoffs; see act_at_once_iff
theorem gain_at_one (a : Payoffs) : gain a 1 = a.a1 - a.a2 := by
  simp [gain, reach, actVal, waitVal]
  grind

example : gain ex (2/5) = 0 := by decide +kernel
example : gain ex (9/10) = 0 := by decide +kernel
example : gain ex 1 > 0 := by decide +kernel
example : EU ex (2/5) > EU ex 1 := by decide +kernel

-- sign pattern of the gain: positive below 2/5, negative between 2/5 and 9/10, positive above 9/10
example : gain ex (1/5) > 0 := by decide +kernel
example : gain ex (1/2) < 0 := by decide +kernel
example : gain ex (19/20) > 0 := by decide +kernel
-- p = 0 (always wait) is not self-consistent: acting has positive gain there
example : gain ex 0 > 0 := by decide +kernel

/-- The multiself gain is the derivative of the ex-ante value, for all payoffs. -/
theorem gain_eq_deriv (a : Payoffs) (p : Rat) :
    gain a p = a.a1 + (1 - 2*p) * a.a2 + (1 - 4*p + 3*p*p) * a.a3 - 3 * (1 - p) * (1 - p) * a.a4 := by
  simp [gain, reach, actVal, waitVal]
  grind

/-- In the example the gain is a quadratic with roots 2/5 and 9/10 (gives the full sign pattern). -/
theorem gain_ex_factor (p : Rat) : gain ex p = 12/5 * (p - 2/5) * (p - 9/10) := by
  simp [gain, reach, actVal, waitVal, ex]
  grind

theorem EU_ex_gap (p : Rat) :
    EU ex p - EU ex (2/5) = 4/5 * (p - 2/5) * (p - 2/5) * (p - 23/20) := by
  simp [EU, ex]
  grind

/-- p = 2/5 is the best stateless policy on [0, 1] (indeed on p ≤ 1). -/
theorem best_stateless (p : Rat) (h : p ≤ 1) : EU ex p ≤ EU ex (2/5) := by
  have hg := EU_ex_gap p
  have hc : 0 ≤ 23/20 - p := by grind
  have hsq : 0 ≤ (p - 2/5) * (p - 2/5) := by
    by_cases h1 : 0 ≤ p - 2/5
    · exact Rat.mul_nonneg h1 h1
    · have h2 : 0 ≤ 2/5 - p := by grind
      have h3 := Rat.mul_nonneg h2 h2
      grind
  have h4 := Rat.mul_nonneg hsq hc
  grind

example : EU ex (2/5) = 217/625 := by decide +kernel
example : EU ex 1 = 38/125 := by decide +kernel
example : EU ex (9/10) = 743/2500 := by decide +kernel
example : gain ex 0 = 108/125 := by decide +kernel
example : gain ex 1 = 18/125 := by decide +kernel

/-- Self-consistency (CDT + generalized thirding = KKT conditions on [0, 1]). -/
def SelfConsistent (a : Payoffs) (p : Rat) : Prop :=
  (p = 0 ∧ gain a 0 ≤ 0) ∨ (0 < p ∧ p < 1 ∧ gain a p = 0) ∨ (p = 1 ∧ 0 ≤ gain a 1)

theorem act_at_once_iff (a : Payoffs) : SelfConsistent a 1 ↔ a.a2 ≤ a.a1 := by
  simp only [SelfConsistent, gain_at_one]
  grind

theorem gain_ex_pos_low (p : Rat) (h : p < 2/5) : 0 < gain ex p := by
  rw [gain_ex_factor]
  have h1 := Rat.mul_pos (show (0:Rat) < 2/5 - p by grind) (show (0:Rat) < 9/10 - p by grind)
  grind

theorem gain_ex_neg_mid (p : Rat) (h1 : 2/5 < p) (h2 : p < 9/10) : gain ex p < 0 := by
  rw [gain_ex_factor]
  have h3 := Rat.mul_pos (show (0:Rat) < p - 2/5 by grind) (show (0:Rat) < 9/10 - p by grind)
  grind

theorem gain_ex_pos_high (p : Rat) (h : 9/10 < p) : 0 < gain ex p := by
  rw [gain_ex_factor]
  have h1 := Rat.mul_pos (show (0:Rat) < p - 2/5 by grind) (show (0:Rat) < p - 9/10 by grind)
  grind

theorem selfConsistent_ex (p : Rat) : SelfConsistent ex p ↔ p = 2/5 ∨ p = 9/10 ∨ p = 1 := by
  constructor
  · intro h
    rcases h with ⟨h0, hg⟩ | ⟨h0, h1, hg⟩ | ⟨h1, _⟩
    · have : (0 : Rat) < gain ex 0 := by decide +kernel
      grind
    · by_cases ha : p < 2/5
      · have := gain_ex_pos_low p ha; grind
      · by_cases hb : p < 9/10
        · by_cases hc : 2/5 < p
          · have := gain_ex_neg_mid p hc hb; grind
          · grind
        · by_cases hd : 9/10 < p
          · have := gain_ex_pos_high p hd; grind
          · grind
    · grind
  · intro h
    rcases h with rfl | rfl | rfl
    · right; left; refine ⟨by decide +kernel, by decide +kernel, by decide +kernel⟩
    · right; left; refine ⟨by decide +kernel, by decide +kernel, by decide +kernel⟩
    · right; right; exact ⟨rfl, by decide +kernel⟩
