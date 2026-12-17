# QuectoC ExtOpt – Parts IV and V (do-while extension and optimization)

Compiler source folder: this folder (where `scanner.l` is). Run all commands here.

## Part A: `do { statements } while (condition);`
Changed compiler files (only these four):

| File | Change |
|------|--------|
| `scanner.l` | exact keyword `do` returns `KW_DO` (longer names such as `done`, `do2`, `double` stay identifiers) |
| `parser.y` | `%token KW_DO`; `KW_DO block KW_WHILE LPAREN condition RPAREN SEMICOLON` builds a `DoWhile` node with roles `body`, `condition` and calls `semantic_statement` |
| `semantic.c` | `DoWhile` uses the existing Boolean-condition rule; the body block's scope is closed before the condition is reduced |
| `codegen.c` | `do.body.N` → `do.cond.N`; `br i1 cond, label %do.body.N, label %do.end.N` (repeat edge back to the body) |

New examples: `examples/choose_factorials_do_while.qc` (only the k! loop changed, result 210) and
`examples/factorial_focus_do_while.qc` (k = 6, prints 720).

## Build and test (Linux or macOS)
Needs flex, Bison 3.8+, a C compiler and clang. On macOS: `brew install bison flex`
(the Makefile finds Homebrew's Bison automatically).
```bash
make          # build/quectoc
make test     # 18 tests: provided do-while tests, k = 0/1/6, own boundary tests, regressions
./build/quectoc --emit-llvm examples/factorial_focus_do_while.qc > build/f.ll
```

## Evidence (generated, kept separate from the sources)
`evidence/` was produced with `make evidence` (scripts/make_evidence.sh) on Ubuntu 24.04 x86-64
with LLVM 18.1.3 (`opt-18`, `llc-18`), gcc 13.3 and Graphviz. It needs an x86-64 Linux host;
do not regenerate it on a Mac. `evidence/commands.log` lists every command.

- `evidence/partA/`: numbered source, IR and x86 (`*.numbered.txt`), CFG (`.cfg.dot/.svg/.png`),
  annotated CFG (`.cfg.annotated.*`), native run, test log and per-test observations.
- `evidence/partB/` (loop choice: do-while, k = 6): `factorial.raw.ll`,
  `factorial.optimized.ll` from `opt-18 -S -passes='default<O1>' build/factorial.raw.ll -o build/factorial.optimized.ll`,
  both CFGs, both assemblies (identical `llc-18 -O0 -mtriple=x86_64-pc-linux-gnu -relocation-model=pic`),
  and both runs (720, exit 0).
