class apb_monitor extends uvm_monitor;        //uvm_monitor is the base monitor class
    `uvm_component_utils(apb_monitor)      //register class to uvm factory

    virtual apb_intf intf;
    uvm_analysis_port #(apb_seq_item) item_collected_port;
    apb_seq_item tx;

    //standard constructor
    function new(string name = "apb_monitor", uvm_component parent);
        super.new(name,parent);
        `uvm_info("Monitor Class", "constructor", UVM_MEDIUM)
    endfunction

    //build phase
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
            item_collected_port = new("item_collected_port",this);
        `uvm_info("Monitor Class", "build phase", UVM_MEDIUM)

        if(!uvm_config_db#(virtual apb_intf)::get(this,"*","vif",intf))
            `uvm_fatal("no_intf in monitor","virtual interface get failed from config db");

    endfunction

    task run_phase(uvm_phase phase);
        forever begin
            @(posedge intf.clk);
            #1;

            // CAPTURE 1: transfer complete
            if(intf.psel && intf.penable && intf.pready) begin
                tx = apb_seq_item::type_id::create("tx");
                tx.rst      = intf.rst;
                tx.transfer = intf.transfer;
                tx.addr     = intf.addr;
                tx.write    = intf.write;
                tx.wdata    = intf.wdata;
                tx.paddr    = intf.paddr;
                tx.pwrite   = intf.pwrite;
                tx.psel     = intf.psel;
                tx.penable  = intf.penable;
                tx.pwdata   = intf.pwdata;
                tx.prdata   = intf.prdata;
                tx.pready   = intf.pready;
                tx.pslverr  = intf.pslverr;
                tx.rdata    = intf.rdata;
                tx.done     = intf.done;
                tx.slverr   = intf.slverr;
                tx.req_rst  = intf.req_rst;
                item_collected_port.write(tx);
                `uvm_info("Monitor Class", $sformatf("Transfer complete: paddr=0x%08h write=%0b pready=%0b",
                           intf.paddr, intf.write, intf.pready), UVM_MEDIUM)
            end

            // CAPTURE 2: wait state
            if(intf.psel && intf.penable && !intf.pready) begin
                tx = apb_seq_item::type_id::create("tx");
                tx.rst      = intf.rst;
                tx.transfer = intf.transfer;
                tx.addr     = intf.addr;
                tx.write    = intf.write;
                tx.wdata    = intf.wdata;
                tx.paddr    = intf.paddr;
                tx.pwrite   = intf.pwrite;
                tx.psel     = intf.psel;
                tx.penable  = intf.penable;
                tx.pwdata   = intf.pwdata;
                tx.prdata   = intf.prdata;
                tx.pready   = intf.pready;
                tx.pslverr  = intf.pslverr;
                tx.rdata    = intf.rdata;
                tx.done     = intf.done;
                tx.slverr   = intf.slverr;
                tx.req_rst  = intf.req_rst;
                item_collected_port.write(tx);
                `uvm_info("Monitor Class", $sformatf("Wait state: paddr=0x%08h write=%0b pready=%0b",
                           intf.paddr, intf.write, intf.pready), UVM_MEDIUM)
            end

            // CAPTURE 3: reset
            if(intf.rst) begin
                tx = apb_seq_item::type_id::create("tx");
                tx.rst      = intf.rst;
                tx.transfer = intf.transfer;
                tx.addr     = intf.addr;
                tx.write    = intf.write;
                tx.wdata    = intf.wdata;
                tx.paddr    = intf.paddr;
                tx.pwrite   = intf.pwrite;
                tx.psel     = intf.psel;
                tx.penable  = intf.penable;
                tx.pwdata   = intf.pwdata;
                tx.prdata   = intf.prdata;
                tx.pready   = intf.pready;
                tx.pslverr  = intf.pslverr;
                tx.rdata    = intf.rdata;
                tx.done     = intf.done;
                tx.slverr   = intf.slverr;
                tx.req_rst  = intf.req_rst;
                item_collected_port.write(tx);
                `uvm_info("Monitor Class", $sformatf("Reset: req_rst=%0b", intf.req_rst), UVM_MEDIUM)
            end

        end
    endtask

endclass