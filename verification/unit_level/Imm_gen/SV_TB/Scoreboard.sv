
`include "rv32i_defines.vh"

class Scoreboard;

    int pass_count  = 0;
    int fail_count  = 0;
    int total_count = 0;

    mailbox #(Transaction) mon2scb;

    function new(mailbox #(Transaction) mon2scb);
        this.mon2scb = mon2scb;
    endfunction

    task run();
        Transaction tx;
        logic [31:0] expected_data;

        forever begin
            mon2scb.get(tx);
            total_count++;

            expected_data = golden(tx.imm_sel_i, tx.instr_i);

            if (expected_data === tx.imm_o)
                pass_count++;
            else begin
                fail_count++;
                $error("[SCB] MISMATCH sel=%0d instr=%h exp=%h got=%h",
                       tx.imm_sel_i, tx.instr_i,
                       expected_data, tx.imm_o);
            end
        end
    endtask

    // Independent reference model using explicit bit assignments.
    function automatic logic [31:0] golden(
        input logic [3:0]  sel,
        input logic [31:0] instr
    );

        logic [31:0] result;

        result = 32'b0;

        case (sel)

            `IMMB_I: begin
                result[11:0]  = instr[31:20];
                result[31:12] = {20{instr[31]}};
            end

            `IMMB_S: begin
                result[4:0]   = instr[11:7];
                result[11:5]  = instr[31:25];
                result[31:12] = {20{instr[31]}};
            end

            `IMMB_SB: begin
                result[0]     = 1'b0;
                result[4:1]   = instr[11:8];
                result[10:5]  = instr[30:25];
                result[11]    = instr[7];
                result[12]    = instr[31];
                result[31:13] = {19{instr[31]}};
            end

            `IMMB_U: begin
                result[31:12] = instr[31:12];
                result[11:0]  = 12'b0;
            end

            `IMMB_UJ: begin
                result[0]     = 1'b0;
                result[10:1]  = instr[30:21];
                result[11]    = instr[20];
                result[19:12] = instr[19:12];
                result[31:20] = {12{instr[31]}};
            end

            `IMMB_PCINCR: begin
                result = 32'd4;
            end

            default: begin
                result = 32'b0;
            end

        endcase

        return result;

    endfunction

    task report();
        $display("==========================================");
        $display("[SCB] total=%0d pass=%0d fail=%0d",
                 total_count, pass_count, fail_count);
        $display("==========================================");

        if (fail_count == 0 && total_count > 0)
            $display("[SCB] TEST PASSED");
        else
            $display("[SCB] TEST FAILED");
    endtask

endclass
