`timescale 1ns/1ps

module tb_fc_gating_logic;

  parameter FIELD_SIZE = 12;

  // Inputs
  logic clk;
  logic rst_n;
  logic init_flag, dl_down, dl_up, running_time;
  logic [FIELD_SIZE-1:0] ph_credit_limit, ph_ptlp_required_credits, ph_credit_consumed;
  logic [FIELD_SIZE-1:0] pd_credit_limit, pd_ptlp_required_credits, pd_credit_consumed;
  logic [FIELD_SIZE-1:0] nph_credit_limit, nph_ptlp_required_credits, nph_credit_consumed;
  logic [FIELD_SIZE-1:0] npd_credit_limit, npd_ptlp_required_credits, npd_credit_consumed;
  logic [FIELD_SIZE-1:0] ch_credit_limit, ch_ptlp_required_credits, ch_credit_consumed;
  logic [FIELD_SIZE-1:0] cd_credit_limit, cd_ptlp_required_credits, cd_credit_consumed;
  logic [7:0] type_of_ptlp;

  // Output
  logic send_ptlp;


logic [5:0]counter=0;
  // DUT Instance
  fc_gating_logic #(.FIELD_SIZE(FIELD_SIZE)) dut (
    .clk(clk), .rst_n(rst_n), .init_flag(init_flag), .dl_down(dl_down), .dl_up(dl_up), .running_time(running_time),
    .ph_credit_limit(ph_credit_limit), .ph_ptlp_required_credits(ph_ptlp_required_credits), .ph_credit_consumed(ph_credit_consumed),
    .pd_credit_limit(pd_credit_limit), .pd_ptlp_required_credits(pd_ptlp_required_credits), .pd_credit_consumed(pd_credit_consumed),
    .nph_credit_limit(nph_credit_limit), .nph_ptlp_required_credits(nph_ptlp_required_credits), .nph_credit_consumed(nph_credit_consumed),
    .npd_credit_limit(npd_credit_limit), .npd_ptlp_required_credits(npd_ptlp_required_credits), .npd_credit_consumed(npd_credit_consumed),
    .ch_credit_limit(ch_credit_limit), .ch_ptlp_required_credits(ch_ptlp_required_credits), .ch_credit_consumed(ch_credit_consumed),
    .cd_credit_limit(cd_credit_limit), .cd_ptlp_required_credits(cd_ptlp_required_credits), .cd_credit_consumed(cd_credit_consumed),
    .type_of_ptlp(type_of_ptlp), .send_ptlp(send_ptlp)
  );

  // Clock Generation
  initial begin
    clk = 0;
    forever begin
      #5 clk = ~clk;
    end
  end

  task reset_phase();
    rst_n = 0;
    repeat(3) @(posedge clk);
  endtask

  task DL_DOWN_State();
    rst_n = 1;
    dl_down = 1;
    init_flag = 0;
    dl_up = 0;
    running_time = 0;
    ph_credit_limit = 64; ph_ptlp_required_credits=10; ph_credit_consumed=250;
    pd_credit_limit=64; pd_ptlp_required_credits=10; pd_credit_consumed=240;
    nph_credit_limit=64; nph_ptlp_required_credits=5; nph_credit_consumed=250;
    npd_credit_limit=64; npd_ptlp_required_credits=20; npd_credit_consumed=220;
    ch_credit_limit=64; ch_ptlp_required_credits=20; ch_credit_consumed=250;
    cd_credit_limit=64; cd_ptlp_required_credits=20; cd_credit_consumed=100;
    repeat(3) @(posedge clk);
  endtask

  task INITIALIZATION_state();
    rst_n = 1;
    dl_down = 1;
    init_flag = 1;
    dl_up = 0;
    running_time = 0;
    ph_credit_limit = 64; ph_ptlp_required_credits=10; ph_credit_consumed=250;
    pd_credit_limit=64; pd_ptlp_required_credits=10; pd_credit_consumed=240;
    nph_credit_limit=64; nph_ptlp_required_credits=5; nph_credit_consumed=250;
    npd_credit_limit=64; npd_ptlp_required_credits=20; npd_credit_consumed=220;
    ch_credit_limit=64; ch_ptlp_required_credits=20; ch_credit_consumed=250;
    cd_credit_limit=64; cd_ptlp_required_credits=20; cd_credit_consumed=100;
    repeat(3) @(posedge clk);
  endtask


  task RUNNING_TIME_state();
    rst_n = 1;
    dl_down = 0;
    init_flag = 0;
    dl_up = 1;
    running_time = 1;
    repeat(6) begin
    ph_credit_limit = 64; ph_ptlp_required_credits=5; ph_credit_consumed=60;
    pd_credit_limit=64; pd_ptlp_required_credits=2; pd_credit_consumed=60;
    nph_credit_limit=64; nph_ptlp_required_credits=4; nph_credit_consumed=20;
    npd_credit_limit=64; npd_ptlp_required_credits=10; npd_credit_consumed=35;
    ch_credit_limit=64; ch_ptlp_required_credits=7; ch_credit_consumed=5;
    cd_credit_limit=64; cd_ptlp_required_credits=3; cd_credit_consumed=10;
    counter = counter +1 ;
    case(counter)
      1,7:type_of_ptlp = 8'b001_1000;
      2,8:type_of_ptlp = 8'b010_00000;
      3,9:type_of_ptlp = 8'b000_00000;
      4,10: type_of_ptlp = 8'b0000_0011;
      5,11: type_of_ptlp = 8'b000_01010;
      6,12: type_of_ptlp = 8'b010_01010;
    endcase
    @(posedge clk);
    end
  endtask



  

  // Stimulus
  initial begin
    reset_phase();
    DL_DOWN_State();
    INITIALIZATION_state();
    RUNNING_TIME_state();
    $stop;
  end

endmodule
