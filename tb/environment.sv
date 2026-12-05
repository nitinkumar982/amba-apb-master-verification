class apb_env extends uvm_env;        //uvm_env is the base environment class
    `uvm_component_utils(apb_env)      //register class to uvm factory

    apb_agent agent;
    apb_scoreboard scb;
    apb_coverage cov;

    //standard constructor
    function new(string name = "apb_env", uvm_component parent);
        super.new(name,parent);
        `uvm_info("env Class", "constructor", UVM_MEDIUM)
    endfunction

    //build phase
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        `uvm_info("env Class", "build phase", UVM_MEDIUM)
        // create lower components

        agent = apb_agent::type_id::create("agent",this);
        scb   = apb_scoreboard::type_id::create("scb",this);
        cov   = apb_coverage::type_id::create("cov",this);

    endfunction

    //connect phase
    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        `uvm_info("Test Class", "connect phase", UVM_MEDIUM)
        // connect monitor to scoreboard
        agent.mon.item_collected_port.connect(scb.item_collected_export);
        // connect monitor to coverage
        agent.mon.item_collected_port.connect(cov.analysis_export);

    endfunction

endclass
