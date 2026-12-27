module

public import NegRupEngineV3

@[expose] public section

/-!
# Pure-Init Lower-Bound Witness for `W(3, 13) > 159`

Certifies the 29-red-vertex bitmask `R13` on `{0, ..., 158}` via `NegRupV3.lower` and
`decide +kernel`, depending strictly on `[propext]`.
-/

namespace NegRupV3

/-- Explicit red bitmask on `{0, ..., 158}` (`|R| = 29`) avoiding red 3-APs and blue 13-APs. -/
def R13 : Nat := 0x5012080040a0841011a0012040020b0440808214

/-- Pure-`Init` lower bound witness `Valid 159 13 R13.testBit`. -/
theorem L13 : Valid 159 13 R13.testBit :=
  lower (by decide) (by decide +kernel) (by decide +kernel)

end NegRupV3
