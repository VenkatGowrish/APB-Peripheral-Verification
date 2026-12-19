
class apb_transaction;

    // APB TRANSACTION TYPE
    rand bit PWRITE;          // 1 = WRITE, 0 = READ

    // APB INPUT DATA
    rand bit [31:0] PADDR;
    rand bit [31:0] PWDATA;

    // APB OUTPUT DATA
    bit [31:0] PRDATA;

    // APB RESPONSE SIGNALS
    bit PREADY;
    bit PSLVERR;

    // CONSTRAINTS

    // Address must be within valid memory range
    constraint valid_address {
        PADDR inside {[32'h00000000 : 32'h000003FC]};
    }

    // Address must be 4-byte aligned
    constraint aligned_address {
        PADDR[1:0] == 2'b00;
    }

    // DISPLAY TRANSACTION
    function void display(string name = "APB TRANSACTION");

        $display("--------------------------------------");
        $display("%s", name);
        $display("Transaction Type : %s", PWRITE ? "WRITE" : "READ");
        $display("Address           : %h", PADDR);
        $display("Write Data        : %h", PWDATA);
        $display("Read Data         : %h", PRDATA);
        $display("PREADY            : %b", PREADY);
        $display("PSLVERR           : %b", PSLVERR);
        $display("--------------------------------------");

    endfunction

endclass
