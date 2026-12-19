class environment;

    generator    gen;
    driver       drv;
    mem_slave    mem;
    monitor      mon;
    scoreboard   scb;
    coverage_inf cov;
    bus_checker  bus_chk;

    mailbox #(transaction) gen2drv;
    mailbox #(transaction) mon2scb;
    mailbox #(transaction) mon2cov;
    mailbox #(bus_beat)    bus2chk;

    event gen_done;

    virtual lsu_if vif;

    function new(virtual lsu_if vif);

        this.vif = vif;

        gen2drv = new();
        mon2scb = new();
        mon2cov = new();
        bus2chk = new();

        gen     = new(gen2drv, gen_done);
        drv     = new(vif, gen2drv);
        mem     = new(vif);
        mon     = new(vif, mon2scb, mon2cov, bus2chk);
        scb     = new(mon2scb);
        cov     = new(mon2cov, vif);
        bus_chk = new(bus2chk);

    endfunction

    task run();

        int expected_count;

        expected_count = 64 + gen.num_rand;

        fork
            gen.run();
            drv.run();
            mem.run();
            mon.run();
            scb.run();
            cov.run();
            bus_chk.run();
        join_none

        @(gen_done);

        // Wait for all transactions to finish at the driver.
        for (int i = 0; i < 20; i++) begin

            if (drv.drv_count >= expected_count)
                break;

            repeat (1000) @(posedge vif.clk);

            $display("---- LSU DEBUG %0d ----", i+1);
            $display("Expected     : %0d", expected_count);
            $display("Generated    : %0d", gen2drv.num());
            $display("Driven       : %0d", drv.drv_count);
            $display("Monitored    : %0d", mon.mon_count);
            $display("Request      : %b", vif.data_req_o);
            $display("Grant        : %b", vif.data_gnt_i);
            $display("RVALID       : %b", vif.data_rvalid_i);
            $display("DATA VALID   : %b", vif.data_valid_o);
            $display("FSM STATE    : %b", vif.dbg_cs);

        end

        if (drv.drv_count < expected_count)
            $fatal(1, "LSU TEST TIMEOUT: transactions incomplete");

        // Allow monitor and checker to consume the final mailbox entries.
        for (int i = 0; i < 1000; i++) begin

            if ((mon.mon_count >= expected_count) &&
                (bus_chk.total_transactions >= expected_count))
                break;

            @(posedge vif.clk);

        end

        $display("");
        $display("========== FINAL COUNTS ==========");
        $display("Expected          : %0d", expected_count);
        $display("Driven            : %0d", drv.drv_count);
        $display("Monitored         : %0d", mon.mon_count);
        $display("Bus transactions  : %0d", bus_chk.total_transactions);
        $display("Bus beats         : %0d", bus_chk.total_beats);

        if (mon.mon_count != expected_count)
            $fatal(1, "Monitor transaction count mismatch");

        if (bus_chk.total_transactions != expected_count)
            $fatal(1, "Bus checker transaction count mismatch");

        repeat (3) @(posedge vif.clk);

        scb.report();
        cov.report();
        bus_chk.report();

        if (bus_chk.errors != 0)
            $fatal(1, "BUS BEAT CHECKER FAILED");

    endtask

endclass
