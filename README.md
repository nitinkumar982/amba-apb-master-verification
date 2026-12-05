# AMBA APB Master: UVM Verification

SystemVerilog/UVM verification environment for a simple AMBA APB master
(`rtl/apb_master.sv`), run in QuestaSim with functional and code coverage.

![apb_master FSM](docs/images/apb_master_fsm.svg)

## DUT
`apb_master` takes CPU-side requests (`transfer`, `addr`, `write`, `wdata`) and
drives the APB bus through a 3-state FSM (IDLE -> SETUP -> ENABLE):
- Latches request inputs so the bus signals stay stable through the transfer
- Holds ENABLE (wait states) until `pready`
- Returns `done`, `rdata` and `slverr` to the CPU side
- Supports back-to-back transfers (ENABLE -> SETUP when `transfer` is high)

## Testbench architecture
`apb_test` -> `apb_env` -> `apb_agent` (sequencer, driver, monitor) -> `apb_scoreboard` + `apb_coverage`

The sequence (`sequence.sv`) runs, in order: reset, write and read transfers with
wait states, write and read transfers with `pslverr`, directed write/read
transfers across the address range (with immediate assertions), and a
constrained-random section.

## Layout
```
rtl/    apb_master.sv
tb/     UVM testbench (top: testbench.sv, module `top`)
sim/    run.do, run.sh (QuestaSim)
docs/   coverage_report.txt, waveform PDFs
```

## Running (QuestaSim)
```bash
cd sim
./run.sh          # batch mode
# or, in the GUI: vsim, then `do run.do`
```
`run.do` compiles with `+cover`, runs `apb_test`, adds grouped waves and writes
`docs/coverage_report.txt`.

## Results (from `docs/coverage_report.txt`)
- Functional coverage (`apb_cg`): **96.87%**, 27 of 28 bins hit
  - Coverpoints: write/read, pready, pslverr, reset, address range (4 regions)
  - Crosses: write x error, write x ready, address x write
  - Open hole: the `<write, not_ready>` bin of `cp_cross_write_ready` is not hit
    in the saved run
- Immediate assertions in the sequence (randomize checks and directed checks): 24 evaluated, 0 failures in the saved run
- Code coverage (filtered view, DUT and testbench files): 64.84%

## Waveforms
Full run (grouped: clock/reset, CPU inputs, APB bus, CPU outputs, DUT internals):

![Full waveform](docs/images/waveform_full.png)

Zoomed view:

![Zoomed waveform](docs/images/waveform_zoomed.png)

PDF versions: `docs/all_signals.pdf`, `docs/all_signals_zoomed.pdf`.

## Notes
- Outputs (`psel`, `penable`, `paddr`, ...) are registered, so bus signals change one cycle after the FSM state changes
- `done` and `slverr` are single-cycle pulses; `rdata` is captured only on reads
- `slverr` mirrors `pslverr` when the transfer completes
- Known gap: the `<write, not_ready>` cross bin is not covered in the saved run
