
class coverage_inf;

    mailbox #(transaction) mon2cov;

    bit [5:0]  s_op;
    bit [31:0] s_a, s_b;
    bit        s_cmp, s_eq;

    bit [1:0] unsigned_rel;
    bit [1:0] signed_rel;

    int sample_count = 0;

    covergroup cg;
        option.per_instance = 1;

        // All 22 ALU operations
        cp_op : coverpoint s_op {
            bins add={`ALU_ADD}; bins sub={`ALU_SUB};
            bins b_and={`ALU_AND}; bins b_or={`ALU_OR};
            bins b_xor={`ALU_XOR};
            bins sll={`ALU_SLL}; bins srl={`ALU_SRL};
            bins sra={`ALU_SRA};
            bins eq={`ALU_EQ}; bins ne={`ALU_NE};
            bins gtu={`ALU_GTU}; bins geu={`ALU_GEU};
            bins ltu={`ALU_LTU}; bins leu={`ALU_LEU};
            bins gts={`ALU_GTS}; bins ges={`ALU_GES};
            bins lts={`ALU_LTS}; bins les={`ALU_LES};
            bins slts={`ALU_SLTS}; bins sltu={`ALU_SLTU};
            bins slets={`ALU_SLETS}; bins sletu={`ALU_SLETU};
        }

        // Operand values
        cp_a : coverpoint s_a {
            bins zero={32'h0};
            bins one={32'h1};
            bins ones={32'hFFFF_FFFF};
            bins maxp={32'h7FFF_FFFF};
            bins minn={32'h8000_0000};
            bins mid=default;
        }

        cp_b : coverpoint s_b {
            bins zero={32'h0};
            bins one={32'h1};
            bins ones={32'hFFFF_FFFF};
            bins maxp={32'h7FFF_FFFF};
            bins minn={32'h8000_0000};
            bins mid=default;
        }

        // Operand signs
        cp_sa : coverpoint s_a[31] {
            bins pos={0};
            bins neg={1};
        }

        cp_sb : coverpoint s_b[31] {
            bins pos={0};
            bins neg={1};
        }

        // Comparison output
        cp_cmp : coverpoint s_cmp {
            bins lo={0};
            bins hi={1};
        }

        // Equality output from DUT
        cp_eq : coverpoint s_eq {
            bins ne={0};
            bins eq={1};
        }

        // Shift amount: lower five bits of operand B
        cp_shift_amt : coverpoint s_b[4:0] {
            bins shift_0  = {0};
            bins shift_1  = {1};
            bins shift_2  = {2};
            bins shift_30 = {30};
            bins shift_31 = {31};
            bins other    = {[3:29]};
        }

        // Shift operations only
        cp_shift_op : coverpoint s_op {
            bins shift_ops = {
                `ALU_SLL, `ALU_SRL, `ALU_SRA
            };
        }

        // Unsigned operand relationship
        cp_unsigned_rel : coverpoint unsigned_rel {
            bins less    = {0};
            bins equal   = {1};
            bins greater = {2};
        }

        // Signed operand relationship
        cp_signed_rel : coverpoint signed_rel {
            bins less    = {0};
            bins equal   = {1};
            bins greater = {2};
        }

        // Cross coverage
        x_op_cmp : cross cp_op, cp_cmp;
        x_sign   : cross cp_sa, cp_sb;
        x_shift  : cross cp_shift_op, cp_shift_amt;

    endgroup

    function new(mailbox #(transaction) mon2cov);
        this.mon2cov = mon2cov;
        cg = new();
    endfunction

    task run(int expected_count);
        transaction tr;

        repeat (expected_count) begin
            mon2cov.get(tr);

            s_op  = tr.operator;
            s_a   = tr.operand_a;
            s_b   = tr.operand_b;
            s_cmp = tr.comparison_result;
            s_eq  = tr.is_equal_result;

            // Unsigned relationship
            if (s_a < s_b)
                unsigned_rel = 0;
            else if (s_a == s_b)
                unsigned_rel = 1;
            else
                unsigned_rel = 2;

            // Signed relationship
            if ($signed(s_a) < $signed(s_b))
                signed_rel = 0;
            else if ($signed(s_a) == $signed(s_b))
                signed_rel = 1;
            else
                signed_rel = 2;

            cg.sample();
            sample_count++;
        end
    endtask

    function void report();
        $display("========== COVERAGE ==========");
        $display(" Samples = %0d", sample_count);
        $display(" Functional coverage = %0.2f %%",
                 cg.get_coverage());
        $display("==============================");
    endfunction

endclass
