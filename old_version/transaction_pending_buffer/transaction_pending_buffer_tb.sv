/*`timescale 1ns/1ps

module tb_transaction_pending_buffer();

    // Parameters matching DUT
    parameter INFO_SIGNALS = 10;
    parameter BYTES = 8;
    parameter FIFO_DEPTH = 64;
    parameter DW = 4*BYTES;
    parameter DATA_WIDTH = 5*DW;
    parameter BUFFER_TYPE = 3'b000;

    // Clock and Reset
    logic clk;
    logic rst_n;

    // Control Signals
    logic wr_en;
    logic send_signal;
    logic ack_dll;
    
    // Data Signals
    logic [DATA_WIDTH-1:0] data_in;
    logic [DATA_WIDTH-1:0] data_out;
    
    // Status Signals
    logic full;
    logic empty;
    
    // Credit Outputs
    logic [INFO_SIGNALS-1:0] PH_credit_consumed;
    logic [INFO_SIGNALS-1:0] PD_credit_consumed;
    logic [INFO_SIGNALS-1:0] NPH_credit_consumed;
    logic [INFO_SIGNALS-1:0] NPD_credit_consumed;
    logic [INFO_SIGNALS-1:0] CH_credit_consumed;
    logic [INFO_SIGNALS-1:0] CD_credit_consumed;
    logic [INFO_SIGNALS-1:0] ptlp;
    logic [7:0] type_of_packet;

    // Instantiate DUT
    transaction_pending_buffer #(
        .INFO_SIGNALS(INFO_SIGNALS),
        .BYTES(BYTES),
        .FIFO_DEPTH(FIFO_DEPTH),
        .DW(DW),
        .DATA_WIDTH(DATA_WIDTH),
        .BUFFER_TYPE(BUFFER_TYPE)
    ) dut (
        .clk(clk),
        .rst_n(rst_n),
        .wr_en(wr_en),
        .send_signal(send_signal),
        .ack_dll(ack_dll),
        .data_in(data_in),
        .data_out(data_out),
        .full(full),
        .empty(empty),
        .PH_credit_consumed(PH_credit_consumed),
        .PD_credit_consumed(PD_credit_consumed),
        .NPH_credit_consumed(NPH_credit_consumed),
        .NPD_credit_consumed(NPD_credit_consumed),
        .CH_credit_consumed(CH_credit_consumed),
        .CD_credit_consumed(CD_credit_consumed),
        .ptlp(ptlp),
        .type_of_packet(type_of_packet)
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
        send_signal = 0;
        ack_dll = 0;
        data_in = 0;
        #5;
        repeat(1)begin
            //posted header packets 
            repeat(10)begin
                data_in = { 8'b00110000,$random()};
                @(posedge clk);
            end
            //posted data packets
            repeat(10)begin
                data_in = { 8'b01000000,$random()};
                @(posedge clk);
            end
            //non posted header packets
            repeat(10)begin
                data_in = {  8'b00000000,$random()};
                @(posedge clk);
            end
            //completion header packets
            repeat(10)begin
                data_in = { 8'b00001010,$random()};
                @(posedge clk);
            end
            //completion data packets
            repeat(10)begin
                data_in = { 8'b01001010,$random()};
                @(posedge clk);
            end
        end
        #5;
        rst_n = 1;
        wr_en = 1;
    
        repeat(1)begin
            //posted header packets 
            repeat(10)begin
                data_in = {8'b00110000};
                @(posedge clk);
            end
            repeat(5)@(posedge clk);
            //posted data packets
            repeat(10)begin
                data_in = { 8'b01100000};
                @(posedge clk);
            end
           repeat(5)@(posedge clk);
            //non posted header packets
            repeat(10)begin
                data_in = {  8'b00000000};
                @(posedge clk);
            end
           repeat(5)@(posedge clk);
            //completion header packets
            repeat(10)begin
                data_in = { 8'b00001010};
                @(posedge clk);
            end
            repeat(5)@(posedge clk);
            //completion data packets
            repeat(10)begin
                data_in = { 8'b01001010};
                @(posedge clk);
            end
           repeat(5)@(posedge clk);
            wr_en = 0;
        end
        repeat(5)@(posedge clk);


        repeat(1)begin

            repeat(10)begin
                send_signal = 1;
                @(posedge clk);
            end
            ack_dll=1;
            send_signal = 0;
            repeat(5)@(posedge clk);
            
            repeat(25)begin
                send_signal = 1;
                @(posedge clk);
            end
            ack_dll=1;
            send_signal = 0;
           repeat(5)@(posedge clk);

            repeat(35)begin
                send_signal = 1;
                @(posedge clk);
            end
            ack_dll=1;
            send_signal = 0;
           repeat(5)@(posedge clk);
        end
        $stop;
    end

   
endmodule*/


