class mem_slave;

    virtual lsu_if vif;

    int gnt_delay = 0;
    int rvalid_delay = 1;
    bit immediate_gnt = 0;

    byte unsigned mem [0:4095];
    bit busy = 0;

    typedef struct packed {
        bit [31:0] addr;
        bit [31:0] wdata;
        bit [3:0]  be;
        bit        we;
    } request_t;

    mailbox #(request_t) response_queue = new();

    function new(virtual lsu_if vif);
        this.vif = vif;

        foreach (mem[i])
            mem[i] = i[7:0];
    endfunction

    function bit [31:0] read_word(bit [31:0] a);
        bit [11:0] base;

        base = {a[11:2], 2'b00};

        read_word = {
            mem[base+3],
            mem[base+2],
            mem[base+1],
            mem[base]
        };
    endfunction

    task write_word(bit [31:0] a, bit [31:0] d, bit [3:0] be);
        bit [11:0] base;

        base = {a[11:2], 2'b00};

        if (be[0]) mem[base]   = d[7:0];
        if (be[1]) mem[base+1] = d[15:8];
        if (be[2]) mem[base+2] = d[23:16];
        if (be[3]) mem[base+3] = d[31:24];
    endtask

    task automatic delayed_run();
        forever begin
            @(vif.mem_cb);

            if (!busy && vif.mem_cb.data_req_o === 1'b1) begin
                busy = 1'b1;

                fork
                    begin
                        automatic bit [31:0] a;
                        automatic bit [31:0] wd;
                        automatic bit [3:0] be;
                        automatic bit we;

                        a  = vif.mem_cb.data_addr_o;
                        wd = vif.mem_cb.data_wdata_o;
                        be = vif.mem_cb.data_be_o;
                        we = vif.mem_cb.data_we_o;

                        repeat (gnt_delay)
                            @(vif.mem_cb);

                        if (we)
                            write_word(a, wd, be);

                        vif.mem_cb.data_gnt_mem <= 1'b1;
                        @(vif.mem_cb);
                        vif.mem_cb.data_gnt_mem <= 1'b0;

                        repeat (rvalid_delay)
                            @(vif.mem_cb);

                        vif.mem_cb.data_rdata_i <= read_word(a);
                        vif.mem_cb.data_rvalid_i <= 1'b1;

                        @(vif.mem_cb);
                        vif.mem_cb.data_rvalid_i <= 1'b0;

                        busy = 1'b0;
                    end
                join_none
            end
        end
    endtask

    task automatic immediate_capture_run();
        request_t req;

        forever begin
            @(vif.mem_cb);

            if (vif.mem_cb.data_req_o === 1'b1 &&
                vif.mem_cb.data_gnt_i === 1'b1) begin

                req.addr  = vif.mem_cb.data_addr_o;
                req.wdata = vif.mem_cb.data_wdata_o;
                req.be    = vif.mem_cb.data_be_o;
                req.we    = vif.mem_cb.data_we_o;

                response_queue.put(req);
            end
        end
    endtask

    task automatic immediate_response_run();
        request_t req;

        forever begin
            response_queue.get(req);

            if (req.we)
                write_word(req.addr, req.wdata, req.be);

            repeat (rvalid_delay)
                @(vif.mem_cb);

            vif.mem_cb.data_rdata_i <= read_word(req.addr);
            vif.mem_cb.data_rvalid_i <= 1'b1;

            @(vif.mem_cb);
            vif.mem_cb.data_rvalid_i <= 1'b0;
        end
    endtask

    task run();
        wait (vif.rst_n === 1'b1);

        vif.mem_cb.data_gnt_mem <= 1'b0;
        vif.mem_cb.data_rvalid_i <= 1'b0;
        vif.mem_cb.data_err_i <= 1'b0;
        vif.mem_cb.data_rdata_i <= 32'h0;

        if (immediate_gnt) begin
            fork
                immediate_capture_run();
                immediate_response_run();
            join
        end else begin
            delayed_run();
        end
    endtask

endclass
