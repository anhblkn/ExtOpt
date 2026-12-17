#!/usr/bin/env bash
# Part IV test runner. Each accepted program is compiled to LLVM IR with
# build/quectoc --emit-llvm, built natively with clang and run; its output and
# status are compared with the expected values. Each rejected program must
# give a nonzero compiler status, the expected diagnostic and NO LLVM IR.
# Observed files go to tests/observed/. Exit status 1 if any test fails.
cd "$(dirname "$0")/.." || exit 2
QC=build/quectoc
CLANG=${CLANG:-clang}
[ -x "$QC" ] || { echo "build first: make"; exit 2; }
OBS=tests/observed; rm -rf "$OBS"; mkdir -p "$OBS"
pass=0; fail=0; skip=0
have_clang=1; command -v "$CLANG" >/dev/null || have_clang=0

ok()   { echo "PASS  $1"; pass=$((pass+1)); }
bad()  { echo "FAIL  $1 ($2)"; fail=$((fail+1)); }

# accept NAME FILE EXPECTED-OUTPUT (all lines, \n separated)
accept() {
    local n=$1 f=$2 want=$3 o=$OBS/$1
    "$QC" --emit-llvm "$f" > "$o.ll" 2> "$o.err"; local s=$?
    echo "$s" > "$o.status"
    if [ "$s" -ne 0 ] || [ -s "$o.err" ] || [ ! -s "$o.ll" ]; then bad "$n" "compiler status $s"; return; fi
    if [ $have_clang -eq 0 ]; then echo "SKIP  $n (no clang: IR generated, not run)"; skip=$((skip+1)); return; fi
    "$CLANG" -Wno-override-module "$o.ll" -o "$o.exe" 2> "$o.clang" || { bad "$n" "clang failed"; return; }
    "$o.exe" > "$o.out"; local r=$?; echo "$r" > "$o.run_status"
    if [ "$r" -eq 0 ] && [ "$(cat "$o.out")" = "$(printf '%b' "$want")" ]; then ok "$n"; else bad "$n" "output/status"; fi
}
# reject NAME FILE EXPECTED-STATUS EXPECTED-STDERR
reject() {
    local n=$1 f=$2 st=$3 want=$4 o=$OBS/$1
    "$QC" --emit-llvm "$f" > "$o.ll" 2> "$o.err"; local s=$?
    echo "$s" > "$o.status"
    if [ "$s" -eq "$st" ] && [ ! -s "$o.ll" ] && [ "$(cat "$o.err")" = "$want" ]; then ok "$n"; else bad "$n" "status $s"; fi
}

# provided tests (tests/)
accept do_once               tests/do_once.qc              '1'
accept do_many               tests/do_many.qc              '3'
reject do_missing_semicolon  tests/do_missing_semicolon.qc 1 'PARSER_ERROR 3:1 syntax error'
reject do_scope_error        tests/do_scope_error.qc       1 'SEMANTIC_UNDECLARED local'
# focused factorial (examples/ and two k variants in tests/)
accept focus_k0              tests/focus_do_while_k0.qc    '1'
accept focus_k1              tests/focus_do_while_k1.qc    '1'
accept focus_k6              examples/factorial_focus_do_while.qc '720'
accept focus_while_k6        examples/factorial_focus_while.qc    '720'
accept focus_for_k6          examples/factorial_focus_for.qc      '720'
# own boundary tests
accept do_nested_labels      tests/do_nested_labels.qc     '12'
accept do_keyword_prefix     tests/do_keyword_prefix.qc    '5'
reject do_body_without_braces tests/do_body_without_braces.qc 1 'PARSER_ERROR 2:4 syntax error'
reject do_condition_without_comparison tests/do_condition_without_comparison.qc 1 'PARSER_ERROR 2:31 syntax error'
# regression: original examples unchanged
accept while_loop            examples/while_loop.qc        '3'
accept for_loop              examples/for_loop.qc          '3'
accept if_else               examples/if_else.qc           '12'
CHOOSE='CHOOSE USING THREE FACTORIALS\nn:\n10\nk:\n6\nn!:\n3628800\nk!:\n720\n(n-k)!:\n24\nDenominator k! * (n-k)!:\n17280\nChoose(n,k):\n210'
accept choose_original       examples/choose_factorials.qc          "$CHOOSE"
accept choose_do_while       examples/choose_factorials_do_while.qc "$CHOOSE"

echo "---- $pass passed, $fail failed, $skip skipped"
[ "$fail" -eq 0 ]
