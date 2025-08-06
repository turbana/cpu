
BUILD_DIR	= build
BIN_DIR		= bin
CONFIG_DIR	= etc
DESIGN_DIR	= design
SCHEM_DIR	= $(DESIGN_DIR)/schem
# DOC_DIR needs to end in a / to not conflict with the 'doc' target
DOC_DIR		= doc/
VERILOG_DIR	= design/verilog
WF_DIR		= $(BUILD_DIR)/waveforms
ASM_DIR		= tests

FAILON		= $(BIN_DIR)/failon.sh
GNETLIST	= gnetlist
GAF		= gaf
IVERILOG	= iverilog
GTKWAVE		= gtkwave
GSCHEM		= gschem
ASM		= $(BIN_DIR)/asm
SIM		= $(BIN_DIR)/sim
SIM_TEST	= $(BIN_DIR)/simtest.py
PYTHON          = python3


ALL_BIN = test1
ALL_ASM = bigintadd bigintsub fib immediates macros pow testisa
ALL_SCHEMS = $(SCHEM_DIR)/*.sch
SCHEMS = $(filter-out $(wildcard $(SCHEM_DIR)/_*.sch),$(wildcard $(ALL_SCHEMS)))
DOC_SCHEMS = $(sort $(subst $(SCHEM_DIR),$(BUILD_DIR),$(SCHEMS)))
ALL_VERILOG = $(subst .sch,.v,$(DOC_SCHEMS))
# ALL_SCHEM_TESTS are populated in Makefile.deps
ALL_SCHEM_TESTS =
ALL_BIN_TESTS = $(addprefix $(BUILD_DIR)/,$(addsuffix .bin.test,$(ALL_BIN)))
ALL_ASM_TESTS = $(addprefix $(BUILD_DIR)/,$(addsuffix .o.test,$(ALL_ASM)))
ALL_INTEG_TESTS = $(addprefix $(BUILD_DIR)/,$(addsuffix .integ.test,$(ALL_ASM)))
ALL_TESTS = $(ALL_BIN_TESTS) $(ALL_ASM_TESTS) $(ALL_SCHEM_TESTS) integtestall

ASM_SOURCES = python-asm/asm.py python-asm/encoding.py python-asm/grammer.py python-asm/isa.py python-asm/macros.py python-asm/tokens.py
SIM_SOURCES = sim/cpu.py sim/listeners.py


.PHONY: clean help netlist testbench test testall protopcb doc wave renum renumall versions decode integtestall
.PRECIOUS: $(BUILD_DIR)/%.v $(BUILD_DIR)/tb_%.v $(BUILD_DIR)/%.sch $(BUILD_DIR)/test_% $(WF_DIR)/%.vcd $(BUILD_DIR)/%.o $(BUILD_DIR)/%.replay

# show 'make help' by default
help:

# generate dependencies
Makefile.deps: $(ALL_SCHEMS) $(BIN_DIR)/make_schem_dependencies.py $(BIN_DIR)/make_asm_dependencies.sh
	@$(PYTHON) $(BIN_DIR)/make_schem_dependencies.py $(VERILOG_DIR)/*.v $(ALL_SCHEMS) > $@
	@$(BIN_DIR)/make_asm_dependencies.sh $(ASM_DIR) $(BUILD_DIR) >> $@
-include Makefile.deps


# ##############################################################################
# MISC
# ##############################################################################

help:
	@echo "make target=foo nettest    -- run full netlist and testbench for foo"
	@echo "make target=foo netlist    -- generate netlist for foo"
	@echo "make target=foo testbench  -- generate testbench for foo"
	@echo "make simtestall            -- run all simulation tests"
	@echo "make nettestall            -- run full test against all schematics"
	@echo "make integtestall          -- run all integration tests"
	@echo "make testall               -- run all project tests"
	@echo "make doc                   -- generate documentation"
	@echo "make renum                 -- name all unset refdes (U?)"
	@echo "make renumall              -- overwrite all refdes"
	@echo "make versions              -- print versions of required programs"
	@echo "make decode                -- run decode searcher"
	@echo "make asm=foo tim           -- full tim integration run against $(ASM_DIR)/foo.asm"

netlist:	$(BUILD_DIR) $(BUILD_DIR)/$(target).v
testbench:	$(BUILD_DIR) $(BUILD_DIR)/tb_$(target).v
nettest:	$(BUILD_DIR) $(WF_DIR) clean_nettest $(WF_DIR)/$(target).vcd
nettestall:	$(BUILD_DIR) $(WF_DIR) $(ALL_SCHEM_TESTS)
testall:	$(BUILD_DIR) $(WF_DIR) $(ALL_TESTS)
simtestall:	$(BUILD_DIR) $(WF_DIR) $(ALL_ASM_TESTS)
doc:		$(DOC_DIR) $(DOC_DIR)/block_diagram.png $(DOC_DIR)/schematics.pdf

renum:
	@$(PYTHON) $(BIN_DIR)/refdes_renum.py $(ALL_SCHEMS)

renumall:
	@$(PYTHON) $(BIN_DIR)/refdes_renum.py --overwrite $(ALL_SCHEMS)

versions:
	@echo "gnetlist `$(GNETLIST) --version | head -n1 | cut -f2 -d' '`"
	@echo "iverilog `$(IVERILOG) -V 2>&1 | head -n1 | cut -f4 -d' '`"
	@echo "gaf      `$(GAF) --version | head -n1 | cut -f2 -d' '`"
	@echo "gschem   `$(GSCHEM) --version | head -n1 | cut -f2 -d' '`"
	@echo "gtkwave  `$(GTKWAVE) --version | head -n1 | cut -f3 -d' '`"
	@echo "python   `$(PYTHON) --version | cut -f2 -d' '`"

clean:
	@rm -rf -- $(BUILD_DIR)/* Makefile.deps

clean_nettest:
	@rm -f -- $(BUILD_DIR)/tim.bin $(BUILD_DIR)/tb_tim.v

wave: $(BUILD_DIR) $(WF_DIR) $(WF_DIR)/$(target).vcd
	@$(GTKWAVE) $(WF_DIR)/$(target).vcd $(CONFIG_DIR)/gtkwave/$(target).sav

decode:
	@$(PYTHON) $(BIN_DIR)/decode_search.py 1000

$(BUILD_DIR):
	@mkdir $(BUILD_DIR)

$(WF_DIR):
	@mkdir $(WF_DIR)

$(DOC_DIR):
	@mkdir $(DOC_DIR)

$(DOC_DIR)/%.png: $(DESIGN_DIR)/%.sch
	@echo "PNG     : $(@F)"
	@$(GAF) export --size=auto --color --output=$@ $^ 2>&1 | grep -v "^\*\* Message:" | sed '/^$$/d'

$(DOC_DIR)/schematics.pdf: $(DOC_SCHEMS)
	@echo "PDF     : $(@F)"
	@$(GAF) export --color --output=$@ $^ 2>&1 | grep -v "^\*\* Message:" | sed '/^$$/d'

integtestall:
	@for asm in $(ALL_ASM); do \
		echo "Int Test: $$asm"; \
		$(MAKE) --no-print-directory asm=$$asm target=tim nettest; \
	done


# ##############################################################################
# SCHEMATICS SPECIAL
# ##############################################################################

$(BUILD_DIR)/tb_tim.v: $(BUILD_DIR)/$(asm).replay
	@echo "Gen TB  : $(@F)"
	@$(PYTHON) $(BIN_DIR)/gen_test_bench_integ.py $< > $@

$(BUILD_DIR)/decode-test-cases.json: $(CONFIG_DIR)/decode.csv $(BUILD_DIR)/decode.log
	@echo "Gen Test: $(@F)"
	@$(PYTHON) $(BIN_DIR)/gen_decode_test_json.py $^ > $@

$(BUILD_DIR)/decode_decode.v: $(BUILD_DIR)/decode.log
	@echo "Gen Veri: $(@F)"
	@$(PYTHON) $(BIN_DIR)/gen_decode_verilog.py $^ > $@

$(BUILD_DIR)/decode.log: $(CONFIG_DIR)/decode.csv
	@echo "Decode  : $(@F)"
	@$(PYTHON) $(BIN_DIR)/decode_search.py --quiet 1

$(BUILD_DIR)/tim.bin: $(BUILD_DIR)/$(asm).o
	@echo "Gen Bin : $(asm).o"
	@$(PYTHON) $(BIN_DIR)/to_verilog_dump.py $^ > $@

tim: $(BUILD_DIR) $(WF_DIR) $(BUILD_DIR)/test_tim $(BUILD_DIR)/tim.bin
	@echo "Run TIM :"
	@$(BUILD_DIR)/test_tim


# ##############################################################################
# SCHEMATICS
# ##############################################################################

$(BUILD_DIR)/%.sch: $(SCHEM_DIR)/%.sch
	@echo "Fix Sch : $(@F)"
	@$(PYTHON) $(BIN_DIR)/fix_schematic.py $< $@

$(BUILD_DIR)/74%.v: $(BIN_DIR)/gen_gate.py $(CONFIG_DIR)/74-series-chips.json
	@echo "Gen Gate: $(@F)"
	@$(PYTHON) $(BIN_DIR)/gen_gate.py $(basename $(@F)) > $@

$(BUILD_DIR)/%.v: $(VERILOG_DIR)/%.v
	@echo "Copy    : $(@F)"
	@cp $^ $@

$(BUILD_DIR)/%.v: $(wildcard $(BUILD_DIR)/%.sch)
	@echo "Netlist : $(@F) ($(^F))"
	@$(GNETLIST) -g verilog $^ -o $@ 2>&1 | grep -v "^Loading schematic" | \
		grep -v "is not likely a valid Verilog identifier" | $(FAILON) '.*'
	@grep unconnected_pin $@ | cut -f2 -d' ' | $(FAILON) '.*'
	@echo "Fix Net : $(@F)"
	@$(PYTHON) $(BIN_DIR)/fix_netlist.py $@ $^

$(BUILD_DIR)/tb_%.v: $(BUILD_DIR)/%.v $(CONFIG_DIR)/test-cases.json
	@echo "Build TB: $(@F)"
	@$(PYTHON) $(BIN_DIR)/gen_test_bench.py $< > $@

$(BUILD_DIR)/test_%: $(BUILD_DIR)/%.v $(BUILD_DIR)/tb_%.v $(BUILD_DIR)/clock.v
	@echo "Cmpl TB : $(@F)"
	@$(IVERILOG) $^ -o $@ 2>&1 | $(FAILON) "error\|\(was already declared here\)"

$(WF_DIR)/%.vcd: $(BUILD_DIR)/test_%
	@echo "Run TB  : $(@F)"
	@$< 2>&1 | grep -v "^VCD info" | tee $(WF_DIR)/$(@F).log | $(FAILON) "FAILURE"


# ##############################################################################
# ASSEMBLER TESTS
# ##############################################################################

$(BUILD_DIR)/%.o: $(ASM_DIR)/%.asm $(ASM_SOURCES)
	@echo "Asm     : $(*F)"
	@$(ASM) $< $@

$(BUILD_DIR)/%.bin.test: $(ASM_DIR)/%.asm $(BUILD_DIR)/%.o $(SIM_SOURCES)
	@echo "Test Bin: $(@F)"
	@cat $< | egrep -o '; [ 01]* \|' | tr -d ' ;|' > $@.good
	@xxd -b -c 1 $(BUILD_DIR)/$*.o | cut -f2 -d' ' | sed 'N;s/\n//' > $@.check
	@diff -y $@.good $@.check | tr '\t' ' ' | grep -n ' | ' | sed 's/  */ /'
	@diff -q $@.good $@.check > /dev/null
	@touch $@

$(BUILD_DIR)/%.o.test: $(ASM_DIR)/%.asm $(BUILD_DIR)/%.o $(SIM_SOURCES) $(SIM_TEST)
	@echo "Test Asm: $(*F)"
	@$(SIM_TEST) $< $(BUILD_DIR)/$*.o
	@touch $@

$(BUILD_DIR)/%.replay: $(BUILD_DIR)/%.o
	@echo "Replay  : $(*F)"
	@$(SIM) $< --no-debugger --save-replay $@ --stop-clock 100000


# ##############################################################################
# STATIC DEPENDENCIES
# ##############################################################################

$(WF_DIR)/tim.vcd: $(BUILD_DIR)/tim.bin
$(BUILD_DIR)/tb_decode_decode.v: $(BUILD_DIR)/decode-test-cases.json
$(BUILD_DIR)/test_decode_decode: $(BUILD_DIR)/7408.v $(BUILD_DIR)/7474.v $(BUILD)/TC1232.v
