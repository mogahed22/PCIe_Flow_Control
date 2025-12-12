module RX_element_VC0#(
    //parameter CREDIT_LIMIT_WIDTH_HDR = 7 , //size of credit
    parameter BYTES=8,
    parameter FIFO_DEPTH = 1024,  // Depth of the FIFO (number of entries) //number of credits
    parameter DW = 4* BYTES,
    parameter DATA_IN_WIDTH = 8*DW, //8*4=32byte or 8*4*8 bits
    parameter DATA_WIDTH_MODIFIED = 4*DW,
    parameter CREDIT_LIMIT_WIDTH_HDR = 8 ,//8
    parameter CREDIT_LIMIT_WIDTH_DATA = 12 //8,
    //parameter BUFFER_TYPE = 3'b000 //PH BUFFER
)(
    input wire [DATA_IN_WIDTH-1:0] data_in, // Data input

    input wire clk,            // Clock signal
    input wire rst_n,          // Active-low reset
    input wire init_flag,
    input wire running_time,
    
    input wire phdr_rd_en,          // Read enable
    input wire pdata_rd_en,          // Read enable
    output reg [DATA_WIDTH_MODIFIED-1:0] phdr_data_out, // Data output
    output reg [DATA_WIDTH_MODIFIED-1:0] pdata_data_out, // Data output
    output reg phdr_full,          // FIFO full flag
    output reg phdr_empty,          // FIFO empty flag
    output reg pdata_full,          // FIFO full flag
    output reg pdata_empty,          // FIFO empty flag
    output reg [CREDIT_LIMIT_WIDTH_HDR-1:0]phdr_credit_limit ,  //ph_credit_limit 11 12 bits 
    output reg [CREDIT_LIMIT_WIDTH_DATA-1:0]pdata_credit_limit ,

    
    input wire nphdr_rd_en,          // Read enable
    input wire npdata_rd_en,          // Read enable
    output reg [DATA_WIDTH_MODIFIED-1:0] nphdr_data_out, // Data output
    output reg [DATA_WIDTH_MODIFIED-1:0] npdata_data_out, // Data output
    output reg nphdr_full,          // FIFO full flag
    output reg nphdr_empty,          // FIFO empty flag
    output reg npdata_full,          // FIFO full flag
    output reg npdata_empty,          // FIFO empty flag
    output reg [CREDIT_LIMIT_WIDTH_HDR-1:0]nphdr_credit_limit ,  //ph_credit_limit 11 12 bits 
    output reg [CREDIT_LIMIT_WIDTH_DATA-1:0]npdata_credit_limit ,

    
    input wire chdr_rd_en,          // Read enable
    input wire cdata_rd_en,          // Read enable
    output reg [DATA_WIDTH_MODIFIED-1:0] chdr_data_out, // Data output
    output reg [DATA_WIDTH_MODIFIED-1:0] cdata_data_out, // Data output
    output reg chdr_full,          // FIFO full flag
    output reg chdr_empty,          // FIFO empty flag
    output reg cdata_full,          // FIFO full flag
    output reg cdata_empty,          // FIFO empty flag
    output reg [CREDIT_LIMIT_WIDTH_HDR-1:0]chdr_credit_limit ,  //ph_credit_limit 11 12 bits 
    output reg [CREDIT_LIMIT_WIDTH_DATA-1:0]cdata_credit_limit
    
);

 reg [DATA_WIDTH_MODIFIED-1:0] ph_data_in=0; // Data input
 reg [DATA_WIDTH_MODIFIED-1:0] pd_data_in=0; // Data input
 reg [DATA_WIDTH_MODIFIED-1:0] nph_data_in=0; // Data input
 reg [DATA_WIDTH_MODIFIED-1:0] npd_data_in=0; // Data input
 reg [DATA_WIDTH_MODIFIED-1:0] ch_data_in=0; // Data input
 reg [DATA_WIDTH_MODIFIED-1:0] cd_data_in=0; // Data input
 reg phdr_wr_en;          // Write enable
 reg pdata_wr_en;          // Write enable
 reg nphdr_wr_en;          // Write enable
 reg npdata_wr_en;          // Write enable
 reg chdr_wr_en;          // Write enable
 reg cdata_wr_en;          // Write enable


PHD_receiver_buffer  posted_header_data_buffer(
    .clk(clk),.rst_n(rst_n),.init_flag(init_flag),.running_time(running_time),.hdr_wr_en(phdr_wr_en),
    .data_wr_en(pdata_wr_en),.hdr_rd_en(phdr_rd_en),.data_rd_en(pdata_rd_en),.hdr_data_in(ph_data_in),
    .data_data_in(pd_data_in),.hdr_full(phdr_full),.hdr_empty(phdr_empty),.data_full(pdata_full),
    .data_empty(pdata_empty),.phdr_credit_limit(phdr_credit_limit),.pdata_credit_limit(pdata_credit_limit),
    .hdr_data_out(phdr_data_out),.data_data_out(pdata_data_out)
);

NPHD_receiver_buffer  Non_posted_header_data_buffer(
    .clk(clk),.rst_n(rst_n),.init_flag(init_flag),.running_time(running_time),.hdr_wr_en(nphdr_wr_en),
    .data_wr_en(npdata_wr_en),.hdr_rd_en(nphdr_rd_en),.data_rd_en(npdata_rd_en),.hdr_data_in(nph_data_in),
    .data_data_in(npd_data_in),.hdr_full(nphdr_full),.hdr_empty(nphdr_empty),.data_full(npdata_full),
    .data_empty(npdata_empty),.nphdr_credit_limit(nphdr_credit_limit),.npdata_credit_limit(npdata_credit_limit),
    .hdr_data_out(nphdr_data_out),.data_data_out(npdata_data_out)
);

CHD_receiver_buffer  completion_header_data_buffer(
    .clk(clk),.rst_n(rst_n),.init_flag(init_flag),.running_time(running_time),.hdr_wr_en(chdr_wr_en),
    .data_wr_en(cdata_wr_en),.hdr_rd_en(chdr_rd_en),.data_rd_en(cdata_rd_en),.hdr_data_in(ch_data_in),
    .data_data_in(cd_data_in),.hdr_full(chdr_full),.hdr_empty(chdr_empty),.data_full(cdata_full),
    .data_empty(cdata_empty),.chdr_credit_limit(chdr_credit_limit),.cdata_credit_limit(cdata_credit_limit),
    .hdr_data_out(chdr_data_out),.data_data_out(cdata_data_out)
);
/*checking mechanism to detrmin if the packet is posted , nonposted or completions,
and if the packet is header only or header with data and put every thing in the suitable buffer
*/

logic error_flag;
logic cs , ns;
always @(posedge clk) begin

        if (running_time)begin
        
            case(data_in[7:5])
                3'b000,3'b001:begin   //header no data
                    case(data_in[4:0])
                    //posted header
                        5'b00000,5'b00101,5'b10000:begin
                            phdr_wr_en<=1;
                            pdata_wr_en<=0;
                            ph_data_in<=data_in[127:0];
                        end
                    //nonposted header
                        5'b00001,5'b00010,5'b00100:begin
                            nphdr_wr_en<=1;
                            npdata_wr_en<=0;
                            nph_data_in<=data_in[127:0];
                        end
                    //completion header
                        5'b01010,5'b01011:begin
                            chdr_wr_en<=1;
                            cdata_wr_en<=0;
                            ch_data_in<=data_in[127:0];
                        end
                    endcase
                end
                3'b010,3'b011:begin   //header with data
                    case(data_in[4:0])
                        //posted data
                        5'b00010,5'b10000,5'b00100:begin
                            phdr_wr_en<=1;
                            pdata_wr_en<=1;
                            ph_data_in<=data_in[127:0];
                            pd_data_in<=data_in[255:128];
                        end
                        //non posted data
                        5'b00000,5'b00101:begin
                            nphdr_wr_en<=1;
                            npdata_wr_en<=1;
                            nph_data_in<=data_in[127:0];
                            npd_data_in<=data_in[255:128];
                        end
                        //completion data
                        5'b01010,5'b01011:begin
                            chdr_wr_en<=1;
                            cdata_wr_en<=1;
                            ch_data_in<=data_in[127:0];
                            cd_data_in<=data_in[255:128];
                        end
                    endcase
                end
            endcase
          
        end
        else begin
            phdr_wr_en<=0;
            pdata_wr_en<=0;
            phdr_wr_en<=0;
            pdata_wr_en<=0;
            phdr_wr_en<=0;
            pdata_wr_en<=0;
        end
    end
//end

endmodule


 