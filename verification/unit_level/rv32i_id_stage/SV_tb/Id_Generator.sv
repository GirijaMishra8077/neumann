`include "rv32i_defines.vh"

class Id_Generator;
    mailbox #(Id_Transaction) gen2drv;
    int num_tx = 100;
    int gen_count = 0;
    bit done = 0;

    function new(mailbox #(Id_Transaction) gen2drv, int num_tx);
        this.gen2drv = gen2drv;
        this.num_tx = num_tx;
    endfunction

    function Id_Transaction step(int unsigned kind);
        Id_Transaction tx;
        tx = new();
        tx.init_control_inputs();

        tx.kind = kind;
        tx.next_instr = Id_Transaction::make_instr(kind);
        tx.fetch_valid = 1;
        tx.branch_decision_i = $urandom_range(0, 1);
        tx.ex_ready_i = 1;
        tx.data_misaligned_i = 0;
        tx.misaligned_addr_i = $urandom();
        tx.dbg_reg_rreq_i = 0;
        tx.dbg_reg_raddr_i = 0;
        tx.dbg_reg_wreq_i = 0;
        tx.dbg_reg_waddr_i = 0;
        tx.dbg_reg_wdata_i = 0;
        tx.regfile_wdata_lsu_i = $urandom();
        tx.regfile_wdata_ex_i = $urandom();
        tx.csr_rdata_i = $urandom();

        return tx;
    endfunction

    task put(Id_Transaction tx);
        gen2drv.put(tx.do_copy());
        gen_count++;
    endtask

    task send_nops(int count);
        Id_Transaction tx;
        repeat (count) begin
            tx = step(0);
            tx.next_instr = 32'h0000_0013;
            tx.fetch_valid = 1;
            tx.ex_ready_i = 1;
            put(tx);
        end
    endtask

    task init_regs();
        Id_Transaction tx;
        for (int r = 1; r < 32; r++) begin
            tx = step(0);
            tx.fetch_valid = 0;
            tx.dbg_reg_wreq_i = 1;
            tx.dbg_reg_waddr_i = r;
            tx.dbg_reg_wdata_i = $urandom();
            put(tx);
        end
    endtask

    task dump_regs();
        Id_Transaction tx;
        for (int r = 0; r < 32; r++) begin
            tx = step(0);
            tx.fetch_valid = 0;
            tx.dbg_reg_rreq_i = 1;
            tx.dbg_reg_raddr_i = r;
            put(tx);
        end
    endtask

    task directed_irq();
        Id_Transaction tx;

        $display("[GEN] IRQ acceptance scenario");

        send_nops(8);

        tx = step(0);
        tx.irq_i = 1;
        tx.irq_id_i = 5'd7;
        tx.m_irq_enable_i = 1;
        put(tx);

        tx = step(0);
        tx.irq_i = 0;
        tx.irq_id_i = 5'd7;
        tx.m_irq_enable_i = 1;
        put(tx);

        send_nops(8);

        $display("[GEN] IRQ cancellation scenario");

        tx = step(0);
        tx.irq_i = 1;
        tx.irq_id_i = 5'd11;
        tx.m_irq_enable_i = 1;
        put(tx);

        tx = step(0);
        tx.irq_i = 0;
        tx.irq_id_i = 5'd11;
        tx.m_irq_enable_i = 0;
        put(tx);

        send_nops(8);

        $display("[GEN] IRQ re-acceptance scenario");

        tx = step(0);
        tx.irq_i = 1;
        tx.irq_id_i = 5'd3;
        tx.m_irq_enable_i = 1;
        put(tx);

        tx = step(0);
        tx.irq_i = 0;
        tx.irq_id_i = 5'd3;
        tx.m_irq_enable_i = 1;
        put(tx);

        send_nops(10);
    endtask

    task directed_debug();
        Id_Transaction tx;

        $display("[GEN] Debug entry and wait scenario");

        send_nops(6);

        tx = step(0);
        tx.dbg_req_i = 1;
        tx.dbg_stall_i = 1;
        tx.dbg_settings_i = 6'b000000;
        put(tx);

        repeat (3) begin
            tx = step(0);
            tx.dbg_req_i = 0;
            tx.dbg_stall_i = 1;
            put(tx);
        end

        $display("[GEN] Debug jump request");

        tx = step(0);
        tx.dbg_stall_i = 1;
        tx.dbg_jump_req_i = 1;
        put(tx);

        tx = step(0);
        tx.dbg_stall_i = 1;
        tx.dbg_jump_req_i = 0;
        put(tx);

        tx = step(0);
        tx.dbg_stall_i = 0;
        put(tx);

        send_nops(8);

        $display("[GEN] Debug single-step settings");

        tx = step(0);
        tx.dbg_settings_i = 6'b000001;
        put(tx);

        send_nops(5);

        $display("[GEN] Debug exception settings");

        tx = step(0);
        tx.dbg_settings_i = 6'b011010;
        put(tx);

        send_nops(5);
    endtask

    task directed_sleep();
        Id_Transaction tx;

        $display("[GEN] WFI sleep and wake scenario");

        send_nops(6);

        tx = step(10);
        tx.next_instr = 32'h1050_0073;
        tx.fetch_enable_i = 0;
        tx.fetch_valid = 1;
        put(tx);

        repeat (5) begin
            tx = step(0);
            tx.next_instr = 32'h0000_0013;
            tx.fetch_enable_i = 0;
            tx.fetch_valid = 0;
            put(tx);
        end

        $display("[GEN] Wake from sleep");

        tx = step(0);
        tx.fetch_enable_i = 1;
        tx.fetch_valid = 1;
        put(tx);

        send_nops(8);

        $display("[GEN] Sleep debug request");

        tx = step(0);
        tx.fetch_enable_i = 0;
        tx.fetch_valid = 0;
        tx.dbg_req_i = 1;
        put(tx);

        repeat (3) begin
            tx = step(0);
            tx.fetch_enable_i = 0;
            tx.fetch_valid = 0;
            tx.dbg_stall_i = 1;
            put(tx);
        end

        tx = step(0);
        tx.fetch_enable_i = 0;
        tx.fetch_valid = 0;
        tx.dbg_stall_i = 0;
        put(tx);

        tx = step(0);
        tx.fetch_enable_i = 1;
        tx.fetch_valid = 1;
        put(tx);

        send_nops(8);
    endtask

    task directed_exceptions();
        Id_Transaction tx;

        $display("[GEN] ECALL scenario");

        send_nops(5);

        tx = step(10);
        tx.next_instr = 32'h0000_0073;
        put(tx);

        send_nops(6);

        $display("[GEN] EBREAK scenario");

        tx = step(10);
        tx.next_instr = 32'h0010_0073;
        tx.dbg_settings_i = 6'b000010;
        put(tx);

        send_nops(6);

        $display("[GEN] MRET scenario");

        tx = step(10);
        tx.next_instr = 32'h3020_0073;
        put(tx);

        send_nops(8);

        $display("[GEN] Illegal instruction scenario");

        tx = step(11);
        tx.next_instr = 32'hFFFF_FFFF;
        put(tx);

        send_nops(6);
    endtask

    task directed_lsu_errors();
        Id_Transaction tx;

        $display("[GEN] LSU load error scenario");

        send_nops(5);

        tx = step(4);
        tx.lsu_load_err_i = 1;
        put(tx);

        tx = step(0);
        tx.lsu_load_err_i = 0;
        put(tx);

        send_nops(5);

        $display("[GEN] LSU store error scenario");

        tx = step(5);
        tx.lsu_store_err_i = 1;
        put(tx);

        tx = step(0);
        tx.lsu_store_err_i = 0;
        put(tx);

        send_nops(5);
    endtask

    task directed_clock_gate();
        Id_Transaction tx;

        $display("[GEN] Clock gating test enable scenario");

        tx = step(0);
        tx.test_en_i = 1;
        put(tx);

        repeat (5) begin
            tx = step(0);
            tx.test_en_i = 1;
            put(tx);
        end

        tx = step(0);
        tx.test_en_i = 0;
        put(tx);

        send_nops(5);
    endtask

    task directed();
        Id_Transaction tx;

        init_regs();

        for (int k = 0; k < 10; k++)
            repeat (30) put(step(k));

        for (int k = 0; k < 10; k++)
            repeat (30) begin
                tx = step(k);
                tx.ex_ready_i = ($urandom_range(0, 2) != 0);
                tx.fetch_valid = ($urandom_range(0, 4) != 0);
                put(tx);
            end

        repeat (40) begin
            tx = step($urandom_range(4, 5));
            tx.data_misaligned_i = ($urandom_range(0, 3) == 0);
            put(tx);
        end

        repeat (60) begin
            tx = step($urandom_range(0, 9));
            tx.dbg_reg_rreq_i = ($urandom_range(0, 2) == 0);
            tx.dbg_reg_raddr_i = $urandom();
            put(tx);
        end

        repeat (20) begin
            tx = step($urandom_range(0, 9));
            tx.dbg_reg_rreq_i = 1;
            tx.dbg_reg_raddr_i = $urandom();
            tx.dbg_reg_wreq_i = 1;
            tx.dbg_reg_waddr_i = $urandom();
            tx.dbg_reg_wdata_i = $urandom();
            put(tx);
        end

        for (int k = 0; k < 40; k++) begin
            tx = step(6);
            tx.branch_decision_i = k[0];
            put(tx);
        end

        repeat (20) put(step(10));
        repeat (20) put(step(11));

        directed_irq();
        directed_debug();
        directed_sleep();
        directed_exceptions();
        directed_lsu_errors();

        dump_regs();
    endtask

    task run();
        Id_Transaction tx;

        directed();
        $display("[GEN] directed done: %0d cycles", gen_count);

        repeat (num_tx) begin
            tx = new();
            if (!tx.randomize())
                $fatal(1, "[GEN] Randomization failed!!");

            tx.init_control_inputs();
            tx.next_instr = Id_Transaction::make_instr(tx.kind);
            put(tx);
        end

        dump_regs();
        done = 1;
    endtask
endclass
