
class Generator;

    mailbox #(Transaction) gen2drv;
    int number_tx = 0;
    int gen_count = 0;

    function new(mailbox #(Transaction) gen2drv, int number_tx);
        this.gen2drv = gen2drv;
        this.number_tx = number_tx;
    endfunction

    task run();
        Transaction tx;

        // Directed testing with five instruction patterns.
        for (int sel = 0; sel < 16; sel++) begin

            for (int pattern = 0; pattern < 5; pattern++) begin

                if (gen_count >= number_tx)
                    break;

                tx = new();

                case (pattern)
                    0: tx.instr_i = 32'h00000000;
                    1: tx.instr_i = 32'hFFFFFFFF;
                    2: tx.instr_i = 32'h80000000;
                    3: tx.instr_i = 32'h7FFFFFFF;
                    4: tx.instr_i = 32'hA5C369F0;
                endcase

                tx.imm_sel_i = sel;

                tx.display("GEN_DIRECTED");
                gen2drv.put(tx);
                gen_count++;

            end
        end

        // Constrained-random testing for remaining transactions.
        while (gen_count < number_tx) begin

            tx = new();

            if (!tx.randomize())
                $fatal(1, "[GEN] Randomization failed");

            tx.display("GEN_RANDOM");
            gen2drv.put(tx);
            gen_count++;

        end

        $display("[GEN] Total transactions generated: %0d", gen_count);

    endtask

endclass

