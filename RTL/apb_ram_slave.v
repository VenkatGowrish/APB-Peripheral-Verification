
module apb_slave (

    // Clock and Reset
    input wire PCLK,
    input wire PRESETn,

    // APB Interface Signals
    input wire [31:0] PADDR,
    input wire        PSEL,
    input wire        PENABLE,
    input wire        PWRITE,
    input wire [31:0] PWDATA,

    // APB Response Signals
    output reg [31:0] PRDATA,
    output reg        PREADY,
    output reg        PSLVERR
);

    // Register bank: 16 registers, each 32 bits wide
    reg [31:0] registers [0:15];

    // Internal signals
    wire [3:0] word_addr;
    wire       address_valid;

    integer i;

    // ------------------------------------------------
    // 1. ADDRESS DECODING
    // ------------------------------------------------

    // Each register occupies 4 bytes.
    // PADDR[5:2] selects one of the 16 registers.
    assign word_addr = PADDR[5:2];

    // Valid address range: 0x00 to 0x3C
    // Address must be word aligned.
    assign address_valid =
        (PADDR[31:6] == 0) &&
        (PADDR[1:0] == 2'b00);

    // ------------------------------------------------
    // 2. APB SLAVE OPERATION
    // ------------------------------------------------

    always @(posedge PCLK or negedge PRESETn) begin

        // --------------------------------------------
        // RESET OPERATION
        // --------------------------------------------

        if (!PRESETn) begin

            PRDATA <= 32'b0;
            PREADY <= 1'b0;
            PSLVERR <= 1'b0;

            // Clear all 16 registers
            for (i = 0; i < 16; i = i + 1) begin
                registers[i] <= 32'b0;
            end

        end

        else begin

            // Default response signals
            PREADY <= 1'b0;
            PSLVERR <= 1'b0;

            // ----------------------------------------
            // ACCESS PHASE
            // ----------------------------------------

            if (PSEL && PENABLE) begin

                // Slave completes the transfer
                PREADY <= 1'b1;

                // ------------------------------------
                // VALID ADDRESS
                // ------------------------------------

                if (address_valid) begin

                    // WRITE OPERATION
                    if (PWRITE == 1'b1) begin

                        registers[word_addr] <= PWDATA;

                    end

                    // READ OPERATION
                    else begin

                        PRDATA <= registers[word_addr];

                    end

                end

                // ------------------------------------
                // INVALID ADDRESS
                // ------------------------------------

                else begin

                    PSLVERR <= 1'b1;
                    PRDATA <= 32'b0;

                end

            end

        end

    end

endmodule
