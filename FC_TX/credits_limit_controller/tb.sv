// Testbench for credit_limit_controller
`timescale 1ns/1ps

module credit_limit_controller_tb;

    parameter CREDIT_LIMIT_WIDTH = 12;

    // DUT Inputs
    logic clk;
    logic rst_n;
    logic init_flag, dl_down, dl_up, running_time;
    logic [CREDIT_LIMIT_WIDTH-1:0] ph_credit_limit_dl, pd_credit_limit_dl, nph_credit_limit_dl, npd_credit_limit_dl;
    logic [CREDIT_LIMIT_WIDTH-1:0] ch_credit_limit_dl, cd_credit_limit_dl;

    // DUT Outputs
    logic [CREDIT_LIMIT_WIDTH-1:0] ph_credit_limit_out, pd_credit_limit_out, nph_credit_limit_out, npd_credit_limit_out;
    logic [CREDIT_LIMIT_WIDTH-1:0] ch_credit_limit_out, cd_credit_limit_out;
    logic exit_fc_init1;

    // Instantiate DUT
    credit_limit_controller #(.CREDIT_LIMIT_WIDTH(CREDIT_LIMIT_WIDTH)) dut (
        .clk(clk), .rst_n(rst_n), .init_flag(init_flag), .dl_down(dl_down),
        .dl_up(dl_up), .running_time(running_time),
        .ph_credit_limit_dl(ph_credit_limit_dl), .pd_credit_limit_dl(pd_credit_limit_dl),
        .nph_credit_limit_dl(nph_credit_limit_dl), .npd_credit_limit_dl(npd_credit_limit_dl),
        .ch_credit_limit_dl(ch_credit_limit_dl), .cd_credit_limit_dl(cd_credit_limit_dl),
        .ph_credit_limit_out(ph_credit_limit_out), .pd_credit_limit_out(pd_credit_limit_out),
        .nph_credit_limit_out(nph_credit_limit_out), .npd_credit_limit_out(npd_credit_limit_out),
        .ch_credit_limit_out(ch_credit_limit_out), .cd_credit_limit_out(cd_credit_limit_out),
        .exit_fc_init1(exit_fc_init1)
    );

    // Clock generation
   initial begin
    clk = 0;
    forever begin
        #5 clk = ~clk;
    end
   end

   task reset();
    rst_n = 0;
    repeat(2) @(posedge clk);
   endtask

   task DL_DOWN_state();
        rst_n =1;
        dl_down =1;
        init_flag = 0;
        dl_up=0;
        running_time=0;
        ph_credit_limit_dl=100;
        pd_credit_limit_dl=100;
        nph_credit_limit_dl=100;
        npd_credit_limit_dl=100;
        ch_credit_limit_dl=100;
        cd_credit_limit_dl=100;
        repeat (3) @(posedge clk);
   endtask


   task INITIALIZATION_state();
        dl_down =1;
        init_flag = 1;
        dl_up=0;
        running_time = 0;
        repeat(3)begin
            ph_credit_limit_dl=100;
            pd_credit_limit_dl=100;
            nph_credit_limit_dl=100;
            npd_credit_limit_dl=100;
            ch_credit_limit_dl=100;
            cd_credit_limit_dl=100;
            @(posedge clk);
        end
   endtask

   task INITIALIZATION_reset_counter_state();
        dl_down =1;
        init_flag = 1;
        dl_up=0;
        running_time = 0;
        repeat(2)begin
            ph_credit_limit_dl=100;
            pd_credit_limit_dl=100;
            nph_credit_limit_dl=100;
            npd_credit_limit_dl=100;
            ch_credit_limit_dl=100;
            cd_credit_limit_dl=100;
            @(posedge clk);
        end
        repeat(3)begin
            ph_credit_limit_dl=300;
            pd_credit_limit_dl=300;
            nph_credit_limit_dl=300;
            npd_credit_limit_dl=300;
            ch_credit_limit_dl=300;
            cd_credit_limit_dl=300;
            @(posedge clk);
        end
   endtask

   task RUNNING_TIME_state();
        @(posedge clk);
        dl_down =0;
        init_flag = 0;
        dl_up=1;
        running_time = 1;
        repeat(5)begin
            ph_credit_limit_dl=$random;
            pd_credit_limit_dl=$random;
            nph_credit_limit_dl=$random;
            npd_credit_limit_dl=$random;
            ch_credit_limit_dl=$random;
            cd_credit_limit_dl=$random;
            @(posedge clk);
        end
   endtask

    // Test sequence
    initial begin
        reset();
        DL_DOWN_state();
        INITIALIZATION_state();
        RUNNING_TIME_state();
        //DL_DOWN_state();
        //INITIALIZATION_reset_counter_state();
       // RUNNING_TIME_state();
        $stop;
    end

endmodule
