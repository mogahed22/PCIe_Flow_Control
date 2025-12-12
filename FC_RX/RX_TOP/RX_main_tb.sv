`timescale 1ns/1ps

module tb_RX_element_VC0;

    // Parameters
    parameter INFO_SIGNALS = 7;
    parameter BYTES = 8;
    parameter DEPTH = 1024;
    parameter DW = 4 * BYTES;
    parameter DATA_WIDTH = 8 * DW;
    parameter DATA_WIDTH_MODIFIED = 4*DW;
    parameter FIFO_DEPTH = 64;

    // DUT signals
    reg [DATA_WIDTH-1:0] data_in;
    reg clk;
    reg rst_n;
    reg init_flag;
    reg running_time;

    reg phdr_rd_en,nphdr_rd_en,chdr_rd_en;

    wire [DATA_WIDTH_MODIFIED-1:0] phdr_data_out;
    wire [DATA_WIDTH_MODIFIED-1:0] pdata_data_out;
    wire phdr_full;
    wire phdr_empty;
    wire pdata_full;
    wire pdata_empty;
    wire [INFO_SIGNALS-1:0] phdr_credit_limit;
    wire [INFO_SIGNALS-1:0] pdata_credit_limit;

    wire [DATA_WIDTH_MODIFIED-1:0] nphdr_data_out;
    wire [DATA_WIDTH_MODIFIED-1:0] npdata_data_out;
    wire nphdr_full;
    wire nphdr_empty;
    wire npdata_full;
    wire npdata_empty;
    wire [INFO_SIGNALS-1:0] nphdr_credit_limit;
    wire [INFO_SIGNALS-1:0] npdata_credit_limit;

    wire [DATA_WIDTH_MODIFIED-1:0] chdr_data_out;
    wire [DATA_WIDTH_MODIFIED-1:0] cdata_data_out;
    wire chdr_full;
    wire chdr_empty;
    wire cdata_full;
    wire cdata_empty;
    wire [INFO_SIGNALS-1:0] chdr_credit_limit;
    wire [INFO_SIGNALS-1:0] cdata_credit_limit;

    // Instantiate DUT
    RX_element_VC0 dut (
        .data_in(data_in),
        .clk(clk),
        .rst_n(rst_n),
        .init_flag(init_flag),
        .running_time(running_time),
        .phdr_data_out(phdr_data_out),
        .pdata_data_out(pdata_data_out),
        .phdr_full(phdr_full),
        .phdr_empty(phdr_empty),
        .phdr_rd_en(phdr_rd_en),
        .nphdr_rd_en(nphdr_rd_en),
        .chdr_rd_en(chdr_rd_en),
        .pdata_full(pdata_full),
        .pdata_empty(pdata_empty),
        .phdr_credit_limit(phdr_credit_limit),
        .pdata_credit_limit(pdata_credit_limit),
        .nphdr_data_out(nphdr_data_out),
        .npdata_data_out(npdata_data_out),
        .nphdr_full(nphdr_full),
        .nphdr_empty(nphdr_empty),
        .npdata_full(npdata_full),
        .npdata_empty(npdata_empty),
        .nphdr_credit_limit(nphdr_credit_limit),
        .npdata_credit_limit(npdata_credit_limit),
        .chdr_data_out(chdr_data_out),
        .cdata_data_out(cdata_data_out),
        .chdr_full(chdr_full),
        .chdr_empty(chdr_empty),
        .cdata_full(cdata_full),
        .cdata_empty(cdata_empty),
        .chdr_credit_limit(chdr_credit_limit),
        .cdata_credit_limit(cdata_credit_limit)
    );

    // Clock generation
    always #5 clk = ~clk;

    // Task to apply reset
    task reset_dut;
    begin
        rst_n = 0;
        init_flag = 0;
        running_time = 0;
        data_in = 0;
        phdr_rd_en=0;
        nphdr_rd_en=0;
        chdr_rd_en=0;
        @(posedge clk);
        @(posedge clk);
        rst_n = 1;
        @(posedge clk);
    end
    endtask

    // Task to send packet
   task write_phase();
        rst_n = 1;
            repeat(FIFO_DEPTH)begin
                //posted header
                data_in = {$random, $random, $random, $random };
                data_in[7:0] = 8'b00100101;
                repeat(1)  @(posedge clk);
                //posted data
                data_in = { $random, $random, $random, $random, $random, $random, $random, $random };
                data_in[7:0] = 8'b01000010;
                repeat(1) @(posedge clk);
                //non posted header
                data_in = { $random, $random, $random, $random };
                data_in[7:0] = 8'b00000100;
                repeat(4) @(posedge clk);
                //non posted data
                data_in = { $random, $random, $random, $random, $random, $random, $random, $random };
                data_in[7:0] = 8'b01100101;
                 repeat(4)@(posedge clk);
                 //completion header
                data_in = { $random, $random, $random, $random };
                data_in[7:0] = 8'b00001011;
                repeat(4) @(posedge clk);
                //completion data
                data_in = { $random, $random, $random, $random, $random, $random, $random, $random };
                data_in[7:0] = 8'b01101011;
                repeat(4) @(posedge clk);
            end
            //write_enable=0;
    endtask

    task read_phase();
        repeat(FIFO_DEPTH)begin
            phdr_rd_en = 1;
            @(posedge clk);
            nphdr_rd_en=1;
            @(posedge clk);
            chdr_rd_en=1;
            @(posedge clk);
        end
    endtask

    // Initial block
    initial begin
        clk = 0;
        reset_dut;

        $display("=== Initialization ===");
        init_flag = 1;
        repeat(5)@(posedge clk);
        init_flag = 0;

        running_time = 1;

        write_phase();
        read_phase();
        $stop;
    end

endmodule
