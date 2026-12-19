
interface apb_interface(input logic PCLK);

    // APB INPUT SIGNALS
    logic        PRESETn;
    logic        PSEL;
    logic        PENABLE;
    logic        PWRITE;
    logic [31:0] PADDR;
    logic [31:0] PWDATA;

    // APB OUTPUT SIGNALS
    logic [31:0] PRDATA;
    logic        PREADY;
    logic        PSLVERR;

    // DRIVER CLOCKING BLOCK
    clocking driver_cb @(posedge PCLK);

        default input #1step output #1step;

        output PRESETn;
        output PSEL;
        output PENABLE;
        output PWRITE;
        output PADDR;
        output PWDATA;

        input PRDATA;
        input PREADY;
        input PSLVERR;

    endclocking

    // MONITOR CLOCKING BLOCK
    clocking monitor_cb @(posedge PCLK);

        default input #1step;

        input PRESETn;
        input PSEL;
        input PENABLE;
        input PWRITE;
        input PADDR;
        input PWDATA;

        input PRDATA;
        input PREADY;
        input PSLVERR;

    endclocking

    // DUT MODPORT
    modport DUT (
        input PCLK,
        input PRESETn,
        input PSEL,
        input PENABLE,
        input PWRITE,
        input PADDR,
        input PWDATA,

        output PRDATA,
        output PREADY,
        output PSLVERR
    );

    // DRIVER MODPORT
    modport DRIVER (
        clocking driver_cb
    );

    // MONITOR MODPORT
    modport MONITOR (
        clocking monitor_cb
    );

endinterface
