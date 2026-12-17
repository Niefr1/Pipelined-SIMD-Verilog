UVM_HOME ?= $(HOME)/tools/uvm/1800.2-2020.3.2/src
UVM_TESTNAME ?= alu_base_test
.PHONY: build run clean

WARN = -Wno-fatal -Wno-DECLFILENAME -Wno-CONSTRAINTIGN -Wno-MISINDENT -Wno-VARHIDDEN \
       -Wno-WIDTHTRUNC -Wno-WIDTHEXPAND -Wno-CASTCONST -Wno-UNDRIVEN -Wno-UNUSEDSIGNAL \
       -Wno-UNUSEDPARAM -Wno-SYMRSVDWORD -Wno-ZERODLY -Wno-CASEINCOMPLETE \
       -Wno-SIDEEFFECT -Wno-REALCVT -Wno-BLKSEQ -Wno-EOFNEWLINE

build:
	$(HOME)/tools/verilator-5.052/bin/verilator --binary -j 4 --timescale 1ns/1ns --top-module alu_tb_top \
		+define+UVM_NO_DPI +define+UVM_REPORT_DISABLE_FILE_LINE \
		+incdir+$(UVM_HOME) $(WARN) \
		$(UVM_HOME)/uvm_pkg.sv +incdir+tb/alu tb/common/simd_isa_pkg.sv tb/alu/alu_if.sv \
		tb/alu/alu_agent_pkg.sv tb/alu/alu_env_pkg.sv src/multimedia_alu.v tb/alu/alu_tb_top.sv \
		-o sim

run: build
	./obj_dir/sim +UVM_TESTNAME=$(UVM_TESTNAME)

clean:
	rm -rf obj_dir