module RX_element_VC0#(
    parameter INFO_SIGNALS = 10 , //size of credit
    parameter BYTES=8,
    parameter FIFO_DEPTH = 1024,  // Depth of the FIFO (number of entries) //number of credits
    parameter DW = 4* BYTES,
    parameter DATA_WIDTH = 8*DW //8*4=32byte or 8*4*8 bits
    //parameter BUFFER_TYPE = 3'b000 //PH BUFFER
)(
    input wire [DATA_WIDTH-1:0]data_in,
    input wire clk,

    input wire ph_rst_n,          // Active-low reset
    input wire ph_wr_en,          // Write enable
    input wire ph_rd_en,          // Read enable
    output wire [DATA_WIDTH-1:0] ph_data_out, // Data output
    output wire ph_full,          // FIFO full flag
    output wire ph_empty,          // FIFO empty flag
    output wire [INFO_SIGNALS-1:0]ph_credit_limit,

    input wire pd_rst_n,          // Active-low reset
    input wire pd_wr_en,          // Write enable
    input wire pd_rd_en,          // Read enable
    output wire [DATA_WIDTH-1:0] pd_data_out, // Data output
    output wire pd_full,          // FIFO full flag
    output wire pd_empty,          // FIFO empty flag
    output wire [INFO_SIGNALS-1:0] pd_credit_limit,

    input wire nph_rst_n,          // Active-low reset
    input wire nph_wr_en,          // Write enable
    input wire nph_rd_en,          // Read enable
    output wire [DATA_WIDTH-1:0] nph_data_out, // Data output
    output wire nph_full,          // FIFO full flag
    output wire nph_empty,          // FIFO empty flag
    output wire [INFO_SIGNALS-1:0] nph_credit_limit,

    input wire npd_rst_n,          // Active-low reset
    input wire npd_wr_en,          // Write enable
    input wire npd_rd_en,          // Read enable
    output wire [DATA_WIDTH-1:0] npd_data_out, // Data output
    output wire npd_full,          // FIFO full flag
    output wire npd_empty,          // FIFO empty flag
    output wire [INFO_SIGNALS-1:0] npd_credit_limit,

    input wire ch_rst_n,          // Active-low reset
    input wire ch_wr_en,          // Write enable
    input wire ch_rd_en,          // Read enable
    output wire [DATA_WIDTH-1:0] ch_data_out, // Data output
    output wire ch_full,          // FIFO full flag
    output wire ch_empty,          // FIFO empty flag
    output wire [INFO_SIGNALS-1:0] ch_credit_limit,

    input wire cd_rst_n,          // Active-low reset
    input wire cd_wr_en,          // Write enable
    input wire cd_rd_en,          // Read enable    
    output wire [DATA_WIDTH-1:0] cd_data_out, // Data output
    output wire cd_full,          // FIFO full flag
    output wire cd_empty,          // FIFO empty flag
    output wire [INFO_SIGNALS-1:0] cd_credit_limit,

    output reg error_flag
);

 reg [DATA_WIDTH-1:0] ph_data_in; // Data input
 reg [DATA_WIDTH-1:0] pd_data_in; // Data input
 reg [DATA_WIDTH-1:0] nph_data_in; // Data input
 reg [DATA_WIDTH-1:0] npd_data_in; // Data input
 reg [DATA_WIDTH-1:0] ch_data_in; // Data input
 reg [DATA_WIDTH-1:0] cd_data_in; // Data input


PH_receiver_buffer  posted_header_buffer(clk,ph_rst_n,ph_wr_en,ph_rd_en,ph_data_in,ph_data_out,ph_full,ph_empty,ph_credit_limit);
PD_receiver_buffer  posted_data_buffer(clk,pd_rst_n,pd_wr_en,pd_rd_en,pd_data_in,pd_data_out,pd_full,pd_empty,pd_credit_limit);
NPH_receiver_buffer  non_posted_header_buffer(clk,nph_rst_n,nph_wr_en,nph_rd_en,nph_data_in,nph_data_out,nph_full,nph_empty,nph_credit_limit);
NPD_receiver_buffer  non_posted_data_buffer(clk,npd_rst_n,npd_wr_en,npd_rd_en,npd_data_in,npd_data_out,npd_full,npd_empty,npd_credit_limit);
CH_receiver_buffer  completion_header_buffer(clk,ch_rst_n,ch_wr_en,ch_rd_en,ch_data_in,ch_data_out,ch_full,ch_empty,ch_credit_limit);
CD_receiver_buffer  completion_data_buffer(clk,cd_rst_n,cd_wr_en,cd_rd_en,cd_data_in,cd_data_out,cd_full,cd_empty,cd_credit_limit);

/*checking mechanism to detrmin if the packet is posted , nonposted or completions,
and if the packet is header only or header with data and put every thing in the suitable buffer
*/



always @(posedge clk)begin
    case({data_in[7:5],data_in[4:0]})
        //posted cases
        8'b010_00000 , 8'b011_00000, 8'b010_00010, 8'b010_00100, 8'b010_00101:begin
            ph_data_in<=data_in[127:0];
            pd_data_in<=data_in[255:128];
        end
        8'b001_10xxx:begin
            //see routing field
        end
        8'b011_10xxx:begin
            //see routing field
        end

        //non posted cases
        8'b000_00000, 8'b001_00000, 8'b000_00001, 8'b001_00001, 8'b000_00010, 8'b000_00100, 8'b000_00101 :begin
            nph_data_in<=data_in[127:0];
        end

        //compeletion cases
        8'b000_01010 ,8'b000_01011:begin
            ch_data_in<=data_in[127:0];
        end
        8'b010_01010 ,8'b010_01011:begin
            ch_data_in<=data_in[127:0];
            cd_data_in<=data_in[255:128];
                end
                default: begin
            error_flag<=1'b1;
        end
    endcase
end
endmodule