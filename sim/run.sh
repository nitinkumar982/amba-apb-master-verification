#!/usr/bin/env bash
# Run the UVM testbench in QuestaSim (batch mode) and write the coverage report.
set -e
cd "$(dirname "$0")"
vsim -c -do "do run.do; quit -f"
