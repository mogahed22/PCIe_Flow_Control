module NPH_receiver_buffer#(
    parameter INFO_SIGNALS = 10 ,  // Width of each data word //size of credit
    parameter BYTES=8,
    parameter FIFO_DEPTH = 64,  // Depth of the FIFO (number of entries) //number of credits
    parameter DW = 4* BYTES,
    parameter DATA_WIDTH = 4*DW, //8*4=32byte or 8*4*8 bits
    parameter BUFFER_TYPE = 3'b000, //PH BUFFER
    parameter CREDIT = 4*DW
)(
    input wire clk,            // Clock signal
    input wire rst_n,          // Active-low reset
    input wire wr_en,          // Write enable
    input wire rd_en,          // Read enable
    input wire [DATA_WIDTH-1:0] data_in, // Data input
    output reg [DATA_WIDTH-1:0] data_out, // Data output
    output wire full,          // FIFO full flag
    output wire empty,          // FIFO empty flag
    output reg [INFO_SIGNALS-1:0]ph_credit_limit   //ph_credit_limit 11 12 bits 
);

reg [CREDIT-1:0] mem [FIFO_DEPTH-1:0];
reg [$clog2(FIFO_DEPTH)-1:0]wr_ptr;
reg [$clog2(FIFO_DEPTH)-1:0]rd_ptr;
reg [INFO_SIGNALS-1:0] credit_received;
reg [INFO_SIGNALS:0] credit_alloc = FIFO_DEPTH; //i initialize it
reg error_flag;
reg [6:0] credit_limit_counter;
//reg [INFO_SIGNALS-1:0]ph_credit_limit_reg; 

assign full = (credit_received==FIFO_DEPTH);
assign empty = (credit_received ==0);

////اعدل ال credit allocate , credit limit و اخليهم بال credit


//write block
always @(posedge clk or negedge rst_n) begin
  
   if (!rst_n)begin
    credit_received<=0;
    wr_ptr<=0;
    ph_credit_limit<={BUFFER_TYPE,credit_alloc};
   end

   else if (!full && wr_en && (credit_received<credit_alloc) ) begin
        mem[wr_ptr]<=data_in;
        wr_ptr<=wr_ptr+1;
        credit_received<=credit_received+1;
        ph_credit_limit<={BUFFER_TYPE,credit_alloc}; 
        if(credit_received>credit_alloc)begin
            error_flag<=1'b1;
        end
   end
end

//read block
always @(posedge clk or negedge rst_n) begin
    if (!rst_n)begin
        credit_received<=0;
        rd_ptr<=0;
    end
    else if(!empty && rd_en && (credit_alloc < FIFO_DEPTH))begin
        data_out<=mem[rd_ptr];
        rd_ptr<=rd_ptr+1;
        credit_alloc <= credit_alloc +1;
        if(credit_received>credit_alloc)begin
            error_flag<=1'b1;
        end
        else begin
           if(credit_alloc<=2047)begin
                ph_credit_limit<={BUFFER_TYPE,credit_alloc};
            end
            else begin
                credit_alloc<=credit_alloc-2047;
                ph_credit_limit<={BUFFER_TYPE,credit_alloc};
            end 
        end
       end
end

endmodule