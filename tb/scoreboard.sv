class apb_scoreboard extends uvm_scoreboard;        //uvm_scoreboard is the base scoreboard class
    `uvm_component_utils(apb_scoreboard)      //register class to uvm factory

    uvm_analysis_imp#(apb_seq_item, apb_scoreboard) item_collected_export;

    apb_seq_item tx_q[$];

    // counters
    int pass_count = 0;
    int fail_count = 0;

    //standard constructor
    function new(string name = "apb_scoreboard", uvm_component parent);
        super.new(name,parent);
        `uvm_info("Scoreboard Class", "constructor", UVM_MEDIUM)
    endfunction

    //build phase
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        item_collected_export = new("item_collected_export",this);

    endfunction

    //write task - receives the pkt from monitor and checks correctness
    virtual function void write(apb_seq_item tx);

        // --------------------------------------------------------
        // SKIP CHECK 1: reset transactions
        // WHY: during reset all outputs are 0 by design - nothing to verify
        // --------------------------------------------------------
        if(tx.rst) begin
            `uvm_info("SCOREBOARD", "Reset transaction - skipping check", UVM_LOW)
            return;
        end

        // --------------------------------------------------------
        // SKIP CHECK 2: wait state transactions (pready=0)
        // WHY: transfer is NOT complete yet when pready=0
        // done=0, rdata is not valid yet - checking now would give false fails
        // these transactions go to coverage only (via monitor broadcast)
        // --------------------------------------------------------
        if(!tx.pready) begin
            `uvm_info("SCOREBOARD", 
                $sformatf("Wait state transaction paddr=0x%08h - skipping check until complete",
                tx.paddr), UVM_LOW)
            return;
        end

        // --------------------------------------------------------
        // From here: only COMPLETE transfers (pready=1) are checked
        // --------------------------------------------------------

        // --------------------------------------------------------
        // Check 1 - WRITE TRANSFER
        // paddr must match addr, pwdata must match wdata
        // --------------------------------------------------------
        if(tx.pwrite) begin
            // check address routed correctly
            if(tx.paddr !== tx.addr) begin
                `uvm_error("SCOREBOARD",
                    $sformatf("WRITE ADDR MISMATCH! expected paddr=0x%08h | actual paddr=0x%08h",
                    tx.addr, tx.paddr))
                fail_count++;
            end
            else begin
                `uvm_info("SCOREBOARD",
                    $sformatf("WRITE ADDR PASS! addr=0x%08h", tx.paddr), UVM_LOW)
                pass_count++;
            end

            // check write data routed correctly
            if(tx.pwdata !== tx.wdata) begin
                `uvm_error("SCOREBOARD",
                    $sformatf("WRITE DATA MISMATCH! expected pwdata=0x%08h | actual pwdata=0x%08h",
                    tx.wdata, tx.pwdata))
                fail_count++;
            end
            else begin
                `uvm_info("SCOREBOARD",
                    $sformatf("WRITE DATA PASS! wdata=0x%08h", tx.pwdata), UVM_LOW)
                pass_count++;
            end
        end

        // --------------------------------------------------------
        // Check 2 - READ TRANSFER
        // rdata must match prdata (slave read data captured correctly)
        // --------------------------------------------------------
        else begin
            if(tx.rdata !== tx.prdata) begin
                `uvm_error("SCOREBOARD",
                    $sformatf("READ DATA MISMATCH! expected rdata=0x%08h | actual rdata=0x%08h",
                    tx.prdata, tx.rdata))
                fail_count++;
            end
            else begin
                `uvm_info("SCOREBOARD",
                    $sformatf("READ DATA PASS! rdata=0x%08h", tx.rdata), UVM_LOW)
                pass_count++;
            end
        end

        // --------------------------------------------------------
        // Check 3 - PROTOCOL CHECK
        // psel=1 and penable=1 must be true at transfer completion
        // --------------------------------------------------------
        if(!tx.psel || !tx.penable) begin
            `uvm_error("SCOREBOARD",
                $sformatf("PROTOCOL VIOLATION! psel=%0b penable=%0b at transfer complete",
                tx.psel, tx.penable))
            fail_count++;
        end

        // --------------------------------------------------------
        // Check 4 - ERROR RESPONSE CHECK
        // if slave sent pslverr=1, master must reflect slverr=1
        // --------------------------------------------------------
        if(tx.pslverr !== tx.slverr) begin
            `uvm_error("SCOREBOARD",
                $sformatf("SLVERR MISMATCH! pslverr=%0b | slverr=%0b",
                tx.pslverr, tx.slverr))
            fail_count++;
        end
        else begin
            `uvm_info("SCOREBOARD",
                $sformatf("SLVERR PASS! pslverr=%0b slverr=%0b",
                tx.pslverr, tx.slverr), UVM_LOW)
            pass_count++;
        end

        tx_q.push_back(tx);     // save complete transactions only

    endfunction

    // Summary at end of test - same as your DFF
    function void report_phase(uvm_phase phase);
        `uvm_info("SCOREBOARD",
            $sformatf("TEST SUMMARY: PASS=%0d FAIL=%0d",
            pass_count, fail_count), UVM_NONE)

        if(fail_count == 0)
            `uvm_info("SCOREBOARD", "ALL TESTS PASSED!", UVM_NONE)
        else
            `uvm_error("SCOREBOARD", "SOME TESTS FAILED!")
    endfunction

endclass