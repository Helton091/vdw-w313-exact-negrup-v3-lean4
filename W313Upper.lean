module

public import NegRupEngineV3
public import W313States
public import W313Shard00
public import W313Shard01
public import W313Shard02
public import W313Shard03
public import W313Shard04
public import W313Shard05
public import W313Shard06
public import W313Shard07
public import W313Shard08
public import W313Shard09
public import W313Shard10
public import W313Shard11
public import W313Shard12
public import W313Shard13
public import W313Shard14
public import W313Shard15

@[expose] public section

/-!
# Complete 16-Shard Upper-Bound Refutation for `W(3, 13) <= 160`

Composes all 16 independent pure-`Init` shards (`1,863` blocks, `7,629,208` packed 24-bit
instructions, `1,648,371` leaves) to reach the empty stack and establish `∀ f, ¬ Valid 160 13 f`
under `[propext]` alone.
-/

namespace NegRupV3

open W313States

/-- Compositional reachability of the empty stack across all 16 shards (`1,863` blocks). -/
theorem reach_160_13 : Reach 160 13 [] :=
  let p00 : Reach 160 13 b00 := root (n := 160) (k := 13) (by decide)
  let p01 := W313Shard00.shard_00 p00
  let p02 := W313Shard01.shard_01 p01
  let p03 := W313Shard02.shard_02 p02
  let p04 := W313Shard03.shard_03 p03
  let p05 := W313Shard04.shard_04 p04
  let p06 := W313Shard05.shard_05 p05
  let p07 := W313Shard06.shard_06 p06
  let p08 := W313Shard07.shard_07 p07
  let p09 := W313Shard08.shard_08 p08
  let p10 := W313Shard09.shard_09 p09
  let p11 := W313Shard10.shard_10 p10
  let p12 := W313Shard11.shard_11 p11
  let p13 := W313Shard12.shard_12 p12
  let p14 := W313Shard13.shard_13 p13
  let p15 := W313Shard14.shard_14 p14
  W313Shard15.shard_15 p15

/-- Pure-`Init` upper bound: no 2-colouring of `{0, ..., 159}` avoids red 3-APs and blue 13-APs. -/
theorem U13 : ∀ f, ¬ Valid 160 13 f :=
  finish reach_160_13

end NegRupV3
