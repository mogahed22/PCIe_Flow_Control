module PHD_receiver_buffer#(
    //parameter CREDIT_LIMIT_WIDTH_HDR = 7,  // Width of each data word //size of credit
    parameter BYTES=8,
    parameter FIFO_DEPTH = 64,  // Depth of the FIFO (number of entries) //number of credits
    parameter DW = 4* BYTES,
    parameter DATA_WIDTH = 4*DW, //8*4=32byte or 8*4*8 bits
    parameter BUFFER_TYPE = 3'b000, //PH BUFFER
    parameter CREDIT = 4*DW,
    parameter CREDIT_LIMIT_WIDTH_HDR = 8 ,//8
    parameter CREDIT_LIMIT_WIDTH_DATA = 12 //8,
)(
    input wire clk,            // Clock signal
    input wire rst_n,          // Active-low reset
    input wire init_flag,
    input wire running_time,
    input wire hdr_wr_en,          // Write enable
    input wire data_wr_en,          // Write enable
    input wire hdr_rd_en,          // Read enable
    input wire data_rd_en,          // Read enable
    input wire [DATA_WIDTH-1:0] hdr_data_in, // Data input
    input wire [DATA_WIDTH-1:0] data_data_in, // Data input
    output reg [DATA_WIDTH-1:0] hdr_data_out, // Data output
    output reg [DATA_WIDTH-1:0] data_data_out, // Data output
    output reg hdr_full,          // FIFO full flag
    output reg hdr_empty,          // FIFO empty flag
    output reg data_full,          // FIFO full flag
    output reg data_empty,          // FIFO empty flag
    output reg [CREDIT_LIMIT_WIDTH_HDR-1:0]phdr_credit_limit = FIFO_DEPTH,  //ph_credit_limit 11 12 bits 
    output reg [CREDIT_LIMIT_WIDTH_DATA-1:0]pdata_credit_limit = FIFO_DEPTH
);

reg [CREDIT-1:0] hdr_mem [FIFO_DEPTH-1:0];
reg [CREDIT-1:0] data_mem [FIFO_DEPTH-1:0];
reg [$clog2(FIFO_DEPTH)-1:0]hdr_wr_ptr=0;
reg [$clog2(FIFO_DEPTH)-1:0]hdr_rd_ptr=0;
reg [$clog2(FIFO_DEPTH)-1:0]data_wr_ptr=0;
reg [$clog2(FIFO_DEPTH)-1:0]data_rd_ptr=0;
reg [CREDIT_LIMIT_WIDTH_HDR-1:0] hdr_credit_received=0;
reg [CREDIT_LIMIT_WIDTH_DATA-1:0] data_credit_received=0;
reg [CREDIT_LIMIT_WIDTH_HDR-1:0] hdr_credit_alloc = FIFO_DEPTH; //i initialize it
reg [CREDIT_LIMIT_WIDTH_DATA-1:0] data_credit_alloc = FIFO_DEPTH; //i initialize it
reg hdr_error_flag;
reg data_error_flag;
//reg [6:0] hdr_credit_limit_counter;
//reg [6:0] data_credit_limit_counter;

//reg [CREDIT_LIMIT_WIDTH_HDR-1:0]ph_credit_limit_reg; 

assign hdr_full = (hdr_credit_received==FIFO_DEPTH);
assign hdr_empty = (hdr_credit_received ==0);
assign data_full = (data_credit_received==FIFO_DEPTH);
assign data_empty = (data_credit_received ==0);
//assign hdr_wr_en = (running_time && !hdr_full)?1:0;//مش هين�?ع يبقوا علي طول شغالين
//assign data_wr_en = (running_time&&!data_full)?1:0;
//assign hdr_rd_en = (running_time && !hdr_empty)?1:0;
//assign data_rd_en = (running_time && !data_empty)?1:0;

////اعدل ال credit allocate , credit limit و اخليهم بال credit


