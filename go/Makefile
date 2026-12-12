# Build dependencies
GO = tinygo
WASM_OPT = wasm-opt

# Set EXAMPLE to the name of a directory under examples, for example:
#   make EXAMPLE=pix
EXAMPLE ?=

EXAMPLES := $(patsubst examples/%/main.go,%,$(wildcard examples/*/main.go))
CARTS := $(patsubst cart/%/main.go,%,$(wildcard cart/*/main.go))
SOURCE := $(if $(EXAMPLE),./examples/$(EXAMPLE),./cart/$(CART))
OUTPUT := build/$(if $(EXAMPLE),$(EXAMPLE),$(CART)).wasm

# Whether to build for debugging instead of release
DEBUG = 0

# Compilation flags
GOFLAGS = -target ./target.json -panic trap
ifeq ($(DEBUG), 1)
	GOFLAGS += -opt 1
else
	GOFLAGS += -opt z -no-debug
endif

# wasm-opt flags
WASM_OPT_FLAGS = -Oz --zero-filled-memory --strip-producers --enable-bulk-memory

all:
	@if [ ! -f "$(SOURCE)/$(if $(EXAMPLE),$(EXAMPLE),$(CART)).go" ]; then \
		echo "Example '$(EXAMPLE)' was not found (expected $(SOURCE)/$(if $(EXAMPLE),$(EXAMPLE),$(CART)).go)." >&2; \
		exit 1; \
	fi
	@mkdir -p build
	$(GO) build $(GOFLAGS) -o $(OUTPUT) $(SOURCE)
ifneq ($(DEBUG), 1)
ifeq (, $(shell command -v $(WASM_OPT)))
	@echo Tip: $(WASM_OPT) was not found. Install it from binaryen for smaller builds!
else
	$(WASM_OPT) $(WASM_OPT_FLAGS) $(OUTPUT) -o $(OUTPUT)
endif
endif

# Keep short targets such as `make pix` for every discovered example.
$(EXAMPLES):
	@$(MAKE) --no-print-directory EXAMPLE=$@ all

$(CARTS):
	@$(MAKE) --no-print-directory CART=$@ all

.PHONY: all clean $(EXAMPLES) $(CARTS)
clean:
	rm -rf build
