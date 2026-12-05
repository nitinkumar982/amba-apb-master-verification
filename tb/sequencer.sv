class apb_sequencer extends uvm_sequencer #(apb_seq_item);        //uvm_sequencer is the base sequencer class
    `uvm_component_utils(apb_sequencer)      //register class to uvm factory

    //standard constructor
    function new(string name = "apb_sequencer", uvm_component parent);
        super.new(name,parent);
        `uvm_info("Sequencer Class", "constructor", UVM_MEDIUM)
    endfunction

endclass
