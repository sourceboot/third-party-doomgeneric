#!/usr/bin/env bash
# build.sh -- builds bin/doomgeneric from this folder: doomgeneric's Linux console port, unmodified.
#
# This script was written by SourceBoot and is under the GNU General Public License,
# version 2 (LICENSE).
#
#   ./build.sh                        build and check bin/doomgeneric
#   ZIG=/path/to/zig ./build.sh       use a zig that is not first on PATH
#   OBJDUMP=llvm-objdump ./build.sh   use another disassembler for the instruction check
#
# The compiler is zig 0.17.0 (PIN.md). The library source it builds into the program (musl, and
# zig's own) is taken from runtime.tar.xz when that file is here, as it is in a release; without
# it, from the zig that runs. Its caches are new each time, so nothing built earlier can get in.
set -euo pipefail

PIN=0.17.0
ZIG=${ZIG:-zig}
OBJDUMP=${OBJDUMP:-objdump}
HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)

die() { echo "build.sh: $*" >&2; exit 1; }

have=$("$ZIG" version 2>/dev/null || true)
[[ "$have" == "$PIN" ]] || die "zig $PIN is pinned (PIN.md); '$ZIG version' says '${have:-nothing}'"
for t in python3 tar "$OBJDUMP"; do
  command -v "$t" >/dev/null || die "'$t' is needed"
done

TMP=$(mktemp -d "${TMPDIR:-/tmp}/sboot-doomgeneric.XXXXXX")
trap 'rm -rf "${TMP:?}"' EXIT
export ZIG_GLOBAL_CACHE_DIR="$TMP/zig-cache" ZIG_LOCAL_CACHE_DIR="$TMP/zig-cache/local"
if [[ -f "$HERE/runtime.tar.xz" ]]; then
  tar -xJf "$HERE/runtime.tar.xz" -C "$TMP"
  export ZIG_LIB_DIR="$TMP/zig-$PIN/lib/zig"
  [[ -d "$ZIG_LIB_DIR/libc/musl" ]] || die "runtime.tar.xz has no zig-$PIN/lib/zig/libc/musl"
fi

# The files upstream's Makefile.linuxvt names on its SRC_DOOM line, in one zig cc call, with that
# makefile's defines. -g0 -s and -ffile-prefix-map keep this folder's own path out of the program
# (`__FILE__` in z_zone.h is then "w_wad.c"), so any folder gives the same bytes. The two compiler
# warnings it prints (p_maputl.c, r_segs.c) are upstream's.
mk=$HERE/source/doomgeneric/Makefile.linuxvt
dir=$HERE/source/doomgeneric
objs=$(sed -n 's/^SRC_DOOM *= *//p' "$mk")
[[ -n "$objs" ]] || die "no SRC_DOOM line in source/doomgeneric/Makefile.linuxvt"
files=()
for o in $objs; do files+=("$dir/${o%.o}.c"); done
"$ZIG" cc -target x86_64-linux-musl -static -O2 -DNORMALUNIX -DLINUX -DSNDSERV -D_DEFAULT_SOURCE \
  -g0 -s -ffile-prefix-map="$dir/=" -o "$TMP/doomgeneric" "${files[@]}"

# A static x86-64 Linux program a small kernel can load: ET_EXEC, no dynamic linker, the first
# segment at file offset 0 and address 0x1000000, at most one TLS segment, no undefined symbol.
python3 -I - "$TMP/doomgeneric" <<'PY'
import struct, sys
d = open(sys.argv[1], "rb").read()
def die(msg):
    print(f"build.sh: doomgeneric: {msg}", file=sys.stderr); sys.exit(1)
if d[:4] != b"\x7fELF" or d[4] != 2 or d[5] != 1: die("not a 64-bit little-endian ELF")
e_type, e_machine = struct.unpack_from("<HH", d, 16)
e_entry, e_phoff, e_shoff = struct.unpack_from("<QQQ", d, 24)
e_phentsize, e_phnum, e_shentsize, e_shnum = struct.unpack_from("<HHHH", d, 54)
if e_machine != 62: die(f"e_machine {e_machine}, not x86-64 (62)")
if e_type != 2: die(f"e_type {e_type}, not ET_EXEC (2)")
phs = [struct.unpack_from("<IIQQQQQQ", d, e_phoff + i * e_phentsize) for i in range(e_phnum)]
kinds = [p[0] for p in phs]
if 2 in kinds or 3 in kinds: die("has PT_DYNAMIC or PT_INTERP")
if kinds.count(7) > 1: die("has more than one PT_TLS")
loads = [p for p in phs if p[0] == 1]
if not loads or loads[0][2] != 0 or loads[0][3] != 0x1000000:
    die("first PT_LOAD is not file offset 0 at vaddr 0x1000000")
if not any(p[3] <= e_entry < p[3] + p[5] and p[1] & 1 for p in loads):
    die("e_entry is not inside an executable PT_LOAD")
for i in range(e_shnum):
    sh = struct.unpack_from("<IIQQQQIIQQ", d, e_shoff + i * e_shentsize)
    if sh[1] == 2:  # SHT_SYMTAB
        for j in range(1, sh[5] // 24):
            if struct.unpack_from("<IBBH", d, sh[4] + j * 24)[3] == 0: die("has an undefined symbol")
print(f"  doomgeneric: ET_EXEC entry={e_entry:#x} size={len(d)}")
PY
# No AVX: the kernel it was built for saves only the SSE registers.
"$OBJDUMP" -d "$TMP/doomgeneric" > "$TMP/disassembly"
[[ -s "$TMP/disassembly" ]] || die "$OBJDUMP printed nothing"
avx=$(grep -c -E '%ymm|%zmm|[[:space:]]v[a-z0-9]+[[:space:]]+[^#]*%xmm' "$TMP/disassembly" || true)
[[ "$avx" == 0 ]] || die "$avx AVX instruction lines; must be 0"

mkdir -p "$HERE/bin"
cp "$TMP/doomgeneric" "$HERE/bin/doomgeneric"
chmod 755 "$HERE/bin/doomgeneric"
python3 -I -c 'import hashlib, sys; print("  bin/doomgeneric sha256", hashlib.sha256(open(sys.argv[1], "rb").read()).hexdigest())' "$HERE/bin/doomgeneric"