`timescale 1ns/1ps

module tb_transaction_pending_buffer;

  // Parameters
  parameter INFO_SIGNALS = 10;
  parameter BYTES = 8;
  parameter FIFO_DEPTH = 64;
  parameter DW = 4 * BYTES;
  parameter DATA_WIDTH = 5 * DW;
  parameter BUFFER_TYPE = 3'b000;

  // Testbench signals
  reg clk;
  reg rst_n;
  reg wr_en;
  reg send_signal;
  reg ack_dll;
  reg [DATA_WIDTH-1:0] data_in;
  wire [DATA_WIDTH-1:0] data_out;
  wire full;
  wire empty;
  wire [INFO_SIGNALS-1:0] PH_credit_consumed;
  wire [INFO_SIGNALS-1:0] PD_credit_consumed;
  wire [INFO_SIGNALS-1:0] NPH_credit_consumed;
  wire [INFO_SIGNALS-1:0] NPD_credit_consumed;
  wire [INFO_SIGNALS-1:0] CH_credit_consumed;
  wire [INFO_SIGNALS-1:0] CD_credit_consumed;
  wire [INFO_SIGNALS-1:0] ptlp;
  wire [7:0] type_of_packet;

  // Instantiate the DUT
  transaction_pending_buffer #(
    .INFO_SIGNALS(INFO_SIGNALS),
    .BYTES(BYTES),
    .FIFO_DEPTH(FIFO_DEPTH),
    .DW(DW),
    .DATA_WIDTH(DATA_WIDTH),
    .BUFFER_TYPE(BUFFER_TYPE)
  ) dut (
    .clk(clk),
    .rst_n(rst_n),
    .wr_en(wr_en),
    .send_signal(send_signal),
    .ack_dll(ack_dll),
    .data_in(data_in),
    .data_out(data_out),
    .full(full),
    .empty(empty),
    .PH_credit_consumed(PH_credit_consumed),
    .PD_credit_consumed(PD_credit_consumed),
    .NPH_credit_consumed(NPH_credit_consumed),
    .NPD_credit_consumed(NPD_credit_consumed),
    .CH_credit_consumed(CH_credit_consumed),
    .CD_credit_consumed(CD_credit_consumed),
    .ptlp(ptlp),
    .type_of_packet(type_of_packet)
  );

  // Clock generation
  always #5 clk = ~clk;

  // Task to write data
  task write_packet(input [7:0] pkt_type);
    begin
      @(posedge clk);
      wr_en = 1;
      data_in = { {(DATA_WIDTH-8){1'b0}}, pkt_type }; // Packet type in LSB
      @(posedge clk);
      wr_en = 0;
    end
  endtask

  // Task to read data
  task read_packet();
    begin
      @(posedge clk);
      send_signal = 1;
      @(posedge clk);
      send_signal = 0;
    end
  endtask

  //task to ack_dll
  task ack_dll_task();
    begin
        @(posedge clk);
        ack_dll = 1;
        @(posedge clk);
        ack_dll = 0;
    end
  endtask

  // Initial block
  initial begin
    $display("Starting Testbench...");
    clk = 0;
    rst_n = 0;
    wr_en = 0;
    send_signal = 0;
    ack_dll = 0;
    data_in = 0;
    /*PH_credit_consumed=0;
        
    PD_credit_consumed=0;
    
    NPH_credit_consumed=0;
    
    NPD_credit_consumed=0;
    
    CH_credit_consumed=0;
    
    CD_credit_consumed=0;*/

    // Reset
    #20;
    rst_n = 1;

    // Write a PH packet (type 0x30)
    write_packet(8'h30);

    // Write a PD packet (type 0x40)
    write_packet(8'h40);

    // Write an NPH packet (type 0x00)
    write_packet(8'h00);

    // Write a CH packet (type 0x0A)
    write_packet(8'h0A);

    // Write a CD packet (type 0x4A)
    write_packet(8'h4A);

    // Try to fill FIFO to test `full`
    repeat (FIFO_DEPTH - 5) write_packet(8'h30);

    $display("FIFO Full: %b", full);

    // Start reading packets
    repeat (FIFO_DEPTH) begin
      read_packet();
    end

    //ack_dll_task();

    $display("FIFO Empty: %b", empty);

    // Acknowledge DLL and observe credit count
    ack_dll = 1;
    repeat(10)@(posedge clk);
    ack_dll = 0;
    repeat(10)@(posedge clk);

    // Final credit values
    $display("PH_credit_consumed: %d", PH_credit_consumed);
    $display("PD_credit_consumed: %d", PD_credit_consumed);
    $display("NPH_credit_consumed: %d", NPH_credit_consumed);
    $display("NPD_credit_consumed: %d", NPD_credit_consumed);
    $display("CH_credit_consumed: %d", CH_credit_consumed);
    $display("CD_credit_consumed: %d", CD_credit_consumed);

    $finish;
  end

endmodule