//write block
always @(posedge clk or negedge rst_n) begin
  
   if (!rst_n )begin
        hdr_data_out<=0; // Data output
        data_data_out<=0; // Data output
        phdr_credit_limit <= 0;  //ph_credit_limit 11 12 bits 
        pdata_credit_limit <= 0;
        hdr_wr_ptr<=0;
        data_rd_ptr<=0;
   end

   else if (init_flag)begin
        phdr_credit_limit <= FIFO_DEPTH; //i initialize it
        pdata_credit_limit <= FIFO_DEPTH; //i initialize it
   end

    else if(running_time)begin

        if (hdr_full==0 && hdr_wr_en) begin
            hdr_mem[hdr_wr_ptr]<=hdr_data_in;
            hdr_wr_ptr<=hdr_wr_ptr+1;
            hdr_credit_received<=hdr_credit_received+1;
            phdr_credit_limit<=hdr_credit_alloc; 

           // if(hdr_credit_received>hdr_credit_alloc)begin
                hdr_error_flag<=overflow_detect(hdr_credit_alloc,hdr_credit_received,8);
            //end
            //else hdr_error_flag <=1'b0;

            if(data_full == 0 && data_wr_en)begin
                data_mem[data_wr_ptr]<= data_data_in;
                data_wr_ptr <= data_wr_ptr +1;
                data_credit_received <= data_credit_received+1;
                pdata_credit_limit<= data_credit_alloc;
                
                //if(data_credit_received>data_credit_alloc)begin
                    data_error_flag<=overflow_detect(data_credit_alloc,data_credit_received,12);
                //end
                //else data_error_flag <=1'b0;

            end
            else begin

                data_mem[data_wr_ptr]<=0;
            
            end
        end
        else begin
            
           
            hdr_mem[hdr_wr_ptr]<=0;
        
        end
        
    end
   
end

//read block
always @(posedge clk or negedge rst_n) begin

    phdr_credit_limit <= FIFO_DEPTH; //i initialize it
    pdata_credit_limit <= FIFO_DEPTH; //i initialize it
    
    if (!rst_n)begin
       // phdr_credit_limit <= 0; //ph_credit_limit 11 12 bits 
        //pdata_credit_limit <= 0;
        hdr_rd_ptr<=0;
        data_rd_ptr <=0;
        hdr_credit_received<=0;
        data_credit_received<=0;
        hdr_credit_alloc <= 0; //i initialize it
        data_credit_alloc <= 0; //i initialize it

    end
    
    else if (init_flag)begin
        phdr_credit_limit <= FIFO_DEPTH; //i initialize it
        pdata_credit_limit <= FIFO_DEPTH; //i initialize it
   end
    
    else if(running_time)begin
        
        if(!hdr_empty && hdr_rd_en )begin
            hdr_data_out<=hdr_mem[hdr_rd_ptr];
            hdr_rd_ptr<=hdr_rd_ptr+1;
            hdr_credit_alloc <= hdr_credit_alloc +1;
            
            if (hdr_data_out[7:5]==3'b011 || hdr_data_out[7:5]==3'b010)begin
                
                if(!data_empty)begin
                    data_data_out<=data_mem[data_rd_ptr];
                    data_rd_ptr<=data_rd_ptr+1;
                    data_credit_alloc <= data_credit_alloc+1;
                    
                    //if(data_credit_received>data_credit_alloc)begin
                        data_error_flag<=overflow_detect(data_credit_alloc,data_credit_received,12);
                    //end
                    //else data_error_flag<=1'b0;
                    
                    if(data_credit_alloc<=2047)begin
                        pdata_credit_limit<=data_credit_alloc;
                    end
                    else begin
                        data_credit_alloc<=data_credit_alloc-2047;
                        pdata_credit_limit<=data_credit_alloc;
                    end 
                end
            end
            
                //if(hdr_credit_received>hdr_credit_alloc)begin
                    hdr_error_flag<=overflow_detect(hdr_credit_alloc,hdr_credit_received,8);
                //end
                //else hdr_error_flag <=1'b0;
            
                if(hdr_credit_alloc<=2047)begin
                    phdr_credit_limit<=hdr_credit_alloc;
                end
                else begin
                    hdr_credit_alloc<=hdr_credit_alloc-2047;
                    phdr_credit_limit<=hdr_credit_alloc;
                end 
       end
       else begin
             hdr_data_out<=0;
       end
        
    end
    
end


function overflow_detect;
        input logic [15:0] CA;
        input logic [15:0] CR;
        input integer FieldSize;

        logic [15:0] diff;
        logic [15:0] modulus;
        logic [15:0] half_range;

    begin
        diff      = CA - CR;
        modulus   = diff & ((1 << FieldSize) - 1);
        half_range = 1 << (FieldSize - 1);

        overflow_detect = (modulus > half_range);
    end
    endfunction

endmodule