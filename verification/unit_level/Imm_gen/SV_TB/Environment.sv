class Environment;

    Transaction tx;

    Driver       drv;
    Generator    gen;
    Monitor      mon;
    Scoreboard   scb;
    Coverage_file cov;

    mailbox #(Transaction) mon2scb;
    mailbox #(Transaction) mon2cov;
    mailbox #(Transaction) gen2drv;

    virtual imm_interface vif;

    int num_transactions;

    function new(
        virtual imm_interface vif,
        int num_transactions = 1000
    );
        this.vif = vif;
        this.num_transactions = num_transactions;
    endfunction

    task build();

        gen2drv = new();
        mon2scb = new();
        mon2cov = new();

        gen = new(
            .gen2drv(gen2drv),
            .number_tx(num_transactions)
        );

        drv = new(
            .gen2drv(gen2drv),
            .vif(vif)
        );

        mon = new(
            .vif(vif),
            .mon2scb(mon2scb),
            .mon2cov(mon2cov)
        );

        scb = new(
            .mon2scb(mon2scb)
        );

        cov = new(
            .mon2cov(mon2cov)
        );

    endtask

    task run();

        fork
            gen.run();
            drv.run();
            mon.run();
            scb.run();
            cov.run();
        join_none

        // Wait until every transaction has been driven.
        wait (drv.drv_count == num_transactions);

        // Allow monitor, scoreboard and coverage to consume
        // the final transaction.
        #1;

    endtask

    task report();

        $display("");
        $display("==========================================");
        $display("       IMM_GEN VERIFICATION SUMMARY");
        $display("==========================================");

        $display("Expected transactions : %0d", num_transactions);
        $display("Generator created     : %0d", gen.gen_count);
        $display("Driver drove          : %0d", drv.drv_count);
        $display("Monitor observed      : %0d", mon.Monitor_count);
        $display("Scoreboard checked    : %0d", scb.total_count);

        scb.report();
        cov.report();

        // Enforce transaction accounting consistency.
        if (gen.gen_count != num_transactions)
            $fatal(1, "[ENV] Generator transaction count mismatch");

        if (drv.drv_count != num_transactions)
            $fatal(1, "[ENV] Driver transaction count mismatch");

        if (mon.Monitor_count != num_transactions)
            $fatal(1, "[ENV] Monitor transaction count mismatch");

        if (scb.total_count != num_transactions)
            $fatal(1, "[ENV] Scoreboard transaction count mismatch");

        if (scb.fail_count != 0)
            $fatal(1, "[ENV] Scoreboard reported failures");

        $display("[ENV] TRANSACTION ACCOUNTING PASSED");
        $display("==========================================");

    endtask

    task test();

        build();
        run();
        report();

    endtask

endclass

