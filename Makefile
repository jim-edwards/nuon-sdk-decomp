# Checks the libraries against the original SDK, and scans programs for
# library code. See README.md.
#
#   NUON_SDK   clone of https://github.com/cubanismo/nuon-sdk (full history)
#   NUON_REF   reference trees made by tools/setup-ref.sh
#   NUON_UPSTREAM  newlib and gcc sources unpacked by tools/fetch-upstream.sh
#   NUON_LLVM  checkout of https://github.com/jim-edwards/nuon-llvm
#   OFFICIAL_ZIP  optional: NUON_Tech_Data.zip, for the developer SDK's
#                 libraries in the game scan
#   GAMES      programs (nuon.run or .cof) to scan, from your own discs

NUON_SDK ?= ../nuon-sdk
NUON_REF ?= ref
NUON_UPSTREAM ?= upstream
NUON_LLVM ?= ../nuon-llvm
OFFICIAL_ZIP ?=
GAMES ?=

PYTHON ?= python3
LIBMATCH = $(PYTHON) $(NUON_LLVM)/utils/nuon-libmatch.py \
	--sdk $(NUON_SDK) --ref $(NUON_REF)/vmlabs --upstream $(NUON_UPSTREAM)
SIGSCAN = $(PYTHON) $(NUON_LLVM)/utils/nuon-sigscan.py \
	$(if $(wildcard $(NUON_REF)/official),--libs official=$(NUON_REF)/official) \
	--libs sdk2=$(NUON_REF)/vmlabs/lib \
	--libs linux-sdk=$(NUON_REF)/linux-sdk \
	--libs extra=$(NUON_REF)/extra

.PHONY: all ref upstream status games

all: status

ref:
	tools/setup-ref.sh $(NUON_SDK) $(NUON_REF) $(OFFICIAL_ZIP)

upstream:
	tools/fetch-upstream.sh $(NUON_UPSTREAM)

# Rebuild every library member that has source; write docs/status.md.
status:
	@mkdir -p build
	$(LIBMATCH) --json build/status.json --markdown docs/status.md \
		libs/*.toml

# Find SDK library code in the GAMES; write docs/games.md.
games:
	@test -n "$(GAMES)" || { echo "set GAMES to the programs to scan"; exit 2; }
	@mkdir -p build
	$(SIGSCAN) --json build/games.json --markdown docs/games.md $(GAMES)
