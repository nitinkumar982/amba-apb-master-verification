class apb_coverage extends uvm_subscriber #(apb_seq_item);
    `uvm_component_utils(apb_coverage)

    apb_seq_item tx;

    covergroup apb_cg;

        // cover transfer direction using tx.write (CPU side - always valid)
        cp_write: coverpoint tx.write {
            bins write_op = {1};
            bins read_op  = {0};
        }

        // cover pready directly from tx.pready
        // pready initialized to 0 in testbench so never X
        // CAPTURE1 (pready=1) → ready bin
        // CAPTURE2 (pready=0) → not_ready bin
        cp_pready: coverpoint tx.pready {
            bins ready     = {1};
            bins not_ready = {0};
        }

        // cover slave error response
        cp_pslverr: coverpoint tx.pslverr {
            bins no_error = {0};
            bins error    = {1};
        }

        // cover rst using req_rst
        cp_rst: coverpoint tx.req_rst {
            bins rst_assert   = {1};
            bins rst_deassert = {0};
        }

        // cover address range using tx.addr (CPU side - always valid)
        cp_addr: coverpoint tx.addr {
            bins addr_low  = {[32'h0000_0000 : 32'h3FFF_FFFF]};
            bins addr_mid  = {[32'h4000_0000 : 32'h7FFF_FFFF]};
            bins addr_high = {[32'h8000_0000 : 32'hBFFF_FFFF]};
            bins addr_top  = {[32'hC000_0000 : 32'hFFFF_FFFF]};
        }

        // cross - write/read vs error
        cp_cross_write_err: cross cp_write, cp_pslverr;

        // cross - write/read vs wait state
        // cp_write uses tx.write (always valid)
        // cp_pready uses tx.pready (0 at CAPTURE2, 1 at CAPTURE1)
        cp_cross_write_ready: cross cp_write, cp_pready;

        // cross - address range vs write/read
        cp_cross_addr_write: cross cp_addr, cp_write;

    endgroup

    function new(string name, uvm_component parent);
        super.new(name, parent);
        apb_cg = new();
    endfunction

    function void write(apb_seq_item t);
        tx = t;
        apb_cg.sample();
    endfunction

endclass