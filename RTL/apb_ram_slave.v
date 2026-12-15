
module apb_ram_slave (

    // Clock and Reset
    input  wire        PCLK,
    input  wire        PRESETn,

    // APB Control Signals
    input  wire        PSEL,
    input  wire        PENABLE,
    input  wire        PWRITE,

    // APB Address and Data
    input  wire [31:0] PADDR,
    input  wire [31:0] PWDATA,

    // APB Response Signals
    output reg  [31:0] PRDATA,
    output wire        PREADY,
    output wire        PSLVERR
);

    // -----------------------------------------
    // 1. MEMORY DECLARATION
    // -----------------------------------------

    // 256 locations, each 32 bits wide
    reg [31:0] mem [0:255];

    // -----------------------------------------
    // 2. ADDRESS DECODING
    // -----------------------------------------

    // 8-bit word address
    wire [7:0] word_addr;

    // Address validity signal
    wire valid_addr;

    // Select memory location
    assign word_addr = PADDR[9:2];

    // Valid address range:
    // 0x00000000 to 0x000003FC
    // Address must be 4-byte aligned
    assign valid_addr =
        (PADDR[31:10] == 0) &&
        (PADDR[1:0] == 2'b00);

    // -----------------------------------------
    // 3. APB READY SIGNAL
    // -----------------------------------------

    // Zero wait states
    // Slave is always ready
    assign PREADY = 1'b1;

    // -----------------------------------------
    // 4. ERROR RESPONSE
    // -----------------------------------------

    // Generate error for invalid ACCESS
    assign PSLVERR =
        PSEL && PENABLE && !valid_addr;

    // -----------------------------------------
    // 5. READ OPERATION
    // -----------------------------------------

    always @(*) begin

        // Default read data
        PRDATA = 32'b0;

        // Read during ACCESS phase
        if (PSEL && PENABLE && !PWRITE && valid_addr) begin

            PRDATA = mem[word_addr];

        end

    end

    // -----------------------------------------
    // 6. WRITE OPERATION
    // -----------------------------------------

    always @(posedge PCLK) begin

        // Write only during a valid ACCESS phase
        // Reset prevents writes while asserted
        if (PRESETn && PSEL && PENABLE &&
            PREADY && PWRITE && valid_addr) begin

            mem[word_addr] <= PWDATA;

        end

    end

endmodule
