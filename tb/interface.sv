//interface between DUT and Testbench

interface apb_intf (input logic clk);
    //interface has all dut signals
    //clock is generating and coming from (testbench.sv) top module so it is input for interface

    logic        rst;

    // CPU side - testbench drives these to give commands to master
    logic        transfer;
    logic [31:0] addr;
    logic        write;
    logic [31:0] wdata;

    // APB bus - master drives these onto the bus
    logic [31:0] paddr;
    logic        pwrite;
    logic        psel;
    logic        penable;
    logic [31:0] pwdata;

    // Slave response - testbench drives these to act as slave
    logic [31:0] prdata;
    logic        pready;
    logic        pslverr;

    // CPU side outputs - master drives these back to CPU
    logic [31:0] rdata;
    logic        done;
    logic        slverr;

    // req_rst: TB internal - stores original rst intent from driver
    logic        req_rst;

endinterface