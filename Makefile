# Checks the libraries against the original SDK, and scans programs for
# library code. See README.md.
#
#   NUON_SDK   clone of https://github.com/cubanismo/nuon-sdk (full history)
#   NUON_REF   reference trees made by tools/setup-ref.sh
#   NUON_UPSTREAM  newlib and gcc sources unpacked by tools/fetch-upstream.sh
#   OFFICIAL_ZIP  optional: NUON_Tech_Data.zip, for the developer SDK's
#                 libraries in the game scan
#   RELEASE1_EXE  optional: NUON_SDK.exe, the installer of SDK release 1,
#                 for make status-release1 and the game scan
#   GAMES      programs (nuon.run or .cof) to scan, from your own discs

NUON_SDK ?= ../nuon-sdk
NUON_REF ?= ref
NUON_UPSTREAM ?= upstream
OFFICIAL_ZIP ?=
RELEASE1_EXE ?=
GAMES ?=

PYTHON ?= python3
LIBMATCH = $(PYTHON) tools/nuon-libmatch.py \
	--sdk $(NUON_SDK) --ref $(NUON_REF)/vmlabs --upstream $(NUON_UPSTREAM)
SIGSCAN = $(PYTHON) tools/nuon-sigscan.py \
	$(if $(wildcard $(NUON_REF)/official),--libs official=$(NUON_REF)/official) \
	$(if $(wildcard $(NUON_REF)/release1),--libs release1=$(NUON_REF)/release1/vmlabs/lib) \
	--libs sdk2=$(NUON_REF)/vmlabs/lib \
	--libs linux-sdk=$(NUON_REF)/linux-sdk \
	--libs extra=$(NUON_REF)/extra

.PHONY: all ref upstream status status-release1 games

all: status

ref:
	tools/setup-ref.sh $(NUON_SDK) $(NUON_REF) "$(OFFICIAL_ZIP)" "$(RELEASE1_EXE)"

upstream:
	tools/fetch-upstream.sh $(NUON_UPSTREAM)

# Rebuild every library member that has source; write docs/status.md.
status:
	@mkdir -p build
	$(LIBMATCH) --json build/status.json --markdown docs/status.md \
		libs/*.toml

# The same for SDK release 1 (make ref with RELEASE1_EXE first), built with
# its llama and the sources as release 1 had them (src/<library>-release1);
# write docs/status-release1.md. It has no libsprite.
status-release1:
	@mkdir -p build
	$(PYTHON) tools/nuon-libmatch.py --sdk $(NUON_REF)/release1-sdk \
		--ref $(NUON_REF)/release1/vmlabs --upstream $(NUON_UPSTREAM) \
		--variant release1 \
		--json build/status-release1.json \
		--markdown docs/status-release1.md \
		$(filter-out libs/sprite.toml,$(wildcard libs/*.toml))
	sed -i '1s/$$/: SDK release 1/' docs/status-release1.md

# Find SDK library code in the GAMES; write docs/games.md.
games:
	@test -n "$(GAMES)" || { echo "set GAMES to the programs to scan"; exit 2; }
	@mkdir -p build
	$(SIGSCAN) --json build/games.json --markdown docs/games.md $(GAMES)
