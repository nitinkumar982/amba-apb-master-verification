class apb_agent extends uvm_agent;        //uvm_agent is the base agent class
    `uvm_component_utils(apb_agent)      //register class to uvm factory

    apb_driver drv;
    apb_monitor mon;
    apb_sequencer seqr;

    //standard constructor
    function new(string name = "apb_agent", uvm_component parent);
        super.new(name,parent);
        `uvm_info("Agent Class", "constructor", UVM_MEDIUM)
    endfunction

    //build phase
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        // create lower components

        drv  = apb_driver::type_id::create("drv",this);
        mon  = apb_monitor::type_id::create("mon",this);
        seqr = apb_sequencer::type_id::create("seqr",this);

    endfunction

    //connect phase
    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        `uvm_info("Agent Class", "connect phase", UVM_MEDIUM)
        //connecting driver and sequencer using TLM ports
        drv.seq_item_port.connect(seqr.seq_item_export);

    endfunction

endclass
