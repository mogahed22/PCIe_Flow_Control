module transaction_pending_buffer#(
    parameter INFO_SIGNALS = 10 ,  // Width of each data word //size of credit
    parameter BYTES=8,
    parameter FIFO_DEPTH = 64,  // Depth of the FIFO (number of entries) //number of credits
    parameter DW = 4* BYTES,
    parameter DATA_WIDTH = 5*DW,
    parameter BUFFER_TYPE = 3'b000 //PH BUFFER
)(
    input wire clk,            // Clock signal
    input wire rst_n,          // Active-low reset
    input wire wr_en,          // Write enable
    input wire send_signal,          // Read enable
    input wire [DATA_WIDTH -1:0] data_in, // Data input
    output reg [DATA_WIDTH-1:0] data_out, // Data output
    output wire full,          // FIFO full flag
    output wire empty,          // FIFO empty flag
    output reg [INFO_SIGNALS-1:0] PH_credit_consumed,
    output reg [INFO_SIGNALS-1:0] PD_credit_consumed,
    output reg [INFO_SIGNALS-1:0] NPH_credit_consumed,
    output reg [INFO_SIGNALS-1:0] NPD_credit_consumed,
    output reg [INFO_SIGNALS-1:0] CH_credit_consumed,
    output reg [INFO_SIGNALS-1:0] CD_credit_consumed,
    output reg [INFO_SIGNALS-1:0] ptlp,
    output reg [7:0] type_of_packet, //FOR NOW
    output reg [DATA_WIDTH-1:0] debug_mem [FIFO_DEPTH-1:0]
);

reg [ DATA_WIDTH - 1:0 ] mem [FIFO_DEPTH-1:0];
reg [$clog2(FIFO_DEPTH)-1:0]wr_ptr;
reg [$clog2(FIFO_DEPTH)-1:0]rd_ptr;

reg [ DATA_WIDTH -1:0] temp; // temp reg 

assign full = (ptlp==FIFO_DEPTH);
assign empty = (ptlp ==0);
assign debug_mem = mem;

//write block
always @(posedge clk or negedge rst_n) begin
   if (!rst_n)begin
    ptlp<=0;
    wr_ptr<=0;
   end 
   else if (!full && wr_en ) begin
    mem[wr_ptr]<=data_in;
    wr_ptr<=wr_ptr+1;
    ptlp<=ptlp+1;
   end
end

always @(posedge clk or negedge rst_n) begin
    temp <= mem[rd_ptr]; 
    type_of_packet <= temp[7:0]; // FOR NOW

    if (!rst_n)begin
        ptlp<=0;
        rd_ptr<=0;
    end
    else if(!empty && send_signal)begin
        data_out<=mem[rd_ptr];
        rd_ptr<=rd_ptr+1;
        ptlp<=ptlp-1;

        case({type_of_packet[7:5],type_of_packet[4:0]})
        8'b001_10xx:PH_credit_consumed<=PH_credit_consumed+1; 
        8'b010_00000,8'b011_00000,8'b010_00010,8'b010_00100,8'b010_00101,8'b011_10xxx:PD_credit_consumed<=PD_credit_consumed+1; 
        8'b000_00000,8'b001_00000,8'b000_00001,8'b001_00001,8'b000_00010,8'b000_00100,8'b000_00101:NPH_credit_consumed<=NPH_credit_consumed+1; 
        011:NPD_credit_consumed<=NPH_credit_consumed+1; 
        8'b000_01010,8'b000_01011:CH_credit_consumed<=CH_credit_consumed+1; 
        8'b010_01010,8'b010_01011:CD_credit_consumed<=CD_credit_consumed+1; 
    endcase
    end
end

endmodule