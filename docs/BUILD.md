# Build, launch, and installation

## Tested platform

The full build and tests were run on macOS ARM64 with Apple Clang 17, 16 GB RAM, 10 CPU cores, and approximately 475 GB free disk at inspection time. Linux and Windows are **untested** on this machine. The build scripts use POSIX shell tools; native Windows MSVC is not a tested build path.

## macOS

Install Xcode Command Line Tools, `make`, and a C/C++ toolchain. Rust is optional for the Rust smoke test.

```sh
cd IfElse-3GB
make full
make test-full
./build/ifelse-full
```

The simple launch command after building is:

```sh
./build/ifelse-full
```

`make full` produces both `build/ifelse-full` and `build/libifelse_catalog.dylib`. Keep those two files together. The launcher loads the complete catalog locally on demand; it does not download anything. From the project root, `make run-full` also checks the resumable build and then launches it.

For a compact development build without the large catalog:

```sh
make compact
./build/ifelse
```

To install the finished model for the current user, install the launcher and library into the same directory:

```sh
mkdir -p "$HOME/.local/lib/ifelse-3gb"
install -m 755 build/ifelse-full "$HOME/.local/lib/ifelse-3gb/ifelse-3gb"
install -m 644 build/libifelse_catalog.dylib "$HOME/.local/lib/ifelse-3gb/libifelse_catalog.dylib"
export PATH="$HOME/.local/lib/ifelse-3gb:$PATH"
```

Then run `ifelse-3gb`. If the files are placed elsewhere, set `IFELSE_CATALOG_PATH` to the library's full path.

## Linux — untested

The same POSIX build is expected to work with GCC or Clang, GNU make, `ld`, `xargs`, `find`, `sort`, `split`, `cksum`, and `cmp`. Install a C++17 compiler and the standard build tools using the distribution's package manager. Then run:

```sh
make full
make test-full
./build/ifelse-full
```

On Linux the catalog artifact is named `build/libifelse_catalog.so`; keep it beside the launcher or set `IFELSE_CATALOG_PATH`. This path has not been tested on Linux.

## Windows — untested

Native MSVC compilation and Windows dynamic loading are not provided or tested. The supplied full-build scripts require a POSIX environment. An MSYS2 MinGW shell is the closest untested option:

```sh
make full
make test-full
./build/ifelse-full.exe
```

Install the launcher and catalog library into the same directory after a successful build. A native Visual Studio project and Windows loader would need to be created and tested separately; do not treat these scripts as a verified Windows build.

## Resource-controlled full build

The full build compiles each generated module separately, with at most four concurrent compiler processes. A local probe of one module took about 0.5–0.8 seconds, used roughly 300 MB maximum RSS, and produced a 1.4 MB object. The build then combines objects in batches of 64 using `ld -r`. Completed module objects and batches are reused on the next invocation.

```sh
IFELSE_BUILD_JOBS=2 IFELSE_CATALOG_BATCH_SIZE=32 make full
```

Lower the job count or batch size if the machine has less RAM. The build writes temporary objects and executables beside their final outputs and renames them only after success. To discard only catalog build products while preserving the 3 GB source:

```sh
make clean-catalog
make full
```

The catalog library is large because it contains the complete generated catalog. The launcher is small, but both artifacts are needed at runtime. Check available disk space before building or installing. Source files, object files, link batches, the library, and release chunks can require several times the source size.

The final catalog link uses a bounds-checked function-pointer table and, on macOS, `-no_branch_islands`. This avoids Apple linker branch-island failures while preserving every generated if/else module and allowing indirect calls to modules throughout the large image.

## Chatbot catalog commands

Normal text responses include a result from the loaded full catalog when the full launcher is used. Every generated module can also be invoked directly:

```text
/catalog 0 42
/catalog 2381 42
/stats
```

`/stats` reports `catalog_mode=dynamic` and `catalog_modules=2382` for the complete build. The compact executable reports `catalog_mode=compact-stub` and does not pretend to contain the large catalog.

## Verification and benchmarks

```sh
make test-full
make bench-full
```

The full self-test executes every generated module through the dispatcher twice, checks known first and last module answers, and verifies that a chatbot reply contains the exact result of a direct catalog call. `make bench-full` measures launcher startup, first catalog load, warm response speed, catalog throughput, peak RSS, launcher/library sizes, and known-answer accuracy. Results are written to `benchmarks/full_results.txt`; the test log is `benchmarks/full_test_results.txt`.

After those checks pass, run `make package` to prepare release assets. Do not upload them without explicit approval.
