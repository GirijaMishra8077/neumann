class Transaction;

    rand logic [31:0] instr_i;
    rand logic [3:0]  imm_sel_i;

    logic [31:0] imm_o;

    // Exercise all 16 possible immediate selector values.
    constraint imm_sel_all {
        imm_sel_i inside {[4'b0000:4'b1111]};
    }

    // Display transaction information.
    task display(string tag);
        $display("[%s] instr_i = %08h | imm_sel_i = %0d | imm_o = %08h",
                 tag, instr_i, imm_sel_i, imm_o);
    endtask

endclass
