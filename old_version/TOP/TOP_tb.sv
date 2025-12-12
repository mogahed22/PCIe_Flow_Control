`timescale 1ns/1ps

module tb_TOP();

  // Parameters matching DUT
  parameter INFO_SIGNALS = 10;
  parameter BYTES = 8;
  parameter FIFO_DEPTH = 64;
  parameter DW = 4*BYTES;
  parameter DATA_WIDTH = 5*DW;
  parameter BUFFER_TYPE = 3'b000;

  // Clock and Reset
  reg clk;
  reg rst_n;
  reg wr_en;

  // Data Signals
  reg [DATA_WIDTH-1:0] data_in;
  wire [DATA_WIDTH-1:0] ph_data_out, pd_data_out, nph_data_out, npd_data_out, ch_data_out, cd_data_out;
  reg [DATA_WIDTH-1:0] debug_mem [FIFO_DEPTH-1:0];
  
  // Status Signals
  wire ph_full, ph_empty, pd_full, pd_empty, nph_full, nph_empty, npd_full, npd_empty;
  wire ch_full, ch_empty, cd_full, cd_empty, tx_full, tx_empty;
  wire [INFO_SIGNALS-1:0] ph_credit_limit, pd_credit_limit, nph_credit_limit, npd_credit_limit;
  wire [INFO_SIGNALS-1:0] ch_credit_limit, cd_credit_limit;

  // Instantiate DUT
  top #(
    .INFO_SIGNALS(INFO_SIGNALS),
    .BYTES(BYTES),
    .FIFO_DEPTH(FIFO_DEPTH),
    .DW(DW),
    .DATA_WIDTH(DATA_WIDTH),
    .BUFFER_TYPE(BUFFER_TYPE)
  ) dut (
    .data_in(data_in),
    .ph_data_out(ph_data_out),
    .pd_data_out(pd_data_out),
    .nph_data_out(nph_data_out),
    .npd_data_out(npd_data_out),
    .ch_data_out(ch_data_out),
    .cd_data_out(cd_data_out),
    .ph_full(ph_full),
    .ph_empty(ph_empty),
    .pd_full(pd_full),
    .pd_empty(pd_empty),
    .nph_full(nph_full),
    .nph_empty(nph_empty),
    .npd_full(npd_full),
    .npd_empty(npd_empty),
    .ch_full(ch_full),
    .ch_empty(ch_empty),
    .cd_full(cd_full),
    .cd_empty(cd_empty),
    .tx_full(tx_full),
    .tx_empty(tx_empty),
    .clk(clk),
    .wr_en(wr_en),
    .rst_n(rst_n),
    .debug_mem(debug_mem)
  );

  // Clock Generation (100MHz)
  initial begin
    clk = 0;
    forever #5 clk = ~clk;
  end

  // Reset Generation
  initial begin
    rst_n = 0;
    wr_en = 0;
    data_in = 0;
    #100 rst_n = 1;
  end

  // Main Test Sequence
  initial begin
    // Wait for reset to complete
    wait(rst_n);
    #20;
    
    $display("=== Test 1: Basic Data Flow ===");
    test_basic_flow();
    
    $display("=== Test 2: TX FIFO Full Condition ===");
    test_tx_full();
    
    $display("=== Test 3: RX Buffer Full Conditions ===");
    test_rx_buffers_full();
    
    $display("=== Test 4: Credit Flow Control ===");
    test_credit_flow();
    
    $display("=== Test 5: Simultaneous Operations ===");
    test_simultaneous_ops();
    
    $display("=== Test 6: Reset Recovery ===");
    test_reset_recovery();
    
    $display("=== All Tests Completed ===");
    #100;
    $stop;
  end

  // Test Tasks
  task test_basic_flow();
    begin
      // Test Posted Header
      data_in = {32'h0100_1111}; // PH TLP
      wr_en = 1;
      @(posedge clk);
      wr_en = 0;
      
      // Verify PH buffer
      wait(!ph_empty);
      if (ph_data_out[31:0] === data_in[31:0])
        $display("PASS: PH data matched");
      else
        $error("FAIL: PH data mismatch");
      
      // Test Completion Data
      data_in = {32'h4A00_0000, 160'hDEAD_BEEF_1234_5678_9ABC_DEF0}; // CD TLP
      wr_en = 1;
      @(posedge clk);
      wr_en = 0;
      
      // Verify CD buffer
      wait(!cd_empty);
      if (cd_data_out === data_in)
        $display("PASS: CD data matched");
      else
        $error("FAIL: CD data mismatch");
    end
  endtask

  task test_tx_full();
    begin
      // Fill TX FIFO
      wr_en = 1;
      repeat(FIFO_DEPTH) begin
        data_in = $random();
        @(posedge clk);
      end
      wr_en = 0;
      
      // Verify TX full
      if (tx_full)
        $display("PASS: TX FIFO full detected");
      else
        $error("FAIL: TX FIFO full not detected");
      
      // Attempt overflow
      data_in = $random();
      wr_en = 1;
      @(posedge clk);
      wr_en = 0;
      
      // Verify no data loss
      if (dut.tx.debug_mem[0] === data_in)
        $display("PASS: TX FIFO prevented overflow");
      else
        $error("FAIL: TX FIFO overflow occurred");
    end
  endtask

  task test_rx_buffers_full();
    begin
      // Fill PH buffer
      wr_en = 1;
      data_in = {32'h0100_0000, 160'h0}; // PH TLP
      repeat(FIFO_DEPTH) @(posedge clk);
      wr_en = 0;
      
      // Verify PH full
      if (ph_full)
        $display("PASS: PH buffer full detected");
      else
        $error("FAIL: PH buffer full not detected");
      
      // Fill NPD buffer
      wr_en = 1;
      data_in = {32'h0000_0001, 160'h0}; // NPD TLP
      repeat(FIFO_DEPTH) @(posedge clk);
      wr_en = 0;
      
      // Verify NPD full
      if (npd_full)
        $display("PASS: NPD buffer full detected");
      else
        $error("FAIL: NPD buffer full not detected");
    end
  endtask

  task test_credit_flow();
    begin
      // Initial credit check
      if (ph_credit_limit == {BUFFER_TYPE, FIFO_DEPTH})
        $display("PASS: Initial PH credits correct");
      else
        $error("FAIL: Initial PH credits incorrect");
      
      // Consume PH credits
      wr_en = 1;
      data_in = {32'h0100_0000, 160'h0}; // PH TLP
      repeat(100) @(posedge clk);
      wr_en = 0;
      
      // Verify credit update
      if (ph_credit_limit == {BUFFER_TYPE, FIFO_DEPTH-100})
        $display("PASS: PH credit consumption working");
      else
        $error("FAIL: PH credit consumption incorrect");
      
      // Read from PH buffer to return credits
      force dut.rx.ph_rd_en = 1;
      repeat(50) @(posedge clk);
      force dut.rx.ph_rd_en = 0;
      
      // Verify credit return
      if (ph_credit_limit == {BUFFER_TYPE, FIFO_DEPTH-50})
        $display("PASS: PH credit return working");
      else
        $error("FAIL: PH credit return incorrect");
      
      release dut.rx.ph_rd_en;
    end
  endtask

  task test_simultaneous_ops();
    begin
      // Simultaneous write and read
      fork
        begin // Writer
          wr_en = 1;
          repeat(200) begin
            data_in = $random();
            @(posedge clk);
          end
          wr_en = 0;
        end
        begin // Reader
          force dut.rx.ph_rd_en = 1;
          force dut.rx.npd_rd_en = 1;
          repeat(200) @(posedge clk);
          force dut.rx.ph_rd_en = 0;
          force dut.rx.npd_rd_en = 0;
        end
      join
      
      // Verify no errors
      if (!dut.rx_error_flag && !dut.tx_error_flag)
    $display("PASS: No errors detected");
else
    $error("FAIL: Error flags asserted");
      
      release dut.rx.ph_rd_en;
      release dut.rx.npd_rd_en;
    end
  endtask

  task test_reset_recovery();
    begin
      // Fill some data
      wr_en = 1;
      data_in = {32'h0100_0000, 160'h0};
      repeat(10) @(posedge clk);
      wr_en = 0;
      
      // Apply reset
      rst_n = 0;
      #50;
      rst_n = 1;
      
      // Verify clean state
      if (tx_empty && ph_empty && npd_empty)
        $display("PASS: Reset cleared all buffers");
      else
        $error("FAIL: Reset did not clear buffers");
      
      // Verify credit reset
      if (ph_credit_limit == {BUFFER_TYPE, FIFO_DEPTH})
        $display("PASS: Credits reset properly");
      else
        $error("FAIL: Credits not reset properly");
    end
  endtask

  // Monitor
  always @(posedge clk) begin
    $display("[%0t] TX: %s/%s | PH: %s/%s Credits: %0d | NPD: %s/%s Credits: %0d",
      $time,
      tx_full ? "FULL" : "    ", tx_empty ? "EMPTY" : "     ",
      ph_full ? "FULL" : "    ", ph_empty ? "EMPTY" : "     ", ph_credit_limit,
      npd_full ? "FULL" : "    ", npd_empty ? "EMPTY" : "     ", npd_credit_limit);
  end

endmodule