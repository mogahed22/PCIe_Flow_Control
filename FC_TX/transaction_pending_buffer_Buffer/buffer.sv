module fifo_tlp_buffer #(
    parameter DEPTH = 16,
    //parameter ADDR_WIDTH = $clog2(DEPTH),
    parameter INFO_SIGNALS = 10 ,  // Width of each data word //size of credit
    parameter BYTES=8,
    parameter FIFO_DEPTH = 64,  // Depth of the FIFO (number of entries) //number of credits
    parameter DW = 4* BYTES,
    parameter DATA_WIDTH = 8*DW,
    parameter DATA_OUT = 4*DW
)(
    input  logic                  clk,
    input  logic                  rst_n,
    input  logic                  init_flag,
    input  logic                   full,busy,
    input  logic                  write_enable,send_signal,
    input  logic [DATA_WIDTH-1:0] fifo_data_in,

    output logic [DATA_OUT-1:0] fifo_data_out,
    output logic [7:0]            tlp_length,
    output logic                  tlp_coming,
    output logic                  tlp_end,
    output logic                  fifo_empty,
    output logic                  fifo_full,
    output logic                  [7:0] type_of_packet,type_of_packet_out//FOR NOW
);

    // ----------------------------
    // FIFO Internal Memory
    // ----------------------------
    logic [DATA_WIDTH-1:0] fifo_mem [FIFO_DEPTH-1:0];
    logic [FIFO_DEPTH-1:0] write_ptr=0, read_ptr=0;
    logic [5:0]   fifo_count;
    logic [1:0] output_phase=0;
    //logic send_signal;
    reg [ DATA_WIDTH -1:0] temp; // temp reg 
   // logic                  write_enable;

    assign fifo_empty = (fifo_count == 0);
    assign fifo_full  = (fifo_count == FIFO_DEPTH-1);
    //assign write_enable = (fifo_full)? 0 : 1 ;
    //assign send_signal=input_send_signal;

    // ----------------------------
    // FIFO Write Logic
    // ----------------------------
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n || fifo_full) begin
            write_ptr <= 0;
           /* fifo_data_in <= 0;
            init_flag <=0;
            send_signal <=0;*/
        end else if (write_enable && !fifo_full) begin
            fifo_mem[write_ptr] <= fifo_data_in;
            write_ptr <= write_ptr + 1;
        end
    end

    // ----------------------------
    // FIFO Read Logic
    // ----------------------------
    logic [1:0] read_phase;

    always_ff @(posedge clk or negedge rst_n) begin

        if (!rst_n) begin
            read_ptr <= 0;
            read_phase <= 0;
            tlp_coming <= 0;
            tlp_end    <= 0;
            tlp_length<=0;
            fifo_data_out <= 0;
            output_phase<=0;
        end 
        else begin
                temp <= fifo_mem[read_ptr];
                tlp_coming <= 0;
                tlp_end    <= 0;
                type_of_packet <= temp[7:0];
                
                if(busy ||full)begin
                    fifo_data_out<=0;
                end

                else begin

                    if (send_signal && !fifo_empty && read_phase == 0) begin
                        tlp_coming <= 1;         // First cycle: signal packet is coming
                        read_phase <= 1;
                        tlp_length <= temp[31:24];
                    end
                    else if (read_phase == 1) begin
                    //fifo_data_out <= fifo_mem[read_ptr]; // Second cycle: send data
                        if(output_phase==0)begin
                            fifo_data_out <= fifo_mem[read_ptr][127:0]; // Second cycle: send data
                            output_phase<=output_phase+1;
                            type_of_packet_out<= type_of_packet;
                        end
                        else if (output_phase==1)begin
                            case (type_of_packet[7:5])
                                3'b010,2'b011:begin
                                    fifo_data_out<= fifo_mem[read_ptr][255:128];
                                    output_phase <=0;
                                    read_ptr <= read_ptr+1;
                                    //output_phase <=2;
                                end 
                                default: begin
                                    read_ptr<=read_ptr+1;
                                    output_phase <=0;
                                end
                            endcase
                    
                        // read_ptr <= read_ptr + 1;
                            read_phase <= 2;
                        end
                    end
                    else if (read_phase==2) begin
                            tlp_end <= 1;           // Third cycle: signal end of packet
                            read_phase <= 0;
                        end
                 end
            end
    end

    // ----------------------------
    // FIFO Counter Logic
    // ----------------------------
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            fifo_count <= 0;
        end else begin
            case ({write_enable && !fifo_full, send_signal && !fifo_empty && read_phase == 0})
                2'b10: fifo_count <= fifo_count + 1; // write only
                2'b01: fifo_count <= fifo_count - 1; // read only (only when read_phase == 0)
                default: fifo_count <= fifo_count;   // no change or simultaneous (ignored here)
            endcase
        end
    end

endmodule















/*module transaction_pending_buffer#(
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
    output reg [7:0] type_of_packet, //FOR NOW
    //output reg [DATA_WIDTH-1:0] debug_mem [FIFO_DEPTH-1:0]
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
   end 
   else if (!full && wr_en ) begin
    mem[wr_ptr]<=data_in;
    wr_ptr<=wr_ptr+1;
   end
end


//read block
always @(posedge clk or negedge rst_n) begin
    temp <= mem[rd_ptr]; 
    type_of_packet <= temp[7:0]; // FOR NOW

    if (!rst_n)begin
        ptlp<=0;
        rd_ptr<=0;
    end
    else if(!empty && send_signal)begin
        data_out<=mem[rd_ptr];
    end
end

endmodule*/