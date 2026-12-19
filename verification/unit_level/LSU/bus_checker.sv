class bus_checker;

    mailbox #(bus_beat) bus2chk;

    int total_beats;
    int total_transactions;
    int errors;

    int current_beats;
    bit current_misaligned;

    bit [31:0] current_base_addr;
    bit [1:0]  current_dtype;
    bit        current_we;
    bit [31:0] current_wdata;
    bit [1:0]  current_reg_off;

    function new(mailbox #(bus_beat) bus2chk);
        this.bus2chk = bus2chk;

        total_beats        = 0;
        total_transactions = 0;
        errors             = 0;
        current_beats      = 0;
    endfunction

    function automatic bit [3:0] expected_first_be(
        bit [1:0] dtype,
        bit [1:0] offset
    );

        case (dtype)

            2'b00: begin
                case (offset)
                    2'b00: return 4'b1111;
                    2'b01: return 4'b1110;
                    2'b10: return 4'b1100;
                    2'b11: return 4'b1000;
                endcase
            end

            2'b01: begin
                case (offset)
                    2'b00: return 4'b0011;
                    2'b01: return 4'b0110;
                    2'b10: return 4'b1100;
                    2'b11: return 4'b1000;
                endcase
            end

            default: begin
                case (offset)
                    2'b00: return 4'b0001;
                    2'b01: return 4'b0010;
                    2'b10: return 4'b0100;
                    2'b11: return 4'b1000;
                endcase
            end

        endcase

        return 4'b0000;
    endfunction

    function automatic bit [3:0] expected_second_be(
        bit [1:0] dtype,
        bit [1:0] offset
    );

        case (dtype)

            2'b00: begin
                case (offset)
                    2'b01: return 4'b0001;
                    2'b10: return 4'b0011;
                    2'b11: return 4'b0111;
                    default: return 4'b0000;
                endcase
            end

            2'b01: begin
                if (offset == 2'b11)
                    return 4'b0001;
                else
                    return 4'b0000;
            end

            default: return 4'b0000;

        endcase
    endfunction

    function automatic bit [31:0] expected_write_data(
        bit [31:0] wdata,
        bit [1:0] offset,
        bit [1:0] reg_off
    );

        bit [1:0] shift;

        shift = offset - reg_off;

        case (shift)
            2'b00: return wdata;
            2'b01: return {wdata[23:0], wdata[31:24]};
            2'b10: return {wdata[15:0], wdata[31:16]};
            2'b11: return {wdata[7:0],  wdata[31:8]};
        endcase

        return wdata;
    endfunction

    task automatic report_error(string message);
        errors++;
        $error("[BUS CHECKER] %s", message);
    endtask

    task check_beat(bus_beat b);

        bit [31:0] expected_addr;
        bit [31:0] expected_wdata;
        bit [3:0]  expected_be;

        if (current_beats == 0) begin

            current_base_addr = b.base_addr;
            current_dtype    = b.dtype;
            current_we       = b.we;
            current_wdata    = b.original_wdata;
            current_reg_off  = b.reg_off;
            current_misaligned = b.misaligned;

        end
        else begin

            if (b.base_addr !== current_base_addr)
                report_error("Base address changed between beats");

            if (b.dtype !== current_dtype)
                report_error("Access type changed between beats");

            if (b.we !== current_we)
                report_error("Write enable changed between beats");

            if (b.original_wdata !== current_wdata)
                report_error("Original write data changed between beats");

        end

        expected_addr = current_base_addr;

        if (current_beats == 1)
            expected_addr = current_base_addr + 32'd4;

        if (b.bus_addr !== expected_addr) begin
            report_error(
                $sformatf(
                    "Beat %0d address mismatch: expected %08h, got %08h",
                    current_beats,
                    expected_addr,
                    b.bus_addr
                )
            );
        end

        if (b.bus_we !== current_we) begin
            report_error(
                $sformatf(
                    "Beat %0d write-enable mismatch: expected %b, got %b",
                    current_beats,
                    current_we,
                    b.bus_we
                )
            );
        end

        if (current_beats == 0)
            expected_be = expected_first_be(
                current_dtype,
                current_base_addr[1:0]
            );
        else
            expected_be = expected_second_be(
                current_dtype,
                current_base_addr[1:0]
            );

        if (b.bus_be !== expected_be) begin
            report_error(
                $sformatf(
                    "Beat %0d BE mismatch: expected %b, got %b",
                    current_beats,
                    expected_be,
                    b.bus_be
                )
            );
        end

        if (current_we) begin

            expected_wdata = expected_write_data(
                current_wdata,
                current_base_addr[1:0],
                current_reg_off
            );

            if (b.bus_wdata !== expected_wdata) begin
                report_error(
                    $sformatf(
                        "Beat %0d write-data mismatch: expected %08h, got %08h",
                        current_beats,
                        expected_wdata,
                        b.bus_wdata
                    )
                );
            end

        end

        b.print();

        current_beats++;
        total_beats++;

    endtask

    task check_end(bus_beat b);

        int expected_count;

        expected_count = current_misaligned ? 2 : 1;

        if (current_beats != expected_count) begin

            report_error(
                $sformatf(
                    "Transaction %0d beat-count mismatch: expected %0d, observed %0d",
                    total_transactions + 1,
                    expected_count,
                    current_beats
                )
            );

        end
        else begin

            $display(
                "[BUS CHECKER] Transaction %0d PASS: %0d beat(s)",
                total_transactions + 1,
                current_beats
            );

        end

        total_transactions++;
        current_beats = 0;

    endtask

    task run();

        bus_beat b;

        forever begin

            bus2chk.get(b);

            if (b.end_transaction)
                check_end(b);
            else
                check_beat(b);

        end

    endtask

    task report();

        $display("");
        $display("========================================");
        $display("          BUS BEAT CHECKER REPORT");
        $display("========================================");

        $display("Transactions checked : %0d", total_transactions);
        $display("Bus beats checked    : %0d", total_beats);
        $display("Errors               : %0d", errors);

        if (errors == 0)
            $display("BUS CHECKER RESULT: PASS");
        else
            $display("BUS CHECKER RESULT: FAIL");

        $display("========================================");

    endtask

endclass
