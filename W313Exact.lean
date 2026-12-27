module

public import NegRupEngineV3
public import W313Upper
public import W313Lower

@[expose] public section

/-!
# Pure-Init Exact Mixed van der Waerden Theorem `NegRupV3.Exact 160 13`

Combines the 16-shard upper-bound refutation `U13` and the explicit 159-point witness `L13`
into `NegRupV3.X13 : NegRupV3.Exact 160 13` with zero Mathlib dependencies and `[propext]`
as its sole foundational assumption.
-/

namespace NegRupV3

/-- Exact finite determination `W(3, 13) = 160` in pure `Init` (`[propext]` only). -/
theorem X13 : Exact 160 13 :=
  ⟨U13, R13.testBit, L13⟩

end NegRupV3
