
class apb_generator;
  
    mailbox gen2wdrv;
    mailbox gen2rdrv;
    apb_transaction trans;
    int num_transactions = 20;

    function new(mailbox gen2wdrv, mailbox gen2rdrv);
        this.gen2wdrv = gen2wdrv;
        this.gen2rdrv = gen2rdrv;
    endfunction
  
    task run();
        repeat (num_transactions) begin
            trans = new();
            if (!trans.randomize()) begin
                $display("ERROR: Transaction Randomization Failed");
                $finish;
            end
            trans.display("GENERATED TRANSACTION");
            if (trans.PWRITE == 1'b1) begin
                gen2wdrv.put(trans);
                $display("GENERATOR: Write transaction sent to Write Driver");
            end
            else begin
                gen2rdrv.put(trans);
                $display("GENERATOR: Read transaction sent to Read Driver");
            end
        end
        $display("GENERATOR: All transactions generated");
    endtask

endclass
