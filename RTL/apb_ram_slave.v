
module apb_ram_slave (

    input  wire        PCLK,
    input  wire        PRESETn,

    input  wire        PSEL,
    input  wire        PENABLE,
    input  wire        PWRITE,

    input  wire [31:0] PADDR,
    input  wire [31:0] PWDATA,

    output reg  [31:0] PRDATA,
    output wire        PREADY,
    output wire        PSLVERR
);
    // MEMORY DECLARATION
    reg [31:0] mem [0:255];

    // ADDRESS DECODING
    wire [7:0] word_addr;
    wire valid_addr;
    
    assign word_addr = PADDR[9:2];
    // Address must be 4-byte aligned
    assign valid_addr = (PADDR[31:10] == 0) && (PADDR[1:0] == 2'b00);
    
    // READY SIGNAL
    assign PREADY = 1'b1;

    // ERROR RESPONSE
    assign PSLVERR = PRESETn && PSEL && PENABLE && !valid_addr;

    // READ OPERATION
    always @(*) begin
        PRDATA = 32'b0;
        if (PRESETn && PSEL && PENABLE && !PWRITE && valid_addr) 
            begin
               PRDATA = mem[word_addr];
            end
    end

    // WRITE OPERATION
    always @(posedge PCLK) begin
        // Write only during valid ACCESS phase
        if (PRESETn && PSEL && PENABLE && PREADY && PWRITE && valid_addr) 
            begin
                mem[word_addr] <= PWDATA;
            end
    end

endmodule
