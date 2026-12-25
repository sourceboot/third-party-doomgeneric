# What this was built from

**doomgeneric:** `https://github.com/ozkl/doomgeneric`, commit
`dcb7a8dbc7a16ce3dda29382ac9aae9d77d21284` (2026-04-12). GitHub's archive of that commit,
`https://github.com/ozkl/doomgeneric/archive/dcb7a8dbc7a16ce3dda29382ac9aae9d77d21284.tar.gz`, was
3,090,406 bytes with sha256 `1bd3f7f26220494159a38d71f2847ec81b58d6bbd7c7c8d81b08993018001148`.
`source/` holds 179 of its files, each byte-identical: `LICENSE`, `README.md`, `README.TXT`, and
under `doomgeneric/` the `Makefile.linuxvt`, the 82 `.c` files it names and the 93 headers they
include. The rest of that commit is not here, because the build does not read it.

**The compiler:** zig 0.17.0 (`zig cc`), Homebrew's build for Apple silicon, over Homebrew's LLVM and LLD 22.1.8.

    zig sha256 9fb480d3398506f5e2bef77f175766a8de0ee191dbdfbfb0c117a1150f141c91

That is the sha256 of the file `bin/zig`. The official zig 0.17.0 from ziglang.org also builds
doomgeneric, but its program is not the same bytes (16 bytes shorter when measured, 2026-12-22).

**The library source built in:** musl and zig's own runtime, from that zig's folder, in
`runtime.tar.xz` under `zig-0.17.0/`.
