# ============================================================
# run.do — QuestaSim simulation script
# Project: AMBA APB Master Verification
# ============================================================

# Step 1: Create work library
vlib work
vmap work work

# Step 2: Compile
vlog -sv +cover +incdir+../tb ../rtl/apb_master.sv ../tb/testbench.sv

# Step 3: Simulate
vsim -coverage +UVM_TESTNAME=apb_test +UVM_VERBOSITY=UVM_MEDIUM work.top

# Step 4: Wave window
view wave

add wave -group "CLOCK_&_RESET" \
     /top/clk \
     /top/intf/rst

add wave -group "CPU_SIDE_INPUTS" \
     /top/intf/transfer \
      -radix hex /top/intf/addr \
     /top/intf/write \
     -radix hex /top/intf/wdata

add wave -group "APB_BUS_(MASTER DRIVES)" \
    /top/intf/psel \
    /top/intf/penable \
    /top/intf/pwrite \
    -radix hex /top/intf/paddr \
    -radix hex /top/intf/pwdata 

add wave -group "APB_BUS_(SLAVE DRIVES)" \
    /top/intf/pready \
    -radix hex /top/intf/prdata \
    /top/intf/pslverr

add wave -group "CPU_SIDE_OUTPUTS" \
     /top/intf/done \
     -radix hex /top/intf/rdata \
     /top/intf/slverr

add wave -group "DUT_INTERNAL" \
     /top/dut/state \
     -radix hex /top/dut/addr_lat \
     /top/dut/write_lat

# Step 5: Run
run -all

# Step 6: Zoom to fit
wave zoom full

# Step 7: Coverage report
coverage report -detail
coverage report -detail -output ../docs/coverage_report.txt

echo "============================================"
echo " SIMULATION COMPLETE"
echo " Scoreboard summary is in transcript above"
echo " Coverage saved to docs/coverage_report.txt"
echo "============================================"