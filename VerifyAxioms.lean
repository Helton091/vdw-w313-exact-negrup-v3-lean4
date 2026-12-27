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
public import W313Upper
public import W313Lower
public import W313Exact
public import Solution

/-!
# Complete Cross-Module Import Smoke Test & `#print axioms` Audit

Verifies that every pure-`Init` engine theorem, all 16 shard theorems, `NegRupV3.U13`,
`NegRupV3.L13`, and `NegRupV3.X13` depend strictly on `[propext]` alone, and that the
Mathlib bridge and `Green14.W_3_13` depend strictly on `[propext, Classical.choice, Quot.sound]`.
-/

#print axioms NegRupV3.reflect
#print axioms NegRupV3.red
#print axioms NegRupV3.mirror
#print axioms NegRupV3.stepSound
#print axioms NegRupV3.chunkSound
#print axioms NegRupV3.segSound
#print axioms NegRupV3.root
#print axioms NegRupV3.join
#print axioms NegRupV3.finish
#print axioms NegRupV3.sound
#print axioms NegRupV3.lower
#print axioms W313Shard00.shard_00
#print axioms W313Shard01.shard_01
#print axioms W313Shard02.shard_02
#print axioms W313Shard03.shard_03
#print axioms W313Shard04.shard_04
#print axioms W313Shard05.shard_05
#print axioms W313Shard06.shard_06
#print axioms W313Shard07.shard_07
#print axioms W313Shard08.shard_08
#print axioms W313Shard09.shard_09
#print axioms W313Shard10.shard_10
#print axioms W313Shard11.shard_11
#print axioms W313Shard12.shard_12
#print axioms W313Shard13.shard_13
#print axioms W313Shard14.shard_14
#print axioms W313Shard15.shard_15
#print axioms NegRupV3.reach_160_13
#print axioms NegRupV3.U13
#print axioms NegRupV3.L13
#print axioms NegRupV3.X13
#print axioms Green14.mem_guaranteeSet_of_unsat
#print axioms Green14.not_mem_guaranteeSet_of_valid
#print axioms Green14.W_eq_of_exact
#print axioms Green14.W_3_13_upper
#print axioms Green14.W_3_13_lower
#print axioms Green14.W_3_13
