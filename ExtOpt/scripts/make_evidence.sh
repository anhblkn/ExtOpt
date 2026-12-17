#!/usr/bin/env bash
# Regenerates evidence/ for Parts IV and V from the sources in this folder.
#   evidence/partA : focused do-while loop: numbered source and IR, CFG, x86, runs, tests
#   evidence/partB : original vs optimized module (opt default<O1>), CFGs, x86, runs
# Needs build/quectoc (make), LLVM 18 (opt-18, llc-18), Graphviz dot, and an
# x86-64 Linux host to link and run the x86 assembly (cc).
set -u
cd "$(dirname "$0")/.." || exit 2
OPT=${OPT:-opt-18}; LLC=${LLC:-llc-18}; CC=${CC:-cc}
# identical backend settings for every assembly in this script
LLCFLAGS="-O0 -mtriple=x86_64-pc-linux-gnu -relocation-model=pic --x86-asm-syntax=att"
SRC=examples/factorial_focus_do_while.qc
A=evidence/partA; B=evidence/partB
rm -rf evidence; mkdir -p "$A" "$B" build
log() { echo "$*" >> evidence/commands.log; echo "$*" >&2; }
run() { log "\$ $*"; "$@"; }

cfg() {   # cfg IR OUTPREFIX : CFG of @main as DOT, SVG and PNG
    local tmp; tmp=$(mktemp -d)
    cp "$1" "$tmp/in.ll"
    (cd "$tmp" && "$OPT" -passes=dot-cfg -disable-output in.ll 2>/dev/null)
    cp "$tmp/.main.dot" "$2.cfg.dot"; rm -rf "$tmp"
    dot -Tsvg "$2.cfg.dot" -o "$2.cfg.svg"; dot -Tpng -Gdpi=110 "$2.cfg.dot" -o "$2.cfg.png"
    log "\$ $OPT -passes=dot-cfg -disable-output $1   # -> $2.cfg.dot (.svg, .png via dot)"
}
native() {  # native IR OUTPREFIX : x86 assembly, link, run
    run "$LLC" $LLCFLAGS "$1" -o "$2.s"
    run "$CC" "$2.s" -o "$2.exe"
    "./$2.exe" > "$2.run.txt"; echo "exit status $?" >> "$2.run.txt"
    log "\$ ./$2.exe   # -> $(tr '\n' ' ' < "$2.run.txt")"
    rm -f "$2.exe"
}

log "# environment"; { uname -sm; "$OPT" --version | grep -m1 "LLVM version"; "$LLC" --version | grep -m1 "LLVM version"; "$CC" --version | head -1; dot -V 2>&1; } >> evidence/commands.log

# ---------------------------------------------------------------- Part A
log "# Part A: focused do-while loop ($SRC)"
nl -ba "$SRC" > "$A/factorial_focus_do_while.qc.numbered.txt"
run ./build/quectoc --emit-llvm "$SRC" > "$A/factorial_focus_do_while.ll"
nl -ba "$A/factorial_focus_do_while.ll" > "$A/factorial_focus_do_while.ll.numbered.txt"
run "$OPT" -passes=verify -disable-output "$A/factorial_focus_do_while.ll" && log "   verify: OK"
cfg "$A/factorial_focus_do_while.ll" "$A/factorial_focus_do_while"
python3 scripts/annotate_cfg.py "$A/factorial_focus_do_while.cfg.dot" "$A/factorial_focus_do_while.cfg.annotated.dot"
dot -Tsvg "$A/factorial_focus_do_while.cfg.annotated.dot" -o "$A/factorial_focus_do_while.cfg.annotated.svg"
dot -Tpng -Gdpi=110 "$A/factorial_focus_do_while.cfg.annotated.dot" -o "$A/factorial_focus_do_while.cfg.annotated.png"
log "\$ python3 scripts/annotate_cfg.py ...cfg.dot ...cfg.annotated.dot   # role labels added"
native "$A/factorial_focus_do_while.ll" "$A/factorial_focus_do_while"
nl -ba "$A/factorial_focus_do_while.s" > "$A/factorial_focus_do_while.s.numbered.txt"
run make -s test > "$A/tests.txt" 2>&1; tail -1 "$A/tests.txt" >> evidence/commands.log
for t in do_once do_many do_missing_semicolon do_scope_error focus_k0 focus_k1 focus_k6 choose_original choose_do_while; do
    for ext in status err out; do [ -f "tests/observed/$t.$ext" ] && cp "tests/observed/$t.$ext" "$A/test_$t.$ext"; done
done
diff "$A/test_choose_original.out" "$A/test_choose_do_while.out" > /dev/null && log "   choose original and do-while outputs identical"

# ---------------------------------------------------------------- Part B
log "# Part B: loop choice do-while ($SRC), k = 6"
run ./build/quectoc --emit-llvm "$SRC" > build/factorial.raw.ll
run "$OPT" -S -passes='default<O1>' build/factorial.raw.ll -o build/factorial.optimized.ll
for v in raw optimized; do
    run "$OPT" -passes=verify -disable-output "build/factorial.$v.ll" && log "   verify $v: OK"
    cp "build/factorial.$v.ll" "$B/"
    nl -ba "$B/factorial.$v.ll" > "$B/factorial.$v.ll.numbered.txt"
    cfg "$B/factorial.$v.ll" "$B/factorial.$v"
    native "$B/factorial.$v.ll" "$B/factorial.$v"
    nl -ba "$B/factorial.$v.s" > "$B/factorial.$v.s.numbered.txt"
done
log "# done"
