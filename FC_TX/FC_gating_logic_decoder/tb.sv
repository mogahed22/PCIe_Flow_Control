// Testbench for fc_gating_logic_decoders
`timescale 1ns/1ps

module fc_gating_logic_decoders_tb;

  // Parameters
  localparam CLK_PERIOD = 10;

  // DUT Parameters
  localparam REQUESTS_HEADER_CREDITS = 1;
  localparam REQUESTS_COMPLETIONS_CREDITS = 1;
  localparam DATA_CREDITS = 1;

  // DUT Signals
  logic clk, rst_n;
  logic init_flag, dl_down, dl_up, running_time;
  logic [7:0] type_of_ptlp, type_of_ptlp_out;
  logic [7:0] ph_credit_consumed, pd_credit_consumed,
              nph_credit_consumed, npd_credit_consumed,
              ch_credit_consumed, cd_credit_consumed;
  logic [7:0] ph_ptlp_required_credits, pd_ptlp_required_credits,
              nph_ptlp_required_credits, npd_ptlp_required_credits,
              ch_ptlp_required_credits, cd_ptlp_required_credits;

  // Instantiate DUT
  fc_gating_logic_decoders #(
    .REQUESTS_HEADER_CREDITS(REQUESTS_HEADER_CREDITS),
    .REQUESTS_COMPLETIONS_CREDITS(REQUESTS_COMPLETIONS_CREDITS),
    .DATA_CREDITS(DATA_CREDITS)
  ) dut (
    .clk(clk),
    .rst_n(rst_n),
    .init_flag(init_flag),
    .dl_down(dl_down),
    .dl_up(dl_up),
    .running_time(running_time),
    .type_of_ptlp(type_of_ptlp),
    .type_of_ptlp_out(type_of_ptlp_out),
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

  // Clock generation
  initial begin
        clk = 0;
        forever begin
            #1 clk = ~clk;
        end
    end

  task reset();
    begin
      rst_n = 0;
      clk = 0;
      init_flag = 0;
      dl_down = 0;
      dl_up = 0;
      running_time = 0;
      type_of_ptlp = 0;
      type_of_ptlp_out = 0;
      #(2*CLK_PERIOD);
      rst_n = 1;
    end
  endtask

  task transition_to_running_time();
    begin
      init_flag = 1; dl_down = 1;
      #(CLK_PERIOD);
      init_flag = 0; dl_down = 0;
      running_time = 1; dl_up = 1;
      #(CLK_PERIOD);
    end
  endtask

  task apply_packet(input [7:0] type_code);
    begin
      type_of_ptlp = type_code;
      type_of_ptlp_out = type_code;
      #(CLK_PERIOD);
    end
  endtask

  initial begin
    reset();
    transition_to_running_time();

    $display("\n---- Applying Request Header Packet ----");
    apply_packet(8'b001_10000); // PH only

    $display("\n---- Applying Request With Data ----");
    apply_packet(8'b010_00000); // PH + PD

    $display("\n---- Applying NPH Only ----");
    apply_packet(8'b000_00001);

    $display("\n---- Applying NPH + NPD ----");
    apply_packet(8'b000_00011);

    $display("\n---- Applying CH Only ----");
    apply_packet(8'b000_01010);

    $display("\n---- Applying CH + CD ----");
    apply_packet(8'b010_01010);

    #(3*CLK_PERIOD);
    $stop;
  end

endmodule
