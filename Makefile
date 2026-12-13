YOSYS ?= yosys
NODE ?= node
NETLISTSVG ?= netlistsvg
DIAGRAM_DIR ?= doc/diagrams/netlist
DOXYGEN ?= doxygen
DOXYFILE ?= doc/Doxyfile
DOC_OUTPUT_DIR ?= doc/html
UV ?= uv
GHDL_FLAGS ?= --std=93 --ieee=synopsys -fexplicit --latches

VHDL_SOURCES := \
	src/types.vhd \
	src/alu.vhd \
	src/alu_ctrl.vhd \
	src/branch_cmp.vhd \
	src/ctrl.vhd \
	src/imm_gen.vhd \
	src/pc.vhd \
	src/ram.vhd \
	src/reg.vhd \
	src/rom.vhd \
	src/cpu.vhd

ENTITIES := alu alu_ctrl branch_cmp ctrl imm_gen pc ram reg rom
DIAGRAM_INPUTS := Makefile $(VHDL_SOURCES)
DIAGRAM_OUTPUTS := $(ENTITIES:%=$(DIAGRAM_DIR)/%.svg) $(DIAGRAM_DIR)/cpu.svg
NETLIST_OUTPUTS := $(ENTITIES:%=$(DIAGRAM_DIR)/%.json) $(DIAGRAM_DIR)/cpu.dot

.PHONY: all diagrams doc test clean

all: diagrams

diagrams: $(ENTITIES:%=$(DIAGRAM_DIR)/%.svg) $(DIAGRAM_DIR)/cpu.svg

doc: diagrams $(DOXYFILE) | $(DOC_OUTPUT_DIR)
	$(DOXYGEN) $(DOXYFILE)

test:
	$(UV) run python run.py

clean:
	rm -f $(DIAGRAM_OUTPUTS) $(NETLIST_OUTPUTS)
	rm -rf $(DOC_OUTPUT_DIR) vunit_out

$(DOC_OUTPUT_DIR):
	mkdir -p $@

$(DIAGRAM_DIR):
	mkdir -p $@

# netlistsvg's recursive layout needs a larger Node stack for the register file.
$(ENTITIES:%=$(DIAGRAM_DIR)/%.svg): $(DIAGRAM_DIR)/%.svg: $(DIAGRAM_INPUTS) | $(DIAGRAM_DIR)
	$(YOSYS) -m ghdl -p 'ghdl $(GHDL_FLAGS) $(GHDL_GENERIC_ARGS) $(VHDL_SOURCES) -e $*; prep -top $*; write_json -compat-int $(DIAGRAM_DIR)/$*.json'
	$(NODE) --stack-size=8192 "$$(command -v $(NETLISTSVG))" $(DIAGRAM_DIR)/$*.json -o $@

$(DIAGRAM_DIR)/ram.svg $(DIAGRAM_DIR)/rom.svg: GHDL_GENERIC_ARGS = -gsize=256

# Keep the CPU's hierarchy and glue logic visible; prep would prune this input-only top.
$(DIAGRAM_DIR)/cpu.svg: $(DIAGRAM_INPUTS) | $(DIAGRAM_DIR)
	$(YOSYS) -m ghdl -p 'ghdl $(GHDL_FLAGS) $(VHDL_SOURCES) -e cpu; hierarchy -top cpu; proc; select -module cpu; show -format svg -prefix $(DIAGRAM_DIR)/cpu'
