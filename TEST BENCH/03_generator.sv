
class apb_generator;
  
    mailbox gen2drv;
    apb_transaction trans;
    int num_transactions = 20;

    function new(mailbox gen2drv);
        this.gen2drv = gen2drv;
    endfunction

    task run();
        repeat (num_transactions) begin
            trans = new();
            if (!trans.randomize()) begin
                $display("ERROR: Transaction Randomization Failed");
                $finish;
            end
            trans.display("GENERATED TRANSACTION");
            gen2drv.put(trans);
        end
        $display("GENERATOR: All transactions generated");
    endtask

endclass
