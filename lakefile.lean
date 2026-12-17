import Lake
open Lake DSL

/-
An example project that uses the SciLean libraries. Fork it to start your own.

`lakefile_alt.toml` is the same setup in TOML, which is enough for most projects. To use it, delete
this file and rename that one to `lakefile.toml`.

Each library has a section below with its `require` and the executable of its example. To leave a
library out, delete its section and its file in `SciLeanExample/`. NumLean is used by all the others,
so it stays.
-/

package SciLeanExample where
  -- NumLean's C compiler flags, which every package that uses NumLean needs. `-mfma` turns `fma` into
  -- one instruction; `-ffp-contract=off` keeps the compiler from fusing `a * b + c` into an `fma`,
  -- which would change the rounding that NumLean's proofs are about.
  moreLeancArgs := #["-mfma", "-ffp-contract=off"]

/-- The examples, one file per library in `SciLeanExample/`. -/
@[default_target]
lean_lib SciLeanExample where
  globs := #[.submodules `SciLeanExample]

-- NumLean: arrays and numerical code written once for ℝ, Float64 and Float32, with proofs.

require NumLean from git "https://github.com/scilean/NumLean.git" @ "v4.37.0-rc2"

/-- `lake exe numlean [n]` -/
lean_exe numlean where
  root := `SciLeanExample.NumLean

-- NumLeanOpenCL: NumLean's operations on a GPU, through OpenCL.

require NumLeanOpenCL from git "https://github.com/scilean/NumLeanOpenCL.git" @ "v4.37.0-rc2"

/-- `lake exe opencl [n] [steps]` -/
lean_exe opencl where
  root := `SciLeanExample.NumLeanOpenCL
  -- the OpenCL runtime is a native library, linked into the executable
  moreLinkLibs := #[`@NumLeanOpenCL/libNumLeanOpenCLNative]

-- NumLeanAD: derivatives of NumLean programs.

require NumLeanAD from git "https://github.com/scilean/NumLeanAD.git" @ "v4.37.0-rc2"

/-- `lake exe ad [n]` -/
lean_exe ad where
  root := `SciLeanExample.NumLeanAD

-- SciLean: numerical methods. Its example uses NumLeanAD for the gradient.

require SciLean from git "https://github.com/scilean/SciLean.git" @ "v4.37.0-rc2"

/-- `lake exe scilean [n]` -/
lean_exe scilean where
  root := `SciLeanExample.SciLean
