import NumLean

/-!
# NumLean

A function written once for any scalar type: at `ℝ` it is proved equal to Mathlib's definition, and
at `Float64` and `Float32` it runs. A theorem bounds how far a floating-point result is from the real
one. Put the cursor on an `#eval` to see its result, or run `lake exe numlean`.
-/

open NumLean

namespace SciLeanExample

/-- The relative residual `‖A v - b‖ / ‖b‖` of `v` as a solution of `A v = b`, for any scalar `R`. -/
def relResidual {R Rs : Type} [RealModelOps R Rs]
    {n m : ℕ} (A : R^[n, m]) (b : R^[n]) (v : R^[m]) : R :=
  ‖A *ᵥ v - b‖₂ / ‖b‖₂

/-- At `ℝ` it is `‖A v - b‖ / ‖b‖` with Mathlib's `Matrix` and `EuclideanSpace`. -/
theorem relResidual_real {n m : ℕ} (A : ℝ^[n, m]) (b : ℝ^[n]) (v : ℝ^[m]) :
    relResidual A b v =
      ‖A.toRealMatrix.toEuclideanLin v.toEuclidean - b.toEuclidean‖ /
        ‖b.toEuclidean‖ := by
  simp [relResidual, LawfulRNormInner.rnorm_eq_norm₂ (𝕜 := ℝ), norm₂_eq_norm,
    ← Tensor.Lemmas.norm_toEuclidean]
  congr 2; ext i; simp [Matrix.mulVec, dotProduct, ToReal.toReal]

-- At Float64 and Float32 it runs.
def A64 : Float64^[2, 2] := ⊞[[2.0, 1], [1, 3]]
def A32 : Float32^[2, 2] := ⊞[[2.0, 1], [1, 3]]

#eval (relResidual A64 ⊞[3.0, 5] ⊞[1.0, 1],
       relResidual A32 ⊞[3.0, 5] ⊞[1.0, 1])

open scoped Matrix.EntrywiseOrder

/-- At `Float64` each entry of `A v` is within `2⁻⁵⁰ (|A| |v|)ᵢ` of Mathlib's product over `ℝ`, plus
underflow (`underflowBound Float64 = 2⁻¹⁰⁷⁵`), unless it overflows. -/
theorem mulVec_error (A : Float64^[2, 2]) (v : Float64^[2]) (i : Fin 2)
    (h : ROps.IsFinite (A *ᵥ v)[i]) :
    |(A *ᵥ v).toRealVec i - A.toRealMatrix.mulVec v.toRealVec i| ≤
      |A.toRealMatrix|.mulVec |v.toRealVec| i / 2 ^ 50 +
        5 * underflowBound Float64 := by
  have hu := Float64.Lemmas.unitRoundoff_eq_two_zpow
  have hη := LawfulRoundingROps.underflowBound_nonneg (R := Float64)
  have hX : 0 ≤ |A.toRealMatrix|.mulVec |v.toRealVec| i := by
    simp [Matrix.mulVec, dotProduct]; positivity
  refine (Tensor.Lemmas.matVecMul_error_le A v i h ?_).trans ?_ <;>
    norm_num [hu, Rounding.GammaValid, Rounding.gamma,
      Rounding.gemvUnderflow]
  linarith

-- Over ℝ the first entry of `B w` is 10¹⁶ + ½. At Float64 the ½ is lost, which the theorem allows.
def B : Float64^[2, 2] := ⊞[[1e16, 1], [1, 1]]
def w : Float64^[2] := ⊞[1.0, 0.5]

#eval ((B *ᵥ w)[0] - 1e16, (B *ᵥ w)[1])

/-- `x` in scientific notation, such as `2.220446e-16`. -/
def sci (x : Float) : String :=
  if x == 0 then "0" else
  let e := x.abs.log10.floor
  s!"{x / Float.pow 10 e}e{e.toInt64}"

end SciLeanExample

open SciLeanExample in
/-- `lake exe numlean [n]`: the relative residual of the exact solution `v = (1, …, 1)` of an `n × n`
system, at `Float64` and at `Float32`. Over `ℝ` it is zero; what is left is rounding. -/
def main (args : List String) : IO Unit := do
  let n := (args[0]? >>= String.toNat?).getD 1000
  let a (i j : ℕ) : Float := 1 / (1 + (i.toFloat - j.toFloat).abs)
  -- b = A v, the row sums of A
  let b (i : ℕ) : Float := (List.range n).foldl (fun s j => s + a i j) 0
  let A64 : Float64^[n, n] := Tensor.ofFn fun ij => a ij.1.val ij.2.val
  let b64 : Float64^[n] := Tensor.ofFn fun i => b i.val
  let A32 : Float32^[n, n] := Tensor.ofFn fun ij => (a ij.1.val ij.2.val).toFloat32
  let b32 : Float32^[n] := Tensor.ofFn fun i => (b i.val).toFloat32
  IO.println s!"n = {n}, the relative residual of the exact solution"
  IO.println s!"  at Float64: {sci (relResidual A64 b64 (Tensor.ofFn fun _ => 1))}"
  IO.println s!"  at Float32: {sci (relResidual A32 b32 (Tensor.ofFn fun _ => 1)).toFloat}"
