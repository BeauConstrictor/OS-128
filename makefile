# Directories
SRC_DIR := distro
BIN_DIR := bin

# Tools
ASM_COMPILER := ./vasm6502_oldstyle
FS_TOOL := ./fs128-tool

# Files
ASM_FILES := $(wildcard $(SRC_DIR)/*.asm)
NON_ASM_FILES := $(filter-out $(ASM_FILES), $(wildcard $(SRC_DIR)/*))
ASM_OUTPUTS := $(patsubst $(SRC_DIR)/%.asm,$(BIN_DIR)/%,$(ASM_FILES))

# Default target
all: $(BIN_DIR)/distro

# Ensure bin dir exists
$(BIN_DIR):
	mkdir -p $(BIN_DIR)

# Copy non-asm files
$(BIN_DIR)/%: $(SRC_DIR)/%
	@cp $< $@

# Compile .asm files
$(BIN_DIR)/%: $(SRC_DIR)/%.asm | $(BIN_DIR)
	$(ASM_COMPILER) -dotdir -esc -Fbin $< -o $@

# Final distro packaging
$(BIN_DIR)/distro: $(ASM_OUTPUTS) $(NON_ASM_FILES:%=$(BIN_DIR)/%) | $(BIN_DIR)
	# Build list of files excluding bin/bootloader
	FILES=$(filter-out $(BIN_DIR)/bootloader,$(BIN_DIR)/*) ; \
	$(FS_TOOL) $$FILES -b $(BIN_DIR)/bootloader -o $@

# Clean
.PHONY: clean
clean:
	rm -rf $(BIN_DIR)/*
