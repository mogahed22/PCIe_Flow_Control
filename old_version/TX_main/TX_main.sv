`timescale 1ns/1ps

module TX_elements_VC0_tb;

    // Parameters
    parameter INFO_SIGNALS = 10;
    parameter BYTES = 8;
    parameter FIFO_DEPTH = 1024;
    parameter DW = 4*BYTES;
    parameter DATA_WIDTH = 5*DW;
    parameter BUFFER_TYPE = 3'b000;

    // Inputs
    reg clk;
    reg rst_n; //checked
    reg wr_en; //checked
    reg ack_dll;
    reg [DATA_WIDTH-1:0] data_in; //checked
    reg [INFO_SIGNALS-1:0] PH_credit_limit; //checked
    reg [INFO_SIGNALS-1:0] PD_credit_limit; //checked
    reg [INFO_SIGNALS-1:0] NPH_credit_limit; //checked
    reg [INFO_SIGNALS-1:0] NPD_credit_limit; //checked
    reg [INFO_SIGNALS-1:0] CH_credit_limit; //checked
    reg [INFO_SIGNALS-1:0] CD_credit_limit; //checked

    // Outputs
    wire [INFO_SIGNALS-1:0] data_out;
    wire empty; //checked
    wire full;  //checked
    reg [8:0] coun = 0;

    // Instantiate the Unit Under Test (UUT)
    TX_elements_VC0 #(
        .INFO_SIGNALS(INFO_SIGNALS),
        .BYTES(BYTES),
        .FIFO_DEPTH(FIFO_DEPTH),
        .DW(DW),
        .DATA_WIDTH(DATA_WIDTH),
        .BUFFER_TYPE(BUFFER_TYPE)
    ) uut (
        .clk(clk),
        .rst_n(rst_n),
        .wr_en(wr_en),
        .ack_dll(ack_dll),
        .data_in(data_in),
        .PH_credit_limit(PH_credit_limit),
        .PD_credit_limit(PD_credit_limit),
        .NPH_credit_limit(NPH_credit_limit),
        .NPD_credit_limit(NPD_credit_limit),
        .CH_credit_limit(CH_credit_limit),
        .CD_credit_limit(CD_credit_limit),
        .data_out(data_out),
        .empty(empty),
        .full(full)
    );

    // Clock generation
    always begin
        #5 clk = ~clk;
    end

    // Test scenarios
    initial begin
        // Initialize inputs
        clk = 0;
        rst_n = 0;
        wr_en = 0;
        ack_dll = 0;
        data_in = 0;
        PH_credit_limit = 10'h3FF; // Max credits initially
        PD_credit_limit = 10'h3FF;
        NPH_credit_limit = 10'h3FF;
        NPD_credit_limit = 10'h3FF;
        CH_credit_limit = 10'h3FF;
        CD_credit_limit = 10'h3FF;

//********************testin write data in memory********************************************
        repeat(10) begin
            @(posedge clk);
        end

        rst_n = 1;
        wr_en =1;
        repeat(10)begin
            data_in=  {8'b00110000};
            coun=coun+1;
            repeat(1)@(posedge clk);
        end

        repeat(10)begin
            data_in=  { 8'b01000000};
            coun=coun+1;
            repeat(1)@(posedge clk);
        end

        repeat(10)begin
            data_in=  {8'b00100001};
            coun=coun+1;
            repeat(1)@(posedge clk);
        end

        repeat(10)begin
            data_in=  {8'b00001010};
            coun=coun+1;
            repeat(1)@(posedge clk);
        end

        repeat(30)begin
            data_in=  { 8'b01001010};
            coun=coun+1;
            repeat(1)@(posedge clk);
        end
//******************************************************************************************************
//******************************************************************************************************
//******************************************************************************************************


        repeat(10)begin
            PH_credit_limit = 80;
            PD_credit_limit = 80;
            NPH_credit_limit = 80;
            NPD_credit_limit = 80;
            CH_credit_limit = 80;
            CD_credit_limit = 80;
            repeat(5)@(posedge clk);
        end

        repeat(10)begin
            ack_dll = 1;
            repeat(1)@(posedge clk);
            ack_dll = 0;
            repeat(1)@(posedge clk);
        end
        $stop;
    end

        // Reset sequence
        /*$display("\n[TEST] Reset sequence");
        #10 rst_n = 1;
        #10;

        // Test Case 1: Basic write operation
        $display("\n[TEST 1] Basic write operation");
        wr_en = 1;
        data_in = {DATA_WIDTH{1'b1}}; // All 1s as test data
        #10;
        wr_en = 0;
        #20;
        
        // Test Case 2: Multiple writes with ack_dll
        $display("\n[TEST 2] Multiple writes with ack_dll");
        repeat(5) begin
            wr_en = 1;
            data_in = $random;
            #5;
            ack_dll = 1;
            #5;
            ack_dll = 0;
        end
        wr_en = 0;
        #30;
        
        // Test Case 3: Credit limit testing with ack_dll
        $display("\n[TEST 3] PH Credit limit testing with ack_dll");
        PH_credit_limit = 10'h001; // Set very low credit limit
        wr_en = 1;
        data_in = {DATA_WIDTH{1'b1}};
        ack_dll = 1;
        #10;
        wr_en = 0;
        ack_dll = 0;
        #30;
        PH_credit_limit = 10'h3FF; // Restore credits
        
        // Test Case 4: FIFO full condition with ack_dll
        $display("\n[TEST 4] FIFO full condition with ack_dll");
        // Note: In real test, you'd need to write enough data to fill the FIFO
        // This is just a placeholder - actual test would require many writes
        repeat(10) begin
            wr_en = 1;
            data_in = $random;
            ack_dll = 1;
            #10;
            ack_dll = 0;
        end
        wr_en = 0;
        #30;
        
        // Test Case 5: Reset during operation with ack_dll
        $display("\n[TEST 5] Reset during operation with ack_dll");
        wr_en = 1;
        ack_dll = 1;
        data_in = {DATA_WIDTH{1'b1}};
        #5;
        rst_n = 0;
        #10;
        rst_n = 1;
        wr_en = 0;
        ack_dll = 0;
        #20;
        
        // Test Case 6: Mixed credit limit scenarios
        $display("\n[TEST 6] Mixed credit limit scenarios");
        PH_credit_limit = 10'h002;
        PD_credit_limit = 10'h001;
        NPH_credit_limit = 10'h003;
        repeat(5) begin
            wr_en = 1;
            data_in = $random;
            ack_dll = $random;
            #10;
        end
        wr_en = 0;
        ack_dll = 0;
        #30;
        
        // Test Case 7: Back-to-back writes with varying ack_dll
        $display("\n[TEST 7] Back-to-back writes with varying ack_dll");
        repeat(10) begin
            wr_en = 1;
            data_in = $random;
            ack_dll = $random;
            #5;
        end
        wr_en = 0;
        ack_dll = 0;
        #30;
        
        // Test Case 8: Stress test with random inputs
        $display("\n[TEST 8] Stress test with random inputs");
        repeat(20) begin
            wr_en = $random;
            ack_dll = $random;
            data_in = {$random, $random, $random, $random, $random};
            PH_credit_limit = $random;
            PD_credit_limit = $random;
            #10;
        end
        wr_en = 0;
        ack_dll = 0;
        #50;
        
        // End simulation
        $display("\n[TEST] Simulation complete");
        $finish;
    end

    // Monitoring
    always @(posedge clk) begin
        $display("Time=%0t: wr_en=%b, ack_dll=%b, data_in=%h, data_out=%h, empty=%b, full=%b, PH_cred=%h, PD_cred=%h", 
                 $time, wr_en, ack_dll, data_in, data_out, empty, full, PH_credit_limit, PD_credit_limit);
    end

    // Assertions
    always @(posedge clk) begin
        // Check that full flag behaves correctly
        if (full) begin
            #1; // Allow for propagation delay
            assert(wr_en !== 1'b1) else $warning("Write enabled while FIFO is full");
        end
        
        // Check reset behavior
        if (!rst_n) begin
            #1;
            assert(empty === 1'b1) else $error("FIFO not empty after reset");
        end*/

endmodule