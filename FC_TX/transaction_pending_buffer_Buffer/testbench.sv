// Testbench for fifo_tlp_buffer

module tb_fifo_tlp_buffer;
     parameter DEPTH = 16;
    //parameter ADDR_WIDTH = $clog2(DEPTH),
    parameter INFO_SIGNALS = 10 ;  // Width of each data word //size of credit
    parameter BYTES=8;
    parameter FIFO_DEPTH = 64;  // Depth of the FIFO (number of entries) //number of credits
    parameter DW = 4* BYTES;
    parameter DATA_WIDTH = 8*DW;
    parameter DATA_OUT = 4*DW;
    // Testbench signals
    logic clk;
    logic rst_n;
    logic init_flag,busy,full;
    logic write_enable,send_signal;
    logic [DATA_WIDTH-1:0] fifo_data_in;

    logic [DATA_OUT-1:0] fifo_data_out;
    logic tlp_coming;
    logic tlp_end;
    logic [7:0]tlp_length;
    logic fifo_empty;
    logic fifo_full;
    logic [7:0] type_of_packet;

    // Instantiate the DUT
    fifo_tlp_buffer #(
        .DATA_WIDTH(DATA_WIDTH),
        .DEPTH(DEPTH)
    ) dut (
        .clk(clk),.write_enable(write_enable),
        .rst_n(rst_n),.busy(busy),.full(full),
        .init_flag(init_flag),
        .send_signal(send_signal),
        .tlp_length(tlp_length),
        .fifo_data_in(fifo_data_in),
        .fifo_data_out(fifo_data_out),
        .tlp_coming(tlp_coming),
        .tlp_end(tlp_end),
        .fifo_empty(fifo_empty),
        .fifo_full(fifo_full),
        .type_of_packet(type_of_packet)
    );

    // Clock generation
   initial begin
    clk = 0;
    forever begin
        #5 clk = ~clk;
    end
   end


    task reset_phase();
        rst_n = 0;
        fifo_data_in = 555;
        init_flag = 0;
        send_signal = 0;
        write_enable=0;
        full=0;
        busy=0;
        repeat(2)@(posedge clk);
    endtask

    task write_phase();
        rst_n = 1;
        send_signal = 0;
            /*
            8'b001_10??:begin
                        ph_credit_consumed_reg <= increment_with_wrab(ph_credit_consumed_reg);
                    end
                    8'b010_00000,8'b011_00000,8'b010_00010,8'b010_00100,8'b010_00101,8'b011_10???:begin
                       ph_credit_consumed_reg <= increment_with_wrab(ph_credit_consumed_reg);
                       pd_credit_consumed_reg <= increment_with_wrab(pd_credit_consumed_reg);
                    end
                    8'b000_00000,8'b001_00000,8'b000_00001,8'b001_00001,8'b000_00010,8'b000_00100,8'b000_00101:begin
                       nph_credit_consumed_reg <= increment_with_wrab(nph_credit_consumed_reg);
                    end
                    8'b????_?011:begin
                        nph_credit_consumed_reg <= increment_with_wrab(nph_credit_consumed_reg);
                        npd_credit_consumed_reg <= increment_with_wrab(npd_credit_consumed_reg);
                    end
                    8'b000_01010,8'b000_01011:begin
                        ch_credit_consumed_reg <= increment_with_wrab(ch_credit_consumed_reg);
                    end
                    8'b010_01010,8'b010_01011:begin
                        ch_credit_consumed_reg <= increment_with_wrab(ch_credit_consumed_reg);
                        cd_credit_consumed_reg <= increment_with_wrab(cd_credit_consumed_reg);
                    end
            */
            write_enable = 1;
            @(posedge clk);
            fifo_data_in = {  $random, $random, $random, $random };
            fifo_data_in[7:0] = 8'b00110000;
            @(posedge clk);
            fifo_data_in = { $random, $random, $random, $random, $random, $random, $random, $random };
            fifo_data_in[7:0] = 8'b01100000;
            @(posedge clk);
            fifo_data_in = { $random, $random, $random, $random };
            fifo_data_in[7:0] = 8'b00000011;
            @(posedge clk);
            fifo_data_in = { $random, $random, $random, $random, $random, $random, $random, $random };
            fifo_data_in[7:0] = 8'b01100000;
            @(posedge clk);
            fifo_data_in = { $random, $random, $random, $random };
            fifo_data_in[7:0] = 8'b00001010;
            @(posedge clk);
            fifo_data_in = { $random, $random, $random, $random, $random, $random, $random, $random };
            fifo_data_in[7:0] = 8'b01001011;
            @(posedge clk);
            write_enable=0;
    endtask

    task read_phase();
        rst_n = 1;
        send_signal = 0;
        repeat(30)begin
            send_signal = 1;
            @(posedge clk);
        end
        busy=1;
        full=0;
        repeat(5)@(posedge clk);
        full = 1;
        busy=0;
        repeat(5)@(posedge clk);
        full = 0 ; busy = 0; send_signal = 1;
        repeat(5)@(posedge clk);
    endtask

    task read_and_write_phase();
        fork
            write_phase();
            read_phase();
        join
    endtask

    initial begin
        reset_phase();
        write_phase();
        read_phase();
        read_and_write_phase();
        reset_phase();
        $stop;
    end
    // Test scenario
    /*initial begin
        $display("Starting test...");
        rst_n = 0; init_flag = 0; send_signal = 0; write_enable = 0; fifo_data_in = 0;

        // Reset pulse
        repeat(3) @(posedge clk);
        rst_n = 1;
        @(posedge clk);

        // Write multiple packets
        for (int i = 0; i < 5; i++) begin
            fifo_data_in = {24'hABCDEF, i};
            write_enable = 1;
            @(posedge clk);
        end
        write_enable = 0;

        // Try writing when FIFO is full
        repeat(DEPTH) begin
            fifo_data_in = $random;
            write_enable = 1;
            @(posedge clk);
            if (fifo_full) disable write_full_test;
        end
        write_full_test:
        write_enable = 0;

        // Read TLP packets
        repeat(15) begin
            send_signal = 1;
            repeat(3)@(posedge clk);
            send_signal = 0;
            repeat(2) @(posedge clk); // Wait for tlp_end
        end

        // Read when FIFO is empty
        send_signal = 1;
        repeat(3)@(posedge clk);
        send_signal = 0;
        repeat(2) @(posedge clk);

        // Finish
        $display("Test complete.");
        $stop;
    end*/

    // Monitor signals
    initial begin
        /*$display("Time\ttlp_coming\ttlp_end\tfifo_out\ttype_of_packet\tfifo_empty\tfifo_full");
        forever begin
            @(posedge clk);
            $display("%0t\t%b\t%b\t%h\t%h\t%b\t%b", $time, tlp_coming, tlp_end, fifo_data_out, type_of_packet, fifo_empty, fifo_full);
        end*/
        fork
           // display_data_input();
            display_outputs();
        join
        
    end

    task display_outputs();
        forever begin
            @(posedge clk);
            $display("%0t || data_input = %0d || write_ptr = %0d || fifo_count = %0d",
            $time,fifo_data_in,dut.write_ptr,dut.fifo_count);
            $display("%0t | tlp_coming = %b | tlp_end = %b | fifo_data_out = %0d | tlp_length = %0d | type_of_packet = %0d | fifo_empty = %b | fifo_full = %b",
             $time, tlp_coming, tlp_end, fifo_data_out, tlp_length, type_of_packet, fifo_empty, fifo_full);
  
        end
    endtask

    task display_data_input();
        forever begin
            @(posedge clk);
            $display("%0t || data_input = %b || write_ptr = %B",
            $time,fifo_data_in,dut.write_ptr);
        end 
    endtask


endmodule
