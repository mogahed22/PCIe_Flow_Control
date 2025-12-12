module FC_gating_logic#(
    parameter INFO_SIGNALS = 10 ,  // Width of each data word //size of credit
    parameter BYTES=8,
    parameter FIFO_DEPTH = 65,  // Depth of the FIFO (number of entries) //number of credits
    parameter DW = 4* BYTES,
    parameter DATA_WIDTH = 5*DW,
    parameter BUFFER_TYPE = 3'b000, //PH BUFFER
    parameter VALUE = 1 << 8
)(
    input wire [INFO_SIGNALS-1:0] PH_credit_consumed,
    input wire [INFO_SIGNALS-1:0] PD_credit_consumed,// consumed
    input wire [INFO_SIGNALS-1:0] NPH_credit_consumed,
    input wire [INFO_SIGNALS-1:0] NPD_credit_consumed,
    input wire [INFO_SIGNALS-1:0] CH_credit_consumed,
    input wire [INFO_SIGNALS-1:0] CD_credit_consumed,
    input wire [INFO_SIGNALS-1:0] PH_credit_limit,
    input wire [INFO_SIGNALS-1:0] PD_credit_limit,
    input wire [INFO_SIGNALS-1:0] NPH_credit_limit,
    input wire [INFO_SIGNALS-1:0] NPD_credit_limit,
    input wire [INFO_SIGNALS-1:0] CH_credit_limit,
    input wire [INFO_SIGNALS-1:0] CD_credit_limit,
    input wire [INFO_SIGNALS-1:0] ptlp,
    input wire clk,
    input wire [7:0] type_of_packet,
    output reg send_signal
);

reg [INFO_SIGNALS-1:0] credit_required;
reg [INFO_SIGNALS-1:0] send_condition;
reg [INFO_SIGNALS-1:0] h_send_condition;
reg [INFO_SIGNALS-1:0] d_send_condition;
//reg [2:0] type_of_packet;
always @(posedge clk) begin
    case(type_of_packet)
    //posted header onlu
        8'b001_10000:begin
            credit_required <= PH_credit_consumed + ptlp; 
            h_send_condition <= (PH_credit_limit-credit_required) % VALUE;
            if(h_send_condition<= (VALUE)/2) begin
                send_signal <= 1'b1;
            end
            else begin
                send_signal<=1'b0;
            end
        end
        //posted header with data
         8'b010_00000,8'b011_00000,8'b010_00010,8'b010_00100,8'b010_00101,8'b011_10xxx:begin
            credit_required <= PH_credit_consumed + ptlp; 
            h_send_condition <= (PH_credit_limit-credit_required) % VALUE;
            credit_required <= PD_credit_consumed + ptlp; 
            d_send_condition <= (PD_credit_limit-credit_required) % VALUE;
            if(h_send_condition<= (VALUE)/2 && d_send_condition<= (VALUE)/2) begin
                send_signal <= 1'b1;
            end
            else begin
                send_signal<=1'b0;
            end
        end
        //non posted header
       8'b000_00000,8'b001_00000,8'b000_00001,8'b001_00001,8'b000_00010,8'b000_00100,8'b000_00101:begin
            credit_required <= NPH_credit_consumed + ptlp; 
            h_send_condition <= (NPH_credit_limit-credit_required) % VALUE;
            if(h_send_condition<= (VALUE)/2) begin
                send_signal <= 1'b1;
            end
            else begin
                send_signal<=1'b0;
    end
        end
        011:begin
             credit_required <= NPD_credit_consumed + ptlp; 
            send_condition <= (NPD_credit_limit-credit_required) % VALUE;
        end
        //completion header
        8'b000_01010,8'b000_01011:begin
             credit_required <= CH_credit_consumed + ptlp; 
            h_send_condition <= (CH_credit_limit-credit_required) % VALUE;
            if(h_send_condition<= (VALUE)/2) begin
                send_signal <= 1'b1;
            end
            else begin
                send_signal<=1'b0;
    end
        end
        //completion data
       8'b010_01010,8'b010_01011:begin
            credit_required <= CH_credit_consumed + ptlp;
            h_send_condition <= (CH_credit_limit-credit_required) % VALUE;
            credit_required <= CD_credit_consumed + ptlp; 
            d_send_condition <= (CD_credit_limit-credit_required) % VALUE;
            if(h_send_condition<= (VALUE)/2&&d_send_condition<= (VALUE)/2) begin
                send_signal <= 1'b1;
            end
            else begin
                send_signal<=1'b0;
        end
       end
    endcase 
end
endmodule