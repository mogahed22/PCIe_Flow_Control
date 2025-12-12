`timescale 1ns/1ps

module tb_FC_gating_logic();

  // Parameters matching DUT
  parameter INFO_SIGNALS = 10;
  parameter BYTES = 8;
  parameter FIFO_DEPTH = 65;
  parameter DW = 4*BYTES;
  parameter DATA_WIDTH = 5*DW;
  parameter BUFFER_TYPE = 3'b000;

  // Inputs
  reg [INFO_SIGNALS-1:0] PH_credit_consumed;
  reg [INFO_SIGNALS-1:0] PD_credit_consumed;
  reg [INFO_SIGNALS-1:0] NPH_credit_consumed;
  reg [INFO_SIGNALS-1:0] NPD_credit_consumed;
  reg [INFO_SIGNALS-1:0] CH_credit_consumed;
  reg [INFO_SIGNALS-1:0] CD_credit_consumed;
  reg [INFO_SIGNALS-1:0] PH_credit_limit;
  reg [INFO_SIGNALS-1:0] PD_credit_limit;
  reg [INFO_SIGNALS-1:0] NPH_credit_limit;
  reg [INFO_SIGNALS-1:0] NPD_credit_limit;
  reg [INFO_SIGNALS-1:0] CH_credit_limit;
  reg [INFO_SIGNALS-1:0] CD_credit_limit;
  reg [INFO_SIGNALS-1:0] ptlp;
  reg clk;
  reg [7:0] type_of_packet;

  // Output
  wire send_signal;

  // Instantiate DUT
  FC_gating_logic #(
    .INFO_SIGNALS(INFO_SIGNALS),
    .BYTES(BYTES),
    .FIFO_DEPTH(FIFO_DEPTH),
    .DW(DW),
    .DATA_WIDTH(DATA_WIDTH),
    .BUFFER_TYPE(BUFFER_TYPE)
  ) dut (
    .PH_credit_consumed(PH_credit_consumed),
    .PD_credit_consumed(PD_credit_consumed),
    .NPH_credit_consumed(NPH_credit_consumed),
    .NPD_credit_consumed(NPD_credit_consumed),
    .CH_credit_consumed(CH_credit_consumed),
    .CD_credit_consumed(CD_credit_consumed),
    .PH_credit_limit(PH_credit_limit),
    .PD_credit_limit(PD_credit_limit),
    .NPH_credit_limit(NPH_credit_limit),
    .NPD_credit_limit(NPD_credit_limit),
    .CH_credit_limit(CH_credit_limit),
    .CD_credit_limit(CD_credit_limit),
    .ptlp(ptlp),
    .clk(clk),
    .type_of_packet(type_of_packet),
    .send_signal(send_signal)
  );

  // Clock Generation (100MHz)
  initial begin
    clk = 0;
    forever #5 clk = ~clk;
  end

  // Main Test Sequence
  initial begin
    // Initialize
    PH_credit_consumed = 0;
    PD_credit_consumed = 0;
    NPH_credit_consumed = 0;
    NPD_credit_consumed = 0;
    CH_credit_consumed = 0;
    CD_credit_consumed = 0;
    PH_credit_limit = 100;
    PD_credit_limit = 100;
    NPH_credit_limit = 100;
    NPD_credit_limit = 100;
    CH_credit_limit = 100;
    CD_credit_limit = 100;
    ptlp = 1;
    type_of_packet = 0;
    
    #5; // Wait for initial clock

      //posted header
      //initialization
      @(posedge clk);
      type_of_packet =  8'b00110000;
      PH_credit_consumed = 20;
      PH_credit_limit = 30;
      ptlp= 5;
      repeat(20)@(posedge clk);
      
      //buffer full up
       @(posedge clk);
      type_of_packet =  8'b00110000;
      PH_credit_consumed = PH_credit_consumed+20;
      PH_credit_limit = PH_credit_limit+ 30;
      ptlp= 10;
     repeat(20)@(posedge clk);

      //rollover
       @(posedge clk);
      type_of_packet = 8'b00110000;
      PH_credit_consumed = 20;
      PH_credit_limit = 30;
      ptlp= 12;
     repeat(20)@(posedge clk);

     @(posedge clk);
      type_of_packet =  8'b00110000;
      PH_credit_consumed = 20;
      PH_credit_limit = 30;
      ptlp= 5;
      repeat(20)@(posedge clk);

//**************************************************************************************************************
      // posted header with data
      //initialization
      @(posedge clk);
      type_of_packet =  8'b010_00000;
      PH_credit_consumed = 20;
      PH_credit_limit = 30;
      PD_credit_consumed = 20;
      PD_credit_limit = 30;
      ptlp= 5;
      repeat(20)@(posedge clk);
      
      //buffer full up
       @(posedge clk);
      type_of_packet =  8'b010_00000;
      PH_credit_consumed = 20;
      PH_credit_limit = 30;
      PD_credit_consumed = 20;
      PD_credit_limit = 30;
      ptlp= 10;
      repeat(20)@(posedge clk);

      //rollover
      @(posedge clk);
      type_of_packet =  8'b010_00000;
      PH_credit_consumed = 20;
      PH_credit_limit = 30;
      PD_credit_consumed = 20;
      PD_credit_limit = 30;
      ptlp= 15;
      repeat(20)@(posedge clk);


      @(posedge clk);
      type_of_packet =  8'b010_00000;
      PH_credit_consumed = 20;
      PH_credit_limit = 30;
      PD_credit_consumed = 20;
      PD_credit_limit = 30;
      ptlp= 5;
      repeat(20)@(posedge clk);

      $stop;
    end
   

    /*$display("=== Test 1: Basic Packet Type Routing ===");
    test_packet_types();

    $display("=== Test 2: Credit Limit Conditions ===");
    test_credit_limits();

    $display("=== Test 3: Boundary Conditions ===");
    test_boundary_conditions();

    $display("=== Test 4: PTLP Variations ===");
    test_ptlp_variations();

    $display("=== Test 5: Credit Rollover ===");
    test_credit_rollover();

    $display("=== All Tests Completed ===");
    #100;
    $finish;*/
  //end

 /* // Test Tasks
  task test_packet_types();
    begin
      // Test PH packet type
      type_of_packet = 8'b001_1000;
      @(posedge clk);
      #1;
      verify_send_condition(PH_credit_limit, PH_credit_consumed, "PH");

      // Test PD packet type
      type_of_packet = 8'b010_00000;
      @(posedge clk);
      #1;
      verify_send_condition(PD_credit_limit, PD_credit_consumed, "PD");

      // Test NPH packet type
      type_of_packet = 8'b000_00000;
      @(posedge clk);
      #1;
      verify_send_condition(NPH_credit_limit, NPH_credit_consumed, "NPH");

      // Test NPD packet type (011)
      type_of_packet = 8'b000_00011;
      @(posedge clk);
      #1;
      verify_send_condition(NPD_credit_limit, NPD_credit_consumed, "NPD");

      // Test CH packet type
      type_of_packet = 8'b000_01010;
      @(posedge clk);
      #1;
      verify_send_condition(CH_credit_limit, CH_credit_consumed, "CH");

      // Test CD packet type
      type_of_packet = 8'b010_01010;
      @(posedge clk);
      #1;
      verify_send_condition(CD_credit_limit, CD_credit_consumed, "CD");
    end
  endtask

  task verify_send_condition(input [INFO_SIGNALS-1:0] limit, consumed, input string name);
    begin
      automatic logic expected = ((limit - (consumed + ptlp) % 256) <= 128);
      if (send_signal === expected)
        $display("PASS: %s packet send_signal = %b (expected %b)", name, send_signal, expected);
      else
        $error("FAIL: %s packet send_signal = %b (expected %b)", name, send_signal, expected);
    end
  endtask

  task test_credit_limits();
    begin
      // Test with plenty of credits
      type_of_packet = 8'b001_1000;
      PH_credit_consumed = 0;
      PH_credit_limit = 200;
      @(posedge clk);
      #1;
      if (send_signal)
        $display("PASS: Send signal active with sufficient credits");
      else
        $error("FAIL: Send signal inactive with sufficient credits");

      // Test with just enough credits
      PH_credit_consumed = 150;
      PH_credit_limit = 180;
      @(posedge clk);
      #1;
      if (send_signal)
        $display("PASS: Send signal active with marginal credits");
      else
        $error("FAIL: Send signal inactive with marginal credits");

      // Test with insufficient credits
      PH_credit_consumed = 180;
      PH_credit_limit = 200;
      @(posedge clk);
      #1;
      if (!send_signal)
        $display("PASS: Send signal inactive with insufficient credits");
      else
        $error("FAIL: Send signal active with insufficient credits");
    end
  endtask

  task test_boundary_conditions();
    begin
      // Test exactly at the threshold
      type_of_packet = 8'b001_1000;
      PH_credit_consumed = 72;
      PH_credit_limit = 200;
      @(posedge clk);
      #1;
      if (send_signal)
        $display("PASS: Send signal active at threshold (200-72-1=127 <= 128)");
      else
        $error("FAIL: Send signal inactive at threshold");

      // Test just below threshold
      PH_credit_consumed = 73;
      @(posedge clk);
      #1;
      if (!send_signal)
        $display("PASS: Send signal inactive below threshold (200-73-1=126 <= 128)");
      else
        $error("FAIL: Send signal active below threshold");
    end
  endtask

  task test_ptlp_variations();
    begin
      type_of_packet = 8'b001_1000;
      
      // Test with PTLP = 1
      ptlp = 1;
      PH_credit_consumed = 0;
      PH_credit_limit = 130;
      @(posedge clk);
      #1;
      if (send_signal)
        $display("PASS: Send signal active with PTLP=1 (130-0-1=129 > 128)");
      else
        $error("FAIL: Send signal inactive with PTLP=1");

      // Test with PTLP = 10
      ptlp = 10;
      @(posedge clk);
      #1;
      if (!send_signal)
        $display("PASS: Send signal inactive with PTLP=10 (130-0-10=120 <= 128)");
      else
        $error("FAIL: Send signal active with PTLP=10");
    end
  endtask

  task test_credit_rollover();
    begin
      type_of_packet = 8'b001_1000;
      
      // Test credit counter rollover (mod 256 behavior)
      PH_credit_consumed = 200;
      PH_credit_limit = 50; // Results in (50-200-1) mod 256 = 105
      @(posedge clk);
      #1;
      if (send_signal)
        $display("PASS: Send signal correct during credit rollover");
      else
        $error("FAIL: Send signal incorrect during credit rollover");
    end
  endtask

  // Monitor
  always @(posedge clk) begin
    $display("[%0t] Type: %h PTLP: %0d PH_cred: %0d/%0d Send: %b",
      $time, type_of_packet, ptlp, PH_credit_consumed, PH_credit_limit, send_signal);
  end*/

endmodule