# SciLeanExample

An example Lean project that uses the SciLean libraries. Fork it to start your own.

| library | what it is | example |
|---|---|---|
| [NumLean](https://github.com/scilean/NumLean) | multi-dimensional arrays; programs written once for ℝ, `Float64` and `Float32`, with proofs | `SciLeanExample/NumLean.lean` |
| [NumLeanOpenCL](https://github.com/scilean/NumLeanOpenCL) | NumLean's operations on a GPU | `SciLeanExample/NumLeanOpenCL.lean` |
| [NumLeanAD](https://github.com/scilean/LeanAD) | derivatives of NumLean programs | `SciLeanExample/NumLeanAD.lean` |
| [SciLean](https://github.com/scilean/SciLean) | numerical methods | `SciLeanExample/SciLean.lean` |

All of them are at version v4.37.0-rc2, the version of Lean they are built with.

## Requirements

- [elan](https://github.com/leanprover/elan), which installs the Lean version in `lean-toolchain`.
- An x86-64 CPU with FMA3 and a C compiler (`cc`).
- For NumLeanOpenCL, an OpenCL device with its driver (`libOpenCL.so`) and the OpenCL headers (`CL/cl.h`). PoCL
  makes the CPU an OpenCL device. See the requirements of
  [NumLeanOpenCL](https://github.com/scilean/NumLeanOpenCL#requirements).

## Build and run

```sh
git clone https://github.com/scilean/SciLeanExample
cd SciLeanExample
lake exe cache get    # downloads Mathlib already built
lake build            # builds the libraries and the examples
lake exe numlean      # rounding in a linear system, at Float64 and Float32
lake exe opencl       # the power iteration on the CPU and on the GPU
lake exe ad           # a gradient by reverse-mode AD
lake exe scilean      # a linear system solved by minimization with L-BFGS
```

The first build takes a while, because the libraries are built from source.

In an editor with the Lean extension, open a file in `SciLeanExample/`. Hovering a name shows its type and
documentation, and putting the cursor on an `#eval` shows its result.

## lakefile.lean or lakefile.toml

The project is configured by `lakefile.lean`. `lakefile_alt.toml` is the same setup in TOML, which is simpler
and enough for most projects. To use it, delete `lakefile.lean` and rename `lakefile_alt.toml` to
`lakefile.toml`. Lake reads one of the two, and `lakefile.lean` wins when both are present. A `lakefile.lean`
can also run Lean code, for instance to build C code of your own.

## Using only some of the libraries

Each library has its own section in the lakefile, with its `require` and its executable. To leave a library
out, delete its section and its file in `SciLeanExample/`, then run `lake update`, which also removes it from
`lake-manifest.json`. NumLean is used by all the others, so it stays, and so does `SciLeanExample/Sci.lean`, the printing
of numbers that all the executables use.

## Starting your own project

Rename the package in the lakefile, the folder `SciLeanExample/` and the `lean_lib` that builds it, then
replace the examples with your own code. Keep `moreLeancArgs` in the package, because NumLean needs these flags
in every package that uses it.

To move to a newer release, change the version in each `require` and in `lean-toolchain` to the new one, then run
`lake update`. The libraries are released together, with the same version.

## License

Apache 2.0, like the libraries.
