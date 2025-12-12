`timescale 1ns/1ps

module tb_PH_receiver_buffer;

    // Parameters
    parameter INFO_SIGNALS = 10;
    parameter BYTES = 8;
    parameter FIFO_DEPTH = 64;
    parameter DW = 4 * BYTES;
    parameter DATA_WIDTH = 4 * DW;
    parameter BUFFER_TYPE = 3'b000;
    parameter CREDIT = 4 * DW;

    // DUT signals
    reg clk;
    reg rst_n;
    reg init_flag;
    reg running_time;
    wire hdr_wr_en;
    wire data_wr_en;
    wire hdr_rd_en;
    wire data_rd_en;
    reg [DATA_WIDTH-1:0] hdr_data_in;
    reg [DATA_WIDTH-1:0] data_data_in;
    wire [DATA_WIDTH-1:0] hdr_data_out;
    wire [DATA_WIDTH-1:0] data_data_out;
    wire hdr_full;
    wire hdr_empty;
    wire data_full;
    wire data_empty;
    wire [INFO_SIGNALS-1:0] phdr_credit_limit;
    wire [INFO_SIGNALS-1:0] pdata_credit_limit;

    // Instantiate DUT
    PHD_receiver_buffer #(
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
        .init_flag(init_flag),
        .running_time(running_time),
        .hdr_wr_en(hdr_wr_en),
        .data_wr_en(data_wr_en),
        .hdr_rd_en(hdr_rd_en),
        .data_rd_en(data_rd_en),
        .hdr_data_in(hdr_data_in),
        .data_data_in(data_data_in),
        .hdr_data_out(hdr_data_out),
        .data_data_out(data_data_out),
        .hdr_full(hdr_full),
        .hdr_empty(hdr_empty),
        .data_full(data_full),
        .data_empty(data_empty),
        .phdr_credit_limit(phdr_credit_limit),
        .pdata_credit_limit(pdata_credit_limit)
    );

    // Clock generation
    always #5 clk = ~clk;

    // Task to apply reset
    task reset_dut;
    begin
        rst_n = 0;
        init_flag = 0;
        running_time = 0;
        hdr_data_in = 0;
        data_data_in = 0;
        @(posedge clk);
        @(posedge clk);
        rst_n = 1;
        @(posedge clk);
    end
    endtask

    // Initial block
    initial begin
        clk = 0;
        reset_dut;

        // Initialization phase
        init_flag = 1;
        @(posedge clk);
        init_flag = 0;

        // Start running
        running_time = 1;

        $display("=== Normal Header and Data Write Test ===");
        repeat (5) begin
            if (hdr_wr_en) begin
                hdr_data_in = $random;
                @(posedge clk);
            end
            if (data_wr_en) begin
                data_data_in = $random;
                @(posedge clk);
            end
        end

        $display("=== Header Read Trigger Data Read Test ===");
        if (hdr_wr_en) begin
            hdr_data_in = { {DATA_WIDTH-8{1'b0}}, 3'b011 }; // Lower 8 bits contain 3'b011 to trigger data read
            @(posedge clk);
        end

        @(posedge clk); // Wait for output to propagate

        $display("=== FIFO Full Condition Test ===");
        repeat (FIFO_DEPTH) begin
            if (hdr_wr_en)
                hdr_data_in = $random;
            if (data_wr_en)
                data_data_in = $random;
            @(posedge clk);
        end

        @(posedge clk);

        $display("=== FIFO Empty Condition Test ===");
        repeat (FIFO_DEPTH) begin
            @(posedge clk);
        end

        $display("=== Test Completed ===");
        $stop;
    end

endmodule
