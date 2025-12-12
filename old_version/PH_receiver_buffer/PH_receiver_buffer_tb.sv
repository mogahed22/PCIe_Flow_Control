`timescale 1ns/1ps

module tb_PH_receiver_buffer();

  // Parameters matching DUT
  parameter INFO_SIGNALS = 10;
  parameter BYTES = 8;
  parameter FIFO_DEPTH = 64;
  parameter DW = 4*BYTES;
  parameter DATA_WIDTH = 4*DW;
  parameter BUFFER_TYPE = 3'b000;
  parameter CREDIT = 4*DW;

  // Clock and Reset
  reg clk;
  reg rst_n;

  // Control Signals
  reg wr_en;
  reg rd_en;
  
  // Data Signals
  reg [DATA_WIDTH-1:0] data_in;
  wire [DATA_WIDTH-1:0] data_out;
  
  // Status Signals
  wire full;
  wire empty;
  wire [INFO_SIGNALS-1:0] ph_credit_limit;

  // Instantiate DUT
  PH_receiver_buffer #(
    .INFO_SIGNALS(INFO_SIGNALS),
    .BYTES(BYTES),
    .FIFO_DEPTH(FIFO_DEPTH),
    .DW(DW),
    .DATA_WIDTH(DATA_WIDTH),
    .BUFFER_TYPE(BUFFER_TYPE),
    .CREDIT(CREDIT)
  ) dut (
    .clk(clk),
    .rst_n(rst_n),
    .wr_en(wr_en),
    .rd_en(rd_en),
    .data_in(data_in),
    .data_out(data_out),
    .full(full),
    .empty(empty),
    .ph_credit_limit(ph_credit_limit)
  );

  // Clock Generation (100MHz)
  initial begin
    clk = 0;
    forever #5 clk = ~clk;
  end

  // Reset Generation
  initial begin
    rst_n = 0;
    #20 rst_n = 1;
  end

  // Main Test Sequence
  initial begin
    // Initialize
    wr_en = 0;
    rd_en = 0;
    data_in = 0;
    
    // Wait for reset to complete
    @(posedge rst_n);
    #10;

    wr_en = 1;
    repeat (70)begin
      data_in = $random;
      @(posedge clk);
    end
    wr_en = 0;
    repeat(5) @(posedge clk);

    repeat (70)begin
      rd_en = 1;
      @(posedge clk);
      rd_en = 0;
      @(posedge clk);
    end

    $stop;
  end

    /*$display("=== Test 1: Basic Write/Read Operation ===");
    test_basic_operation();
    
    $display("=== Test 2: FIFO Full Condition ===");
    test_fifo_full();
    
    $display("=== Test 3: FIFO Empty Condition ===");
    test_fifo_empty();
    
    $display("=== Test 4: Credit Limit Handling ===");
    test_credit_handling();
    
    $display("=== Test 5: Simultaneous Read/Write ===");
    test_simultaneous_rw();
    
    $display("=== Test 6: Error Condition Testing ===");
    test_error_conditions();
    
    $display("=== All Tests Completed ===");
    #100;
    $finish;
  end

  // Test Tasks
  task test_basic_operation();
    begin
      // Write single data item
      data_in = 128'hA5A5_5A5A_1234_5678_9ABC_DEF0_2468_1357;
      wr_en = 1;
      @(posedge clk);
      wr_en = 0;
      
      // Verify write
      #1;
      if (!empty && dut.credit_received == 1) 
        $display("PASS: Data written successfully");
      else
        $error("FAIL: Data not written properly");
      
      // Read data back
      rd_en = 1;
      @(posedge clk);
      rd_en = 0;
      
      // Verify read
      #1;
      if (data_out === data_in && empty)
        $display("PASS: Data read correctly");
      else
        $error("FAIL: Data read mismatch or FIFO not empty");
    end
  endtask

  task test_fifo_full();
    begin
      // Fill the FIFO
      for (int i = 0; i < FIFO_DEPTH; i++) begin
        data_in = $random();
        wr_en = 1;
        @(posedge clk);
      end
      wr_en = 0;
      
      // Verify full condition
      #1;
      if (full && dut.credit_received == FIFO_DEPTH)
        $display("PASS: FIFO full detected");
      else
        $error("FAIL: FIFO full not detected");
      
      // Attempt overflow
      data_in = $random();
      wr_en = 1;
      @(posedge clk);
      wr_en = 0;
      
      // Verify no write occurred
      #1;
      if (dut.wr_ptr == 0 && dut.credit_received == FIFO_DEPTH)
        $display("PASS: Overflow prevented");
      else
        $error("FAIL: Overflow occurred");
    end
  endtask

  task test_fifo_empty();
    begin
      // Empty the FIFO
      rd_en = 1;
      repeat(FIFO_DEPTH) @(posedge clk);
      rd_en = 0;
      
      // Verify empty condition
      #1;
      if (empty && dut.credit_received == 0)
        $display("PASS: FIFO empty detected");
      else
        $error("FAIL: FIFO empty not detected");
      
      // Attempt underflow
      rd_en = 1;
      @(posedge clk);
      rd_en = 0;
      
      // Verify no read occurred
      #1;
      if (dut.rd_ptr == 0 && dut.credit_received == 0)
        $display("PASS: Underflow prevented");
      else
        $error("FAIL: Underflow occurred");
    end
  endtask

  task test_credit_handling();
    begin
      // Reset credit state
      rst_n = 0;
      @(posedge clk);
      rst_n = 1;
      @(posedge clk);
      
      // Verify initial credit allocation
      if (ph_credit_limit === {BUFFER_TYPE, FIFO_DEPTH})
        $display("PASS: Initial credit limit correct");
      else
        $error("FAIL: Initial credit limit incorrect");
      
      // Test credit consumption
      wr_en = 1;
      data_in = $random();
      repeat(10) @(posedge clk);
      wr_en = 0;
      
      // Verify credit update
      if (ph_credit_limit === {BUFFER_TYPE, FIFO_DEPTH-10})
        $display("PASS: Credit consumption working");
      else
        $error("FAIL: Credit consumption incorrect");
      
      // Test credit return
      rd_en = 1;
      repeat(5) @(posedge clk);
      rd_en = 0;
      
      // Verify credit update
      if (ph_credit_limit === {BUFFER_TYPE, FIFO_DEPTH-5})
        $display("PASS: Credit return working");
      else
        $error("FAIL: Credit return incorrect");
    end
  endtask

  task test_simultaneous_rw();
    begin
      // Fill FIFO halfway
      wr_en = 1;
      repeat(FIFO_DEPTH/2) begin
        data_in = $random();
        @(posedge clk);
      end
      wr_en = 0;
      
      // Simultaneous read/write for 20 cycles
      fork
        begin
          wr_en = 1;
          repeat(20) begin
            data_in = $random();
            @(posedge clk);
          end
          wr_en = 0;
        end
        begin
          rd_en = 1;
          repeat(20) @(posedge clk);
          rd_en = 0;
        end
      join
      
      // Verify no errors occurred
      if (!dut.error_flag)
        $display("PASS: Simultaneous R/W working");
      else
        $error("FAIL: Error during simultaneous R/W");
    end
  endtask

  task test_error_conditions();
    begin
      // Force credit error condition
      dut.credit_received = FIFO_DEPTH+1;
      dut.credit_alloc = FIFO_DEPTH;
      @(posedge clk);
      
      // Verify error flag
      if (dut.error_flag)
        $display("PASS: Error flag set on credit overflow");
      else
        $error("FAIL: Error flag not set on credit overflow");
      
      // Clear error
      rst_n = 0;
      @(posedge clk);
      rst_n = 1;
      @(posedge clk);
      
      // Test credit rollover
      dut.credit_alloc = 2047;
      rd_en = 1;
      @(posedge clk);
      rd_en = 0;
      
      // Verify rollover handling
      if (ph_credit_limit === {BUFFER_TYPE, 2047-2047})
        $display("PASS: Credit rollover handled correctly");
      else
        $error("FAIL: Credit rollover error");
    end
  endtask

  // Monitor
  always @(posedge clk) begin
    $display("[%0t] STATE: WrPtr=%0d RdPtr=%0d Credits=%0d/%0d Full=%b Empty=%b Error=%b",
      $time, dut.wr_ptr, dut.rd_ptr, dut.credit_received, dut.credit_alloc, full, empty, dut.error_flag);
  end
*/
endmodule