# doomgeneric, built by SourceBoot

This is doomgeneric, a version of Doom's published source code that is easy to port, unmodified and
built by SourceBoot for its Kernel in Rust course, where a learner's own kernel runs it. **It is not the
makers' official build, and SourceBoot is not connected with doomgeneric's authors or with id
Software.** The makers' own page is https://github.com/ozkl/doomgeneric.

- **Version:** commit `dcb7a8dbc7a16ce3dda29382ac9aae9d77d21284`. No file of the makers' is changed.
- **The program:** `bin/doomgeneric`, in the release zip: a static x86-64 Linux program, 513,776 bytes, sha256
  `2c39dbdf976f82bf46816210f897ddd0206bf73eab2f594d88b25f1f4a0474a5`.
- **Licence:** GNU General Public License, version 2 or later, as its files say (`LICENSE`, the
  project's own file). Copyright id Software, Simon Howard and others; the source files name them.
  There is no warranty: see `LICENSE`.
- **No game data is here.** The program needs a data file, which this folder does not hold.

## What is here

| File | What it is |
|---|---|
| `LICENSE` | doomgeneric's licence |
| `source/` | the makers' files the build reads, as published (which ones: `PIN.md`) |
| `build.sh` | the script that built it |
| `runtime.tar.xz` | the source of the library code built into it: musl, and the parts of zig 0.17.0 |
| `licenses/` | the notices of those two libraries, also inside `runtime.tar.xz` |
| `PIN.md` | the exact versions and checksums of all of this |

`build.sh` was written by SourceBoot and is under the GNU General Public License, version 2. musl and zig
are under their own licences, in `licenses/`.

## Building it again

You need zig 0.17.0, tar, xz, python3 and objdump. Then:

    ./build.sh

It writes `bin/doomgeneric` and prints its sha256. With the compiler `PIN.md` names, the result is
the same file, byte for byte. The compiler itself is not in this folder.
