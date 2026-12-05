//uvm object class
class apb_sequence extends uvm_sequence#(apb_seq_item);
    `uvm_object_utils(apb_sequence)

    apb_seq_item tx;

    //standard constructor
    function new(string name = "apb_sequence");
        super.new(name);
        `uvm_info("Sequence Class", "constructor", UVM_MEDIUM)
    endfunction

    //no phase

    task body();

        // ===================================================
        // SECTION 1 - RESET
        // ===================================================

        tx = apb_seq_item::type_id::create("tx");
        wait_for_grant();
        assert(tx.randomize() with {rst == 1; transfer == 0;});
        send_request(tx);
        wait_for_item_done();

        tx = apb_seq_item::type_id::create("tx");
        wait_for_grant();
        assert(tx.randomize() with {rst == 0; transfer == 0;});
        send_request(tx);
        wait_for_item_done();

        // ===================================================
        // SECTION 2 - WRITE WAIT STATE FIRST
        // WHY: CAPTURE2 fires for first wait-state it sees
        // putting write+wait BEFORE read+wait guarantees
        // write+not_ready cross bin is hit first
        // ===================================================

        // WRITE + wait state (lower addr)
        tx = apb_seq_item::type_id::create("tx");
        wait_for_grant();
        assert(tx.randomize() with {
            rst == 0; transfer == 1; write == 1;
            addr inside {[32'h0000_0000 : 32'h3FFF_FFFF]};
            pready == 0; pslverr == 0;
        });
        send_request(tx);
        wait_for_item_done();

        // WRITE + wait state (mid addr)
        tx = apb_seq_item::type_id::create("tx");
        wait_for_grant();
        assert(tx.randomize() with {
            rst == 0; transfer == 1; write == 1;
            addr inside {[32'h4000_0000 : 32'h7FFF_FFFF]};
            pready == 0; pslverr == 0;
        });
        send_request(tx);
        wait_for_item_done();

        // WRITE + wait state (upper addr)
        tx = apb_seq_item::type_id::create("tx");
        wait_for_grant();
        assert(tx.randomize() with {
            rst == 0; transfer == 1; write == 1;
            addr == 32'h9000_0000;
            pready == 0; pslverr == 0;
        });
        send_request(tx);
        wait_for_item_done();

        // WRITE + wait state + error
        tx = apb_seq_item::type_id::create("tx");
        wait_for_grant();
        assert(tx.randomize() with {
            rst == 0; transfer == 1; write == 1;
            pready == 0; pslverr == 1;
        });
        send_request(tx);
        wait_for_item_done();

        // ===================================================
        // SECTION 3 - READ WAIT STATE
        // ===================================================

        // READ + wait state (lower addr)
        tx = apb_seq_item::type_id::create("tx");
        wait_for_grant();
        assert(tx.randomize() with {
            rst == 0; transfer == 1; write == 0;
            addr inside {[32'h0000_0000 : 32'h3FFF_FFFF]};
            pready == 0; pslverr == 0;
        });
        send_request(tx);
        wait_for_item_done();

        // READ + wait state (mid addr)
        tx = apb_seq_item::type_id::create("tx");
        wait_for_grant();
        assert(tx.randomize() with {
            rst == 0; transfer == 1; write == 0;
            addr inside {[32'h4000_0000 : 32'h7FFF_FFFF]};
            pready == 0; pslverr == 0;
        });
        send_request(tx);
        wait_for_item_done();

        // READ + wait state + error
        tx = apb_seq_item::type_id::create("tx");
        wait_for_grant();
        assert(tx.randomize() with {
            rst == 0; transfer == 1; write == 0;
            pready == 0; pslverr == 1;
        });
        send_request(tx);
        wait_for_item_done();

        // ===================================================
        // SECTION 4 - DIRECTED WRITE TRANSACTIONS (pready=1)
        // ===================================================

        tx = apb_seq_item::type_id::create("tx");
        wait_for_grant();
        assert(tx.randomize() with {
            rst == 0; transfer == 1; write == 1;
            addr inside {[32'h0000_0000 : 32'h3FFF_FFFF]};
            pready == 1; pslverr == 0;
        });
        send_request(tx);
        wait_for_item_done();

        tx = apb_seq_item::type_id::create("tx");
        wait_for_grant();
        assert(tx.randomize() with {
            rst == 0; transfer == 1; write == 1;
            addr inside {[32'h4000_0000 : 32'h7FFF_FFFF]};
            pready == 1; pslverr == 0;
        });
        send_request(tx);
        wait_for_item_done();

        tx = apb_seq_item::type_id::create("tx");
        wait_for_grant();
        assert(tx.randomize() with {
            rst == 0; transfer == 1; write == 1;
            addr == 32'h9000_0000;
            pready == 1; pslverr == 0;
        });
        send_request(tx);
        wait_for_item_done();

        tx = apb_seq_item::type_id::create("tx");
        wait_for_grant();
        assert(tx.randomize() with {
            rst == 0; transfer == 1; write == 1;
            addr inside {[32'hC000_0000 : 32'hFFFF_FFFF]};
            pready == 1; pslverr == 0;
        });
        send_request(tx);
        wait_for_item_done();

        tx = apb_seq_item::type_id::create("tx");
        wait_for_grant();
        assert(tx.randomize() with {
            rst == 0; transfer == 1; write == 1;
            pready == 1; pslverr == 1;
        });
        send_request(tx);
        wait_for_item_done();

        // ===================================================
        // SECTION 5 - DIRECTED READ TRANSACTIONS (pready=1)
        // ===================================================

        tx = apb_seq_item::type_id::create("tx");
        wait_for_grant();
        assert(tx.randomize() with {
            rst == 0; transfer == 1; write == 0;
            addr inside {[32'h0000_0000 : 32'h3FFF_FFFF]};
            pready == 1; pslverr == 0;
        });
        send_request(tx);
        wait_for_item_done();

        tx = apb_seq_item::type_id::create("tx");
        wait_for_grant();
        assert(tx.randomize() with {
            rst == 0; transfer == 1; write == 0;
            addr inside {[32'h4000_0000 : 32'h7FFF_FFFF]};
            pready == 1; pslverr == 0;
        });
        send_request(tx);
        wait_for_item_done();

        tx = apb_seq_item::type_id::create("tx");
        wait_for_grant();
        assert(tx.randomize() with {
            rst == 0; transfer == 1; write == 0;
            addr inside {[32'h8000_0000 : 32'hBFFF_FFFF]};
            pready == 1; pslverr == 0;
        });
        send_request(tx);
        wait_for_item_done();

        tx = apb_seq_item::type_id::create("tx");
        wait_for_grant();
        assert(tx.randomize() with {
            rst == 0; transfer == 1; write == 0;
            addr inside {[32'hC000_0000 : 32'hFFFF_FFFF]};
            pready == 1; pslverr == 0;
        });
        send_request(tx);
        wait_for_item_done();

        tx = apb_seq_item::type_id::create("tx");
        wait_for_grant();
        assert(tx.randomize() with {
            rst == 0; transfer == 1; write == 0;
            pready == 1; pslverr == 1;
        });
        send_request(tx);
        wait_for_item_done();

        // ===================================================
        // SECTION 6 - CONSTRAINED RANDOM
        // ===================================================

        repeat(20) begin
            tx = apb_seq_item::type_id::create("tx");
            wait_for_grant();
            assert(tx.randomize() with {rst == 0; transfer == 1;});
            send_request(tx);
            wait_for_item_done();
        end

        repeat(10) begin
            tx = apb_seq_item::type_id::create("tx");
            wait_for_grant();
            assert(tx.randomize() with {rst == 0; transfer == 1; write == 1;});
            send_request(tx);
            wait_for_item_done();
        end

        repeat(10) begin
            tx = apb_seq_item::type_id::create("tx");
            wait_for_grant();
            assert(tx.randomize() with {rst == 0; transfer == 1; write == 0;});
            send_request(tx);
            wait_for_item_done();
        end

        repeat(5) begin
            tx = apb_seq_item::type_id::create("tx");
            wait_for_grant();
            assert(tx.randomize() with {rst == 0; transfer == 1; write == 1; pready == 0;});
            send_request(tx);
            wait_for_item_done();
        end

        repeat(5) begin
            tx = apb_seq_item::type_id::create("tx");
            wait_for_grant();
            assert(tx.randomize() with {rst == 0; transfer == 1; write == 0; pready == 0;});
            send_request(tx);
            wait_for_item_done();
        end

    endtask

endclass