run:
	verilator --binary --trace -Wall -Wno-EOFNEWLINE -Wno-UNUSEDSIGNAL -Wno-BLKSEQ --top-module tb src/*.v tb/*.v -o sim
	./obj_dir/sim
	gtkwave wave.vcd &