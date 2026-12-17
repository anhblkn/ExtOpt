# QuectoC ExtOpt (Parts IV and V): build, tests and evidence.
# Run every command from this folder (the compiler source folder, where scanner.l is).
CC      ?= cc
CFLAGS  ?= -std=c11 -Wall -Wextra -O1
# macOS ships Bison 2.3; use Homebrew's Bison 3.8+ when it is installed.
BISON   ?= $(firstword $(wildcard /opt/homebrew/opt/bison/bin/bison /usr/local/opt/bison/bin/bison) bison)
FLEX    ?= flex
BUILD   := build
SRC     := ast.c ast_dot.c semantic.c semantic_dot.c codegen.c main.c

all: $(BUILD)/quectoc

$(BUILD)/parser.tab.c $(BUILD)/parser.tab.h: parser.y | $(BUILD)
	$(BISON) -Wall -d -o $(BUILD)/parser.tab.c parser.y

$(BUILD)/lex.yy.c: scanner.l $(BUILD)/parser.tab.h
	$(FLEX) -o $@ scanner.l

$(BUILD)/quectoc: $(BUILD)/parser.tab.c $(BUILD)/lex.yy.c $(SRC) *.h
	$(CC) $(CFLAGS) -I$(BUILD) -I. -o $@ $(BUILD)/parser.tab.c $(BUILD)/lex.yy.c $(SRC)

$(BUILD):
	mkdir -p $(BUILD)

test: all
	./tests/run_tests.sh

# Regenerates evidence/ (IR, CFG, x86, runs). Needs LLVM 18 and an x86-64 Linux host.
evidence: all
	./scripts/make_evidence.sh

clean:
	rm -rf $(BUILD) tests/observed

.PHONY: all test evidence clean
