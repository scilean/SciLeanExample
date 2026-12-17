/-
Copyright (c) 2026 SciLean contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
/-!
Printing for the executables of the examples. Used by all of them, so it stays when a library's section is deleted.
-/

namespace SciLeanExample

/-- `x` in scientific notation, such as `2.220446e-16`. -/
def sci (x : Float) : String :=
  if x == 0 then "0" else
  let e := x.abs.log10.floor
  s!"{x / Float.pow 10 e}e{e.toInt64}"

end SciLeanExample
