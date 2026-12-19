`include "rv32i_defines.vh"

class Coverage_file;

    mailbox #(Transaction) mon2cov;
    Transaction tx;

    logic [3:0]  imm_sel_i;
    logic [31:0] instr_i;
    logic [31:0] imm_o;

    covergroup cg;
        option.per_instance = 1;

        // Explicit coverage for every possible 4-bit selector encoding.
        cp_sel : coverpoint imm_sel_i {
            bins sel_0  = {4'h0};  // IMMB_I
            bins sel_1  = {4'h1};  // IMMB_S
            bins sel_2  = {4'h2};  // IMMB_U
            bins sel_3  = {4'h3};  // IMMB_PCINCR
            bins sel_4  = {4'h4};  // IMMB_S2 (RTL default)
            bins sel_5  = {4'h5};  // IMMB_S3 (RTL default)
            bins sel_6  = {4'h6};  // IMMB_VS (RTL default)
            bins sel_7  = {4'h7};  // IMMB_VU (RTL default)
            bins sel_8  = {4'h8};  // IMMB_SHUF (RTL default)
            bins sel_9  = {4'h9};  // IMMB_CLIP (RTL default)
            bins sel_10 = {4'hA};  // Reserved encoding
            bins sel_11 = {4'hB};  // IMMB_BI (RTL default)
            bins sel_12 = {4'hC};  // IMMB_UJ
            bins sel_13 = {4'hD};  // IMMB_SB
            bins sel_14 = {4'hE};  // Reserved encoding
            bins sel_15 = {4'hF};  // Reserved encoding
        }

        // Input instruction sign.
        cp_sign : coverpoint instr_i[31] {
            bins negative = {1'b1};
            bins positive = {1'b0};
        }

        // Directed instruction patterns.
        cp_instr_pattern : coverpoint instr_i {
            bins zero         = {32'h00000000};
            bins all_ones     = {32'hFFFFFFFF};
            bins sign_only    = {32'h80000000};
            bins max_positive = {32'h7FFFFFFF};
            bins mixed        = {32'hA5C369F0};
        }

        // Every selector encoding must see every directed pattern.
        x_sel_pattern : cross cp_sel, cp_instr_pattern;

        // Result sign.
        cp_imm_sign : coverpoint imm_o[31] {
            bins negative = {1'b1};
            bins positive = {1'b0};
        }

        // Result alignment / low-bit behavior.
        cp_imm_low2 : coverpoint imm_o[1:0] {
            bins low_00 = {2'b00};
            bins low_01 = {2'b01};
            bins low_10 = {2'b10};
            bins low_11 = {2'b11};
        }

        // Input sign behavior for every selector.
        x_sel_sign : cross cp_sel, cp_sign;

    endgroup

    function new(mailbox #(Transaction) mon2cov);
        this.mon2cov = mon2cov;
        cg = new();
    endfunction

    task run();
        forever begin
            mon2cov.get(tx);

            imm_sel_i = tx.imm_sel_i;
            instr_i   = tx.instr_i;
            imm_o     = tx.imm_o;

            cg.sample();
        end
    endtask

    function void report();
        $display("==========================================");
        $display("[COV] Functional coverage = %.2f %%",
                 cg.get_coverage());
        $display("==========================================");
    endfunction

endclass
