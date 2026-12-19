
class monitor;

    virtual lsu_if vif;

    mailbox #(transaction) mon2scb;
    mailbox #(transaction) mon2cov;
    mailbox #(bus_beat)    bus2chk;

    int mon_count = 0;

    function new(
        virtual lsu_if vif,
        mailbox #(transaction) mon2scb,
        mailbox #(transaction) mon2cov,
        mailbox #(bus_beat) bus2chk
    );
        this.vif     = vif;
        this.mon2scb = mon2scb;
        this.mon2cov = mon2cov;
        this.bus2chk = bus2chk;
    endfunction

    task run();

        transaction tr;
        bus_beat    bb;

        bit [31:0] q_addr, q_wdata;
        bit [1:0]  q_type, q_reg_off;
        bit        q_we, q_sext;
        bit [3:0]  q_be;
        bit        q_mis;

        bit        capture_pending;
        int        q_beats;

        capture_pending = 1'b0;
        q_beats = 0;

        wait (vif.rst_n === 1'b1);

        forever begin

            @(vif.mon_cb);

            if ((vif.mon_cb.data_req_o === 1'b1) &&
                (vif.mon_cb.data_gnt_i === 1'b1)) begin

                if (!capture_pending) begin

                    q_addr    = vif.mon_cb.adder_result_ex_i;
                    q_type    = vif.mon_cb.data_type_ex_i;
                    q_we      = vif.mon_cb.data_we_ex_i;
                    q_sext    = vif.mon_cb.data_sign_ext_ex_i;
                    q_wdata   = vif.mon_cb.data_wdata_ex_i;
                    q_reg_off = vif.mon_cb.data_reg_offset_ex_i;
                    q_be      = vif.mon_cb.data_be_o;

                    q_mis =
                        ((q_type == 2'b00) &&
                         (q_addr[1:0] != 2'b00)) ||
                        ((q_type == 2'b01) &&
                         (q_addr[1:0] == 2'b11));

                    capture_pending = 1'b1;
                    q_beats = 0;
                end

                bb = new();

                bb.base_addr       = q_addr;
                bb.dtype           = q_type;
                bb.we              = q_we;
                bb.original_wdata  = q_wdata;
                bb.reg_off         = q_reg_off;

                bb.bus_addr        = vif.mon_cb.data_addr_o;
                bb.bus_be          = vif.mon_cb.data_be_o;
                bb.bus_wdata       = vif.mon_cb.data_wdata_o;
                bb.bus_we          = vif.mon_cb.data_we_o;

                bb.beat_index      = q_beats;
                bb.misaligned      = q_mis;
                bb.end_transaction = 1'b0;

                bus2chk.put(bb.copy());

                q_beats++;
            end

            if (vif.mon_cb.data_valid_o === 1'b1) begin

                tr = new();

                tr.addr       = q_addr;
                tr.dtype      = q_type;
                tr.we         = q_we;
                tr.sext       = q_sext;
                tr.wdata      = q_wdata;
                tr.be         = q_be;
                tr.misaligned = q_mis;
                tr.rdata_ex   = vif.mon_cb.data_rdata_ex_o;

                mon2scb.put(tr.copy());
                mon2cov.put(tr.copy());

                bb = new();

                bb.base_addr       = q_addr;
                bb.dtype           = q_type;
                bb.we              = q_we;
                bb.original_wdata  = q_wdata;
                bb.reg_off         = q_reg_off;
                bb.beat_index      = q_beats;
                bb.misaligned      = q_mis;
                bb.end_transaction = 1'b1;

                bus2chk.put(bb.copy());

                mon_count++;
                capture_pending = 1'b0;
                q_beats = 0;

            end
        end

    endtask

endclass
