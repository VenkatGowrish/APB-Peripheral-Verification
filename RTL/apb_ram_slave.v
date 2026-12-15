
module apb_ram_slave (

    // Clock and reset
    input  wire        PCLK,
    input  wire        PRESETn,

    // APB control signals
    input  wire        PSEL,
    input  wire        PENABLE,
    input  wire        PWRITE,

    // APB address and data
    input  wire [31:0] PADDR,
    input  wire [31:0] PWDATA,

    // APB response signals
    output reg  [31:0] PRDATA,
    output wire        PREADY,
    output wire        PSLVERR
);

    // 256 locations, each 32 bits wide
    reg [31:0] mem [0:255];

    // Address decoding
    wire [7:0] word_addr;
    wire       valid_addr;

    // Decode word address
    assign word_addr = PADDR[9:2];

    // Valid address:
    // 0x00000000 to 0x000003FC
    // Address must be word aligned
    assign valid_addr =
        (PADDR[31:10] == 0) &&
        (PADDR[1:0] == 2'b00);

    // Slave is always ready (zero wait states)
    assign PREADY = 1'b1;

    // Error during invalid APB access
    assign PSLVERR =
        PSEL && PENABLE && !valid_addr;

    // Read operation
    always @(*) begin

        PRDATA = 32'b0;

        if (PSEL && PENABLE && !PWRITE && valid_addr)
            PRDATA = mem[word_addr];

    end

    // Write operation
    always @(posedge PCLK or negedge PRESETn) begin

        if (!PRESETn) begin
            // Memory is not reset
        end

        else begin

            if (PSEL && PENABLE && PREADY &&
                PWRITE && valid_addr) begin

                mem[word_addr] <= PWDATA;

            end

        end

    end

endmodule
