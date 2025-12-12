// Testbench for the TOP module
`timescale 1ns / 1ps

module TOP_tb;

  parameter INFO_SIGNALS = 10;
  parameter BYTES = 8;
  parameter FIFO_DEPTH = 64;
  parameter DW = 4 * BYTES;
  parameter DATA_WIDTH = 8 * DW;
  parameter BUFFER_TYPE = 3'b000;
  parameter CREDIT = 4 * DW;
  parameter CREDIT_LIMIT_WIDTH = 12;
  parameter DATA_OUT = 4*DW;
  parameter CREDIT_LIMIT_WIDTH_DATA = 12 ;//8,
    parameter CREDIT_LIMIT_WIDTH_HDR = 8; //8

  logic clk;
  logic rst_n;
  logic dl_down;
  logic dl_up;
  logic running_time;
  logic init_flag;
  logic [DATA_WIDTH-1:0] data_in;

  logic [CREDIT_LIMIT_WIDTH_HDR-1:0] ph_credit_limit_dl;
  logic [CREDIT_LIMIT_WIDTH_DATA-1:0] pd_credit_limit_dl;
  logic [CREDIT_LIMIT_WIDTH_HDR-1:0] nph_credit_limit_dl;
  logic [CREDIT_LIMIT_WIDTH_DATA-1:0] npd_credit_limit_dl;
  logic [CREDIT_LIMIT_WIDTH_HDR-1:0] ch_credit_limit_dl;
  logic [CREDIT_LIMIT_WIDTH_DATA-1:0] cd_credit_limit_dl;

  logic tlp_coming;
  logic tlp_end;
  logic [7:0] tlp_length;
  logic [DATA_OUT-1:0] tlp;
  logic full,write_enable;
  logic empty;

  TOP #(
    .INFO_SIGNALS(INFO_SIGNALS),
    .BYTES(BYTES),
    .FIFO_DEPTH(FIFO_DEPTH),
    .DW(DW),
    .DATA_WIDTH(DATA_WIDTH),
    .BUFFER_TYPE(BUFFER_TYPE),
    .CREDIT(CREDIT),
    .CREDIT_LIMIT_WIDTH_HDR(CREDIT_LIMIT_WIDTH_HDR),
    .CREDIT_LIMIT_WIDTH_DATA(CREDIT_LIMIT_WIDTH_DATA)
  ) dut (
    .clk(clk),
    .rst_n(rst_n),
    .dl_down(dl_down),
    .dl_up(dl_up),
    .running_time(running_time),
    .init_flag(init_flag),
    .data_in(data_in),
    .ph_credit_limit_dl(ph_credit_limit_dl),
    .pd_credit_limit_dl(pd_credit_limit_dl),
    .nph_credit_limit_dl(nph_credit_limit_dl),
    .npd_credit_limit_dl(npd_credit_limit_dl),
    .ch_credit_limit_dl(ch_credit_limit_dl),
    .cd_credit_limit_dl(cd_credit_limit_dl),
    .tlp_coming(tlp_coming),
    .tlp_end(tlp_end),
    .tlp_length(tlp_length),
    .tlp(tlp),
    .full(full),
    .empty(empty),
    .write_enable(write_enable)
  );

  // Clock generation
  initial begin
    clk = 0;
    forever begin
      #5 clk = ~clk;
    end
  end

  task reset_task();
    begin
        rst_n=0;
        dl_down=1;
        dl_up=0;
        running_time=0;
        init_flag=1;
        ph_credit_limit_dl = 100;
        pd_credit_limit_dl = 100;
        nph_credit_limit_dl = 100;
        npd_credit_limit_dl = 100;
        ch_credit_limit_dl = 100;
        cd_credit_limit_dl = 100;
        repeat(5)@(posedge clk);
    end
  endtask

  task inactive_phase ;
    begin
        rst_n = 1;
        dl_down = 1;
        rst_n=0;
        dl_up=0;
        running_time=0;
        init_flag=0;
        write_enable = 0;
    end
  endtask

  task initialization_phase();
    begin
      repeat(4)begin
        rst_n = 1;
        dl_down = 1;
        init_flag = 1;
        dl_up=0;
        running_time = 0;
        ph_credit_limit_dl = 4095;
        pd_credit_limit_dl = 4095;
        nph_credit_limit_dl = 4095;
        npd_credit_limit_dl = 4095;
        ch_credit_limit_dl = 4095;
        cd_credit_limit_dl = 4095;
        @(posedge clk); 
      end
    end
  endtask


  task running_time_phase();
    begin
        rst_n = 1;
        dl_down = 0;
        init_flag = 0;
        dl_up=1;
        running_time = 1;
        write_enable=1;
        fork
          //thread 1
          begin
            repeat(20)begin
                //@(posedge clk);
                data_in = {  $random, $random, $random, $random };
                data_in[7:0] = 8'b00110000;
                @(posedge clk);
                data_in = { $random, $random, $random, $random, $random, $random, $random, $random };
                data_in[7:0] = 8'b01100000;
                @(posedge clk);
                data_in = { $random, $random, $random, $random };
                data_in[7:0] = 8'b00000011;
                @(posedge clk);
                data_in = { $random, $random, $random, $random, $random, $random, $random, $random };
                data_in[7:0] = 8'b01100000;
                @(posedge clk);
                data_in = { $random, $random, $random, $random };
                data_in[7:0] = 8'b00001010;
                @(posedge clk);
                data_in = { $random, $random, $random, $random, $random, $random, $random, $random };
                data_in[7:0] = 8'b01001011;
                @(posedge clk);
            end
          end
          //thread 2
          begin
            repeat(20)begin
              ph_credit_limit_dl = 64;
              pd_credit_limit_dl = 64;
              nph_credit_limit_dl = 64;
              npd_credit_limit_dl = 64;
              ch_credit_limit_dl = 64;
              cd_credit_limit_dl = 64;
              @(posedge clk);
              ph_credit_limit_dl = 22;
              pd_credit_limit_dl = 10;
              nph_credit_limit_dl = 30;
              npd_credit_limit_dl = 60;
              ch_credit_limit_dl = 50;
              cd_credit_limit_dl = 58;
              @(posedge clk);
              ph_credit_limit_dl = 0;
              pd_credit_limit_dl = 0;
              nph_credit_limit_dl = 0;
              npd_credit_limit_dl = 0;
              ch_credit_limit_dl = 0;
              cd_credit_limit_dl = 0;
              @(posedge clk);
              ph_credit_limit_dl = 10;
              pd_credit_limit_dl = 33;
              nph_credit_limit_dl = 47;
              npd_credit_limit_dl = 23;
              ch_credit_limit_dl = 18;
              cd_credit_limit_dl = 17; 
            end
             
          end
        join
        
        
        /*
         @(posedge clk);
            data_in = {  $random, $random, $random, $random };
            data_in[7:0] = 8'b00110000;
            @(posedge clk);
            data_in = { $random, $random, $random, $random, $random, $random, $random, $random };
            data_in[7:0] = 8'b01100000;
            @(posedge clk);
            data_in = { $random, $random, $random, $random };
            data_in[7:0] = 8'b00000011;
            @(posedge clk);
            data_in = { $random, $random, $random, $random, $random, $random, $random, $random };
            data_in[7:0] = 8'b01100000;
            @(posedge clk);
            data_in = { $random, $random, $random, $random };
            data_in[7:0] = 8'b00001010;
            @(posedge clk);
            data_in = { $random, $random, $random, $random, $random, $random, $random, $random };
            data_in[7:0] = 8'b01001011;
            @(posedge clk);
            write_enable=0;
        */
       /* repeat(10)begin
            @(posedge clk);
            data_in = 8'b001_10??;
            @(posedge clk); 
            data_in = 8'b010_00100;
            @(posedge clk);
            data_in = 8'b001_00001;
            @(posedge clk);
            data_in = 8'b????_?011;
            @(posedge clk);
            data_in =8'b000_01010;
            @(posedge clk);
            data_in = 8'b010_01010;
        end*/
          
    end
  endtask

  initial begin
    $display("Starting TOP module testbench");
    reset_task();
    initialization_phase();
    running_time_phase();
    //inactive_phase();
    //initialization_phase();
    //reset_task();
    $display("Test completed.");
    $stop;
  end

endmodule
