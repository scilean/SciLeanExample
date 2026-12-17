/-
Copyright (c) 2026 SciLean contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import NumLeanOpenCL

/-!
# NumLeanOpenCL

The same generic definition runs on the CPU at `Float32` and on the GPU at `CL Float32`, where the
tensors live in device memory and NumLean's operations run as OpenCL kernels. Put the cursor on an
`#eval` to see its result, or run `lake exe opencl`. `NUMLEAN_OPENCL_DEVICE` selects the device.
-/

open NumLean

namespace SciLeanExample

variable {R Rs : Type} [RealModelOps R Rs]

/-- One step of the power iteration `x ↦ A x / ‖A x‖`, for any scalar `R`. -/
def step {n : ℕ} (A : R^[n, n]) (x : R^[n]) : R^[n] :=
  let y := A *ᵥ x
  ‖y‖₂⁻¹ • y

def M : Float32^[2, 2] := ⊞[[2.0, 1], [1, 3]]
def x : Float32^[2] := ⊞[1.0, 1]

-- On the CPU, at Float32.
#eval step M x

-- On the GPU, at CL Float32.
def Md : (CL Float32)^[2, 2] := Tensor.ofHost M
def xd : (CL Float32)^[2] := Tensor.ofHost x

#eval (Tensor.toHost (step Md xd) : Float32^[2])

/-- Runs `f ()`, and returns its result and the time it took in milliseconds. -/
def timed (f : Unit → α) : IO (α × Nat) := do
  let t0 ← IO.monoMsNow
  let a ← IO.lazyPure f
  return (a, (← IO.monoMsNow) - t0)

end SciLeanExample

open SciLeanExample in
/-- `lake exe opencl [n] [steps]`: the power iteration for an `n × n` matrix on the CPU and on the GPU.
`‖A x‖` estimates the largest eigenvalue of `A`. -/
def main (args : List String) : IO Unit := do
  let n := (args[0]? >>= String.toNat?).getD 2000
  let steps := (args[1]? >>= String.toNat?).getD 100
  let A : Float32^[n, n] := Tensor.ofFn fun ij =>
    (1 / (1 + (ij.1.val.toFloat - ij.2.val.toFloat).abs)).toFloat32
  let x : Float32^[n] := Tensor.ofFn fun _ => 1
  IO.println s!"power iteration, n = {n}, {steps} steps"
  let (xc, tc) ← timed fun _ => steps.repeat (step A) x
  IO.println s!"  CPU, Float32:    ‖A x‖ = {‖A *ᵥ xc‖₂} in {tc} ms"
  IO.println s!"  GPU: {← OpenCL.selectedDeviceName}"
  let Ad : (CL Float32)^[n, n] := Tensor.ofHost A
  let xd : (CL Float32)^[n] := Tensor.ofHost x
  -- one step first, so that the timing leaves out building the kernels
  let _ ← timed fun _ => (Tensor.toHost (step Ad xd) : Float32^[n])
  let (xg, tg) ← timed fun _ => (Tensor.toHost (steps.repeat (step Ad) xd) : Float32^[n])
  IO.println s!"  GPU, CL Float32: ‖A x‖ = {‖A *ᵥ xg‖₂} in {tg} ms"
