//uvm object class
class apb_seq_item extends uvm_sequence_item;        //uvm_sequence_item is the base class
    `uvm_object_utils(apb_seq_item)      //register class to uvm factory

    // rand - testbench controls these (inputs to DUT)
    rand logic        rst;
    rand logic        transfer;
    rand logic [31:0] addr;
    rand logic        write;
    rand logic [31:0] wdata;

    // slave response signals
    rand logic [31:0] prdata;
    rand logic        pready;
    rand logic        pslverr;

    // req_rst stores original rst intent
    logic             req_rst;

    // outputs - driven by DUT so no rand
    logic [31:0] paddr;
    logic        pwrite;
    logic        psel;
    logic        penable;
    logic [31:0] pwdata;
    logic [31:0] rdata;
    logic        done;
    logic        slverr;

    //standard constructor
    function new(string name = "apb_seq_item");
        super.new(name);
        `uvm_info("Seq Item Class", "constructor", UVM_MEDIUM)
    endfunction

    //no phase

endclass