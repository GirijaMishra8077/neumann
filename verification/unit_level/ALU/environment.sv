
class environment;

    generator     gen;
    driver        drv;
    monitor       mon;
    scoreboard    scb;
    coverage_inf  cov;

    mailbox #(transaction) gen2drv;
    mailbox #(transaction) mon2scb;
    mailbox #(transaction) mon2cov;

    event gen_done;
    virtual alu_if vif;

    int expected_count;

    function new(virtual alu_if vif);
        this.vif = vif;

        gen2drv = new();
        mon2scb = new();
        mon2cov = new();

        gen = new(gen2drv, gen_done);
        drv = new(vif, gen2drv);
        mon = new(vif, mon2scb, mon2cov);
        scb = new(mon2scb);
        cov = new(mon2cov);
    endfunction

    task run();

        expected_count = gen.op_list.size() *
                         (gen.directed_count() + gen.num_per_op);

        $display("Expected transactions = %0d", expected_count);

        fork
            gen.run();
            drv.run(expected_count);
            mon.run(expected_count);
            scb.run(expected_count);
            cov.run(expected_count);
        join

        $display("========== COMPONENT COUNTS ==========");
        $display("Generated  = %0d", expected_count);
        $display("Driven     = %0d", drv.drv_count);
        $display("Monitored  = %0d", mon.mon_count);
        $display("Scoreboard = %0d", scb.checked_count);
        $display("Coverage   = %0d", cov.sample_count);
        $display("======================================");

        scb.report();
        cov.report();

    endtask

endclass
