class bus_beat;

    bit [31:0] base_addr;
    bit [1:0]  dtype;
    bit        we;
    bit [31:0] original_wdata;
    bit [1:0]  reg_off;

    bit [31:0] bus_addr;
    bit [3:0]  bus_be;
    bit [31:0] bus_wdata;
    bit        bus_we;

    int        beat_index;
    bit        misaligned;

    // Marks the end of a logical transaction.
    bit        end_transaction;

    function bus_beat copy();
        bus_beat c;

        c = new();

        c.base_addr       = base_addr;
        c.dtype           = dtype;
        c.we              = we;
        c.original_wdata  = original_wdata;
        c.reg_off         = reg_off;

        c.bus_addr        = bus_addr;
        c.bus_be          = bus_be;
        c.bus_wdata       = bus_wdata;
        c.bus_we          = bus_we;

        c.beat_index      = beat_index;
        c.misaligned      = misaligned;
        c.end_transaction = end_transaction;

        return c;
    endfunction

    function void print();
        if (end_transaction) begin
            $display("[BUS BEAT] END base=%08h", base_addr);
        end
        else begin
            $display(
                "[BUS BEAT] beat=%0d base=%08h addr=%08h type=%0d we=%b BE=%b wdata=%08h mis=%b",
                beat_index,
                base_addr,
                bus_addr,
                dtype,
                bus_we,
                bus_be,
                bus_wdata,
                misaligned
            );
        end
    endfunction

endclass
