module TOP #(parameter INFO_SIGNALS = 10 ,  // Width of each data word //size of credit
    parameter BYTES=8,
    parameter FIFO_DEPTH = 64,  // Depth of the FIFO (number of entries) //number of credits
    parameter DW = 4* BYTES,
    parameter DATA_WIDTH = 8*DW, //8*4=32byte or 8*4*8 bits
    parameter BUFFER_TYPE = 3'b000, //PH BUFFER
    parameter CREDIT = 4*DW,
    parameter CREDIT_LIMIT_WIDTH_DATA = 12,
    parameter CREDIT_LIMIT_WIDTH_HDR = 8,
     parameter DATA_OUT = 4*DW
    )
    (
        input   logic                clk,
                logic                rst_n,
                logic                dl_down,
                logic                dl_up,
                logic                running_time,
                logic                init_flag,write_enable,
        input   logic[DATA_WIDTH-1:0]  data_in,    
        input   logic[CREDIT_LIMIT_WIDTH_HDR-1:0]ph_credit_limit_dl,
                logic[CREDIT_LIMIT_WIDTH_DATA-1:0]pd_credit_limit_dl,
                logic[CREDIT_LIMIT_WIDTH_HDR-1:0]nph_credit_limit_dl,
                logic[CREDIT_LIMIT_WIDTH_DATA-1:0]npd_credit_limit_dl,
                logic[CREDIT_LIMIT_WIDTH_HDR-1:0]ch_credit_limit_dl,
                logic[CREDIT_LIMIT_WIDTH_DATA-1:0]cd_credit_limit_dl,

        output  logic                tlp_coming,
                logic                tlp_end,
                logic            [9:0]tlp_length,
                logic            [DATA_OUT-1:0]tlp,
                logic                 full,
                logic                 empty    
    );


logic send_signal;
logic exit_fc_init1;
logic [7:0] type_of_packet;
logic[CREDIT_LIMIT_WIDTH_HDR-1:0]       ph_credit_limit_out,
                                        nph_credit_limit_out,
                                        ch_credit_limit_out,
                                        ph_credit_consumed,
                                        nph_credit_consumed,
                                        ch_credit_consumed,
                                        ph_ptlp_required_credits,
                                        nph_ptlp_required_credits,
                                        ch_ptlp_required_credits;
                                        

logic[CREDIT_LIMIT_WIDTH_DATA-1:0]pd_credit_limit_out, npd_credit_limit_out,cd_credit_limit_out,
pd_credit_consumed,npd_credit_consumed, cd_credit_consumed,
pd_ptlp_required_credits,npd_ptlp_required_credits,cd_ptlp_required_credits;


fifo_tlp_buffer   fifo_dut(
        .clk(clk),.rst_n(rst_n),.write_enable(write_enable),
.init_flag(init_flag),.send_signal(send_signal),.fifo_data_in(data_in),
.fifo_data_out(tlp),.tlp_length(tlp_length),.tlp_coming(tlp_coming),
.tlp_end(tlp_end),.fifo_empty(empty),.fifo_full(full),
.type_of_packet(type_of_packet)
);

credit_limit_controller   credit_limit_controller_dut(
        .init_flag(init_flag),.clk(clk),.dl_down(dl_down),
        .dl_up(dl_up),.running_time(running_time),.rst_n(rst_n),
        .ph_credit_limit_dl(ph_credit_limit_dl),
        .pd_credit_limit_dl(pd_credit_limit_dl),
        .nph_credit_limit_dl(nph_credit_limit_dl),
        .npd_credit_limit_dl(npd_credit_limit_dl),
        .ch_credit_limit_dl(ch_credit_limit_dl),
        .cd_credit_limit_dl(cd_credit_limit_dl),
        .ph_credit_limit_out(ph_credit_limit_out),
        .pd_credit_limit_out(pd_credit_limit_out),
        .nph_credit_limit_out(nph_credit_limit_out),
        .npd_credit_limit_out(npd_credit_limit_out),
        .ch_credit_limit_out(ch_credit_limit_out),
        .cd_credit_limit_out(cd_credit_limit_out),
        .exit_fc_init1(exit_fc_init1)
);


fc_gating_logic_decoders  fc_gating_logic_decoders_dut(
        .clk(clk),.rst_n(rst_n),.init_flag(init_flag),
        .dl_down(dl_down),.dl_up(dl_up),.running_time(running_time),
        .type_of_ptlp(type_of_packet),.type_of_ptlp_out(tlp[7:0]),
        .ph_credit_consumed(ph_credit_consumed),
        .pd_credit_consumed(pd_credit_consumed),
        .nph_credit_consumed(nph_credit_consumed),
        .npd_credit_consumed(npd_credit_consumed),
        .ch_credit_consumed(ch_credit_consumed),
        .cd_credit_consumed(cd_credit_consumed),
        .ph_ptlp_required_credits(ph_ptlp_required_credits),
        .pd_ptlp_required_credits(pd_ptlp_required_credits),
        .nph_ptlp_required_credits(nph_ptlp_required_credits),
        .npd_ptlp_required_credits(npd_ptlp_required_credits),
        .ch_ptlp_required_credits(ch_ptlp_required_credits),
        .cd_ptlp_required_credits(cd_ptlp_required_credits)
);
fc_gating_logic  fc_gating_logic_dut(
        .clk(clk),.rst_n(rst_n),.init_flag(init_flag),.type_of_ptlp(type_of_packet),
        .dl_down(dl_down),.dl_up(dl_up),.running_time(running_time),
        .ph_credit_limit(ph_credit_limit_out),
        .pd_credit_limit(pd_credit_limit_out),
        .nph_credit_limit(nph_credit_limit_out),
        .npd_credit_limit(npd_credit_limit_out),
        .ch_credit_limit(ch_credit_limit_out),
        .cd_credit_limit(cd_credit_limit_out),
        .ph_credit_consumed(ph_credit_consumed),
        .pd_credit_consumed(pd_credit_consumed),
        .nph_credit_consumed(nph_credit_consumed),
        .npd_credit_consumed(npd_credit_consumed),
        .ch_credit_consumed(ch_credit_consumed),
        .cd_credit_consumed(cd_credit_consumed),
        .ph_ptlp_required_credits(ph_ptlp_required_credits),
        .pd_ptlp_required_credits(pd_ptlp_required_credits),
        .nph_ptlp_required_credits(nph_ptlp_required_credits),
        .npd_ptlp_required_credits(npd_ptlp_required_credits),
        .ch_ptlp_required_credits(ch_ptlp_required_credits),
        .cd_ptlp_required_credits(cd_ptlp_required_credits),
        .send_ptlp(send_signal)
);



endmodule