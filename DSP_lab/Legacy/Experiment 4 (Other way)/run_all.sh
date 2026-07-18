#!/bin/bash

matlab -batch "coeff_signal_gen"

DIRS=("approach_1" "approach_2" "approach_3")

FILENAMES=("lowpass_filter1.v" "lowpass_filter2.v" "lowpass_filter3.v")

TBS=("testbench1.v" "testbench2.v" "testbench3.v")

for i in {0..2}
do
    cd ${DIRS[$i]}
    
    iverilog -o filter_sim ${FILENAMES[$i]} ${TBS[$i]}
    
    vvp filter_sim
    
    cd ..
done

python3 verify.py