class apb_driver extends uvm_driver #(apb_seq_item);        //uvm_driver is the base driver class
    `uvm_component_utils(apb_driver)      //register class to uvm factory

    virtual apb_intf intf;
    apb_seq_item tx;

    //standard constructor
    function new(string name = "apb_driver", uvm_component parent);
        super.new(name,parent);
        `uvm_info("Driver Class", "constructor", UVM_MEDIUM)
    endfunction

    //build phase
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        `uvm_info("Driver Class", "build phase", UVM_MEDIUM)

        if(!uvm_config_db#(virtual apb_intf)::get(this,"*","vif",intf))
            `uvm_fatal("no_intf in driver","virtual interface get failed from config db");
    endfunction

    task run_phase(uvm_phase phase);
        forever begin
            `uvm_info("Driver Class", "run phase", UVM_MEDIUM)

            seq_item_port.get_next_item(tx);
            drive(tx);
            seq_item_port.item_done();
        end
    endtask

    task drive(apb_seq_item tx);

        // store req_rst immediately
        intf.req_rst = tx.rst;

        // Step 1: Apply reset
        @(posedge intf.clk);
        intf.rst      <= tx.rst;
        intf.transfer <= 0;

        if(tx.rst) begin
            @(posedge intf.clk);
            intf.rst      <= 0;
            intf.transfer <= 0;
            return;
        end

        // Step 2: Drive transfer
        @(posedge intf.clk);
        intf.transfer <= tx.transfer;
        intf.addr     <= tx.addr;
        intf.write    <= tx.write;
        intf.wdata    <= tx.wdata;

        // Step 3: Deassert transfer - DUT in SETUP
        @(posedge intf.clk);
        intf.transfer <= 0;

        // Step 4: Wait for DUT to enter ENABLE state
        @(posedge intf.clk);

        // Step 5: Drive slave response
        intf.prdata  <= tx.prdata;
        intf.pslverr <= tx.pslverr;

        if(!tx.pready) begin
            intf.pready <= 0;           // wait state
            @(posedge intf.clk);        // hold - monitor CAPTURE2 fires here
            intf.pready <= 1;           // release
            @(posedge intf.clk);        // monitor CAPTURE1 fires here
        end
        else begin
            intf.pready <= 1;           // immediate ready
            @(posedge intf.clk);        // monitor CAPTURE1 fires here
        end

        // Step 6: Cleanup
        intf.prdata  <= 0;
        intf.pready  <= 0;
        intf.pslverr <= 0;
        @(posedge intf.clk);

    endtask

endclass