module apb_master(
    input  logic        clk,
    input  logic        rst,

    // CPU side inputs - telling master what to do
    input  logic        transfer,
    input  logic [31:0] addr,
    input  logic        write,
    input  logic [31:0] wdata,

    // APB bus outputs - master drives these
    output logic [31:0] paddr,
    output logic        pwrite,
    output logic        psel,
    output logic        penable,
    output logic [31:0] pwdata,

    // APB bus inputs - slave drives these
    input  logic [31:0] prdata,
    input  logic        pready,
    input  logic        pslverr,

    // CPU side outputs - telling CPU result
    output logic [31:0] rdata,
    output logic        done,
    output logic        slverr
    );

    // FSM state encoding
    typedef enum logic [1:0] {
        IDLE   = 2'b00,
        SETUP  = 2'b01,
        ENABLE = 2'b10
    } state_t;

    state_t state;

    // internal registers to hold transfer info stable
    logic [31:0] addr_lat;
    logic        write_lat;
    logic [31:0] wdata_lat;

    // FSM - state register + output logic
    always @(posedge clk) begin
        if(rst) begin                       // active high reset - same as your DFF
            state   <= IDLE;
            psel    <= 0;
            penable <= 0;
            paddr   <= 0;
            pwrite  <= 0;
            pwdata  <= 0;
            done    <= 0;
            slverr  <= 0;
            rdata   <= 0;
        end

        else begin
            done   <= 0;                    // default - pulse for 1 cycle only
            slverr <= 0;                    // default - pulse for 1 cycle only

            case(state)

                IDLE: begin
                    psel    <= 0;
                    penable <= 0;
                    if(transfer) begin          // new transfer requested
                        addr_lat  <= addr;      // latch inputs so they stay stable
                        write_lat <= write;
                        wdata_lat <= wdata;
                        state     <= SETUP;     // move to setup phase
                    end
                end

                SETUP: begin
                    // Phase 1 - put address/data on bus, PSEL=1, PENABLE=0
                    psel    <= 1;
                    penable <= 0;
                    paddr   <= addr_lat;
                    pwrite  <= write_lat;
                    pwdata  <= wdata_lat;
                    state   <= ENABLE;          // always move to enable next cycle
                end

                ENABLE: begin
                    // Phase 2 - assert PENABLE, wait for PREADY from slave
                    penable <= 1;
                    if(pready) begin            // slave says transfer is done
                        done   <= 1;
                        slverr <= pslverr;
                        if(!write_lat)
                            rdata <= prdata;    // capture read data only on reads
                        psel    <= 0;
                        penable <= 0;
                        if(transfer) begin      // back to back transfer
                            addr_lat  <= addr;
                            write_lat <= write;
                            wdata_lat <= wdata;
                            state     <= SETUP;
                        end
                        else
                            state <= IDLE;
                    end
                    // if pready=0, stay in ENABLE (wait state)
                end

            endcase
        end
    end

endmodule
