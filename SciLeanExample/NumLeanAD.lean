/-
Copyright (c) 2026 SciLean contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import NumLeanAD
import SciLeanExample.Sci

/-!
# NumLeanAD

A gradient computed as a program, generic in the scalar. At a lawful real scalar it is NumLeanAD's
derivative `∇`, and at `ℝ` that is Mathlib's `gradient`. Put the cursor on an `#eval` to see its
result, or run `lake exe ad`.
-/

open NumLean NumLeanAD

namespace SciLeanExample

variable {R Rs : Type} [RealModelOps R Rs]
set_default_scalar R

/-- The gradient of `x ↦ ⟪x, A x⟫`, computed by reverse-mode AD. -/
def gradQuad {n : ℕ} (A : R^[n, n]) (x : R^[n]) : R^[n] :=
  ∇! (x' := x), x'.dot (A *ᵥ x')

/-- At a lawful real scalar it is NumLeanAD's derivative `∇`. -/
theorem gradQuad_spec [ToReal R] [LawfulRealModelOps R]
    {n : ℕ} (A : R^[n, n]) (x : R^[n]) :
    gradQuad A x = ∇ (x' := x), x'.dot (A *ᵥ x') := by
  unfold gradQuad
  conv => rhs; autodiff

/-- At `ℝ` that is Mathlib's `gradient`. -/
theorem gradQuad_real {n : ℕ} (A : ℝ^[n, n]) (x : ℝ^[n]) :
    gradQuad A x = gradient (fun x' => x'.dot (A *ᵥ x')) x := by
  rw [gradQuad_spec]
  apply ext_inner_right ℝ; intro dx
  have h :=
    (fderiv ℝ (fun x' : ℝ^[n] => x'.dot (A *ᵥ x')) x).hasAdjoint (𝕜 := ℝ)
  simp only [revFDeriv, h.adjoint, h.adjoint_inner_left, gradient,
    InnerProductSpace.toDual_symm_apply]
  simp

-- At Float64 it runs. For a symmetric `A` the gradient is `2 A x`.
def A : Float64^[2, 2] := ⊞[[2.0, 1], [1, 3]]

#eval gradQuad A ⊞[1.0, 1.0]

end SciLeanExample

open SciLeanExample in
/-- `lake exe ad [n]`: the gradient of `⟪x, A x⟫` for a symmetric `n × n` matrix `A` at Float64,
compared with `2 A x`. -/
def main (args : List String) : IO Unit := do
  let n := (args[0]? >>= String.toNat?).getD 1000
  let A : Float64^[n, n] := Tensor.ofFn fun ij =>
    1 / (1 + (ij.1.val.toFloat - ij.2.val.toFloat).abs)
  let x : Float64^[n] := Tensor.ofFn fun i => (i.val.toFloat / n.toFloat).sin
  let g := gradQuad A x
  let e := (2 : Float64) • (A *ᵥ x)
  IO.println s!"n = {n}, the gradient of ⟪x, A x⟫ at Float64"
  IO.println s!"  ‖∇ - 2 A x‖₂ / ‖2 A x‖₂ = {sci (‖g - e‖₂ / ‖e‖₂)}"
