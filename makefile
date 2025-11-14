run:
	iverilog -g2012 -o memory_sim ./sources_1/new/*.sv ./sources_1/new/*.v ./sim_1/new/test_bench.v
	vvp memory_sim
	gtkwave test_bench.vcd

clean:
	rm -rf memory_sim test_bench.vcd