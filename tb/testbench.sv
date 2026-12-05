`timescale 1ns/1ns

`include "uvm_macros.svh"
import uvm_pkg::*;

`include "interface.sv"
`include "seq_item.sv"
`include "sequence.sv"
`include "sequencer.sv"
`include "driver.sv"
`include "monitor.sv"
`include "scoreboard.sv"
`include "coverage.sv"
`include "agent.sv"
`include "environment.sv"
`include "test.sv"

module top;

    logic clk;

    apb_master dut (
        .clk     (clk),
        .rst     (intf.rst),
        .transfer (intf.transfer),
        .addr     (intf.addr),
        .write    (intf.write),
        .wdata    (intf.wdata),
        .paddr   (intf.paddr),
        .pwrite  (intf.pwrite),
        .psel    (intf.psel),
        .penable (intf.penable),
        .pwdata  (intf.pwdata),
        .prdata  (intf.prdata),
        .pready  (intf.pready),
        .pslverr (intf.pslverr),
        .rdata   (intf.rdata),
        .done    (intf.done),
        .slverr  (intf.slverr)
    );

    apb_intf intf(.clk(clk));

    // initialize all signals to 0 - prevents X propagation
    // pready=0 ensures !pready is always valid (never X)
    initial begin
        intf.rst      = 0;
        intf.transfer = 0;
        intf.addr     = 0;
        intf.write    = 0;
        intf.wdata    = 0;
        intf.prdata   = 0;
        intf.pready   = 0;
        intf.pslverr  = 0;
        intf.req_rst  = 0;
    end

    initial begin
        uvm_config_db#(virtual apb_intf)::set(null,"*","vif",intf);
    end

    initial
        clk = 0;
        always #10 clk = ~clk;

    initial begin
        run_test("apb_test");
    end

    initial begin
        $monitor($time, " clk=%d rst=%d transfer=%d psel=%d penable=%d pready=%d done=%d",
                  clk, intf.rst, intf.transfer, intf.psel, intf.penable, intf.pready, intf.done);
    end

endmodule