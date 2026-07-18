python3 coeffs_signal_gen.py

iverilog approach_1/PipelinedLowpass1.v approach_1/testbench1.v -o approach_1/filter_sim1
iverilog approach_2/PipelinedLowpass2.v approach_2/testbench2.v -o approach_2/filter_sim2
iverilog approach_3/PipelinedLowpass3.v approach_3/testbench3.v -o approach_3/filter_sim3

vvp approach_1/filter_sim1
vvp approach_2/filter_sim2
vvp approach_3/filter_sim3

cd approach_4
sed -i '/twentynm/d' fir_ip_core_sim/fir_ip_core_msim.tcl
sed -i '/stratix/d' fir_ip_core_sim/fir_ip_core_msim.tcl
sed -i '/arria/d' fir_ip_core_sim/fir_ip_core_msim.tcl

cd fir_ip_core_sim/
vsim -c -do "
	source fir_ip_core_msim.tcl; 
	design_com; 
	vlog -sv testbench4.v; 
	vsim -L cyclonev -L altera_mf -L lpm -L sgate -L altera -L altera_lnsim work.testbench4; 
	run -all; 
	quit
 "
cd ../..

python3 verify.py
