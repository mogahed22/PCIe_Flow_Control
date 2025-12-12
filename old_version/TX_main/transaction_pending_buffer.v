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
    input wire ack_dll,
    input wire [DATA_WIDTH -1:0] data_in, // Data input
    output reg [DATA_WIDTH-1:0] data_out, // Data output
    output wire full,          // FIFO full flag
    output wire empty,          // FIFO empty flag
    output reg [INFO_SIGNALS-1:0] PH_credit_consumed=0,
    output reg [INFO_SIGNALS-1:0] PD_credit_consumed=0,
    output reg [INFO_SIGNALS-1:0] NPH_credit_consumed=0,
    output reg [INFO_SIGNALS-1:0] NPD_credit_consumed=0,
    output reg [INFO_SIGNALS-1:0] CH_credit_consumed=0,
    output reg [INFO_SIGNALS-1:0] CD_credit_consumed=0,
    output reg [FIFO_DEPTH-1:0] ptlp=0,
    output reg [7:0] type_of_packet =0//FOR NOW
);

reg [ DATA_WIDTH - 1:0 ] mem [FIFO_DEPTH-1:0];
reg [FIFO_DEPTH-1:0]wr_ptr=0;
reg [FIFO_DEPTH-1:0]rd_ptr=0;
reg [INFO_SIGNALS-1:0] ph_packets_counter;
reg [INFO_SIGNALS-1:0] pd_packets_counter;
reg [INFO_SIGNALS-1:0] nph_packets_counter;
reg [INFO_SIGNALS-1:0] npd_packets_counter;
reg [INFO_SIGNALS-1:0] ch_packets_counter;
reg [INFO_SIGNALS-1:0] cd_packets_counter;

reg [ DATA_WIDTH -1:0] temp; // temp reg 
reg ack_dll_reg ;
reg send_signal_reg;

assign full = (ptlp==FIFO_DEPTH);
assign empty = (ptlp ==0);
//assign ack_dll_reg = ack_dll;

//write block //********************checked********************************//
always @(posedge clk or negedge rst_n) begin

    //ack_dll_reg <= ack_dll;

   if (!rst_n)begin

        ptlp<=0;
        wr_ptr<=0;
        
   end 

   else if (!full && wr_en ) begin
    
        if(wr_ptr==64)begin
            wr_ptr<=0;
            mem[wr_ptr]<=data_in;
        end
        else begin
            mem[wr_ptr]<=data_in;
            wr_ptr<=wr_ptr+1;
        end
        ptlp<=ptlp+1;
   
   end

end
//********************************************************************************************************

always @(posedge clk or negedge rst_n) begin

    temp <= mem[rd_ptr];  
    type_of_packet <= temp[7:0]; // FOR NOW

    ack_dll_reg <= ack_dll;
    send_signal_reg <= send_signal;

    if (!rst_n)begin
        
        ptlp<=0;
        rd_ptr<=0;
        data_out<=0;
        ph_packets_counter <= 0;
        pd_packets_counter <= 0;
        nph_packets_counter <= 0;
        npd_packets_counter <= 0;
        ch_packets_counter <= 0;
        cd_packets_counter <= 0;
        PH_credit_consumed <=0;
        PD_credit_consumed <=0;
        NPH_credit_consumed <=0;
        NPD_credit_consumed <=0;
        CH_credit_consumed <=0;
        CD_credit_consumed <=0;

    
    end
    else begin 
        if(!empty && send_signal_reg)begin

            //temp <= mem[rd_ptr];  
            //type_of_packet <= temp[7:0]; // FOR NOW

            case(type_of_packet[7:0])
            
                8'b00110000:begin
                    
                    ph_packets_counter<=ph_packets_counter+1;

                end 

                
                8'b01000000,8'b01100000,8'b01000010,8'b01000100,8'b01000101,8'b01110000:begin

                    pd_packets_counter<=pd_packets_counter+1;
                    ph_packets_counter<=ph_packets_counter+1;


                end
                    
                
                8'b00000000,8'b00100000,8'b00000001,8'b00100001,8'b00000010,8'b00000100,8'b00000101:begin
                    
                    nph_packets_counter<=nph_packets_counter+1;

                end
                
                //011:NPD_credit_consumed<=NPD_credit_consumed+1; 
                
                8'b00001010,8'b00001011:begin
                    
                    ch_packets_counter<=ch_packets_counter+1;

                end

                
                8'b01001010,8'b01001011:begin
                    
                    cd_packets_counter<=cd_packets_counter+1;
                    ch_packets_counter<=ch_packets_counter+1;

                end
            
            endcase

            
            
            if(rd_ptr==FIFO_DEPTH)begin
                rd_ptr<=0;
                data_out<=mem[rd_ptr];
            end
            else begin
                data_out<=mem[rd_ptr];
                rd_ptr<=rd_ptr+1;
            end

            ptlp<=ptlp-1;
            end
    end

    if(ack_dll_reg)begin

        PH_credit_consumed<=PH_credit_consumed+ph_packets_counter;

        PD_credit_consumed<=PD_credit_consumed+pd_packets_counter;

        NPH_credit_consumed<=NPH_credit_consumed+nph_packets_counter;
        
        NPD_credit_consumed<=NPD_credit_consumed+npd_packets_counter;
        
        CH_credit_consumed<=CH_credit_consumed+ch_packets_counter;
        
        CD_credit_consumed<=CD_credit_consumed+cd_packets_counter;
                
        ph_packets_counter <= 0;
        pd_packets_counter <= 0;
        nph_packets_counter <= 0;
        npd_packets_counter <= 0;
        ch_packets_counter <= 0;
        cd_packets_counter <= 0;


                //ack_dll_reg<=0;
            
        end
            
    else begin

        PH_credit_consumed<=PH_credit_consumed;
        
        PD_credit_consumed<=PD_credit_consumed;
        
        NPH_credit_consumed<=NPH_credit_consumed;
        
        NPD_credit_consumed<=NPD_credit_consumed;
        
        CH_credit_consumed<=CH_credit_consumed;
        
        CD_credit_consumed<=CD_credit_consumed;
    
    
    end
    
    
end

endmodule