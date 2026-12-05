//Test class
class apb_test extends uvm_test;        //uvm_test is the base test class
    `uvm_component_utils(apb_test)      //register class to uvm factory

    apb_env env;
    apb_sequence seq;

    //standard constructor
    function new(string name = "apb_test", uvm_component parent);
        super.new(name,parent);
        `uvm_info("Test Class", "constructor", UVM_MEDIUM)
    endfunction

    //build phase
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        `uvm_info("Test Class", "build phase", UVM_MEDIUM)
        // create lower components
        env = apb_env::type_id::create("env",this);
        seq = apb_sequence::type_id::create("seq",this);
    endfunction

    //end of elaboration phase
    virtual function void end_of_elaboration();
        `uvm_info("Test Class", "elob phase", UVM_MEDIUM)
        print();
    endfunction

    task run_phase(uvm_phase phase);
        `uvm_info("Test Class", "run phase", UVM_MEDIUM)

        phase.raise_objection(this);        //stay in run_phase until the Test drops the objection
        seq.start(env.agent.seqr);
        phase.drop_objection(this);

    endtask

endclass
