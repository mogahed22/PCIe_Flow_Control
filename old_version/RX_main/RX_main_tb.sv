`timescale 1ns/1ps

module tb_RX_element_VC0();

    // Parameters matching DUT
    parameter INFO_SIGNALS = 10;
    parameter BYTES = 8;
    parameter FIFO_DEPTH = 1024;
    parameter DW = 4*BYTES;
    parameter DATA_WIDTH = 8*DW;

    // Clock and Reset
    logic clk;
    logic global_rst_n;

    // Inputs
    logic [DATA_WIDTH-1:0] data_in;
    
    // PH Interface
    logic ph_rst_n, ph_wr_en, ph_rd_en;
    logic [DATA_WIDTH-1:0] ph_data_out;
    logic ph_full, ph_empty;
    logic [INFO_SIGNALS-1:0] ph_credit_limit;
    
    // PD Interface
    logic pd_rst_n, pd_wr_en, pd_rd_en;
    logic [DATA_WIDTH-1:0] pd_data_out;
    logic pd_full, pd_empty;
    logic [INFO_SIGNALS-1:0] pd_credit_limit;
    
    // NPH Interface
    logic nph_rst_n, nph_wr_en, nph_rd_en;
    logic [DATA_WIDTH-1:0] nph_data_out;
    logic nph_full, nph_empty;
    logic [INFO_SIGNALS-1:0] nph_credit_limit;
    
    // NPD Interface
    logic npd_rst_n, npd_wr_en, npd_rd_en;
    logic [DATA_WIDTH-1:0] npd_data_out;
    logic npd_full, npd_empty;
    logic [INFO_SIGNALS-1:0] npd_credit_limit;
    
    // CH Interface
    logic ch_rst_n, ch_wr_en, ch_rd_en;
    logic [DATA_WIDTH-1:0] ch_data_out;
    logic ch_full, ch_empty;
    logic [INFO_SIGNALS-1:0] ch_credit_limit;
    
    // CD Interface
    logic cd_rst_n, cd_wr_en, cd_rd_en;
    logic [DATA_WIDTH-1:0] cd_data_out;
    logic cd_full, cd_empty;
    logic [INFO_SIGNALS-1:0] cd_credit_limit;

    // Instantiate DUT
    RX_element_VC0 #(
        .INFO_SIGNALS(INFO_SIGNALS),
        .BYTES(BYTES),
        .FIFO_DEPTH(FIFO_DEPTH),
        .DW(DW),
        .DATA_WIDTH(DATA_WIDTH)
    ) dut (
        .data_in(data_in),
        .clk(clk),
        .ph_rst_n(ph_rst_n),
        .ph_wr_en(ph_wr_en),
        .ph_rd_en(ph_rd_en),
        .ph_data_out(ph_data_out),
        .ph_full(ph_full),
        .ph_empty(ph_empty),
        .ph_credit_limit(ph_credit_limit),
        .pd_rst_n(pd_rst_n),
        .pd_wr_en(pd_wr_en),
        .pd_rd_en(pd_rd_en),
        .pd_data_out(pd_data_out),
        .pd_full(pd_full),
        .pd_empty(pd_empty),
        .pd_credit_limit(pd_credit_limit),
        .nph_rst_n(nph_rst_n),
        .nph_wr_en(nph_wr_en),
        .nph_rd_en(nph_rd_en),
        .nph_data_out(nph_data_out),
        .nph_full(nph_full),
        .nph_empty(nph_empty),
        .nph_credit_limit(nph_credit_limit),
        .npd_rst_n(npd_rst_n),
        .npd_wr_en(npd_wr_en),
        .npd_rd_en(npd_rd_en),
        .npd_data_out(npd_data_out),
        .npd_full(npd_full),
        .npd_empty(npd_empty),
        .npd_credit_limit(npd_credit_limit),
        .ch_rst_n(ch_rst_n),
        .ch_wr_en(ch_wr_en),
        .ch_rd_en(ch_rd_en),
        .ch_data_out(ch_data_out),
        .ch_full(ch_full),
        .ch_empty(ch_empty),
        .ch_credit_limit(ch_credit_limit),
        .cd_rst_n(cd_rst_n),
        .cd_wr_en(cd_wr_en),
        .cd_rd_en(cd_rd_en),
        .cd_data_out(cd_data_out),
        .cd_full(cd_full),
        .cd_empty(cd_empty),
        .cd_credit_limit(cd_credit_limit)
    );

    // Clock Generation (100MHz)
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Reset Generation
    initial begin
        global_rst_n = 0;
        ph_rst_n = 0;
        pd_rst_n = 0;
        nph_rst_n = 0;
        npd_rst_n = 0;
        ch_rst_n = 0;
        cd_rst_n = 0;
        
        data_in = 0;
        ph_wr_en = 0; pd_wr_en = 0; nph_wr_en = 0; 
        npd_wr_en = 0; ch_wr_en = 0; cd_wr_en = 0;
        ph_rd_en = 0; pd_rd_en = 0; nph_rd_en = 0;
        npd_rd_en = 0; ch_rd_en = 0; cd_rd_en = 0;
        
        #100;
        global_rst_n = 1;
        ph_rst_n = 1;
        pd_rst_n = 1;
        nph_rst_n = 1;
        npd_rst_n = 1;
        ch_rst_n = 1;
        cd_rst_n = 1;
        #20;

        ph_wr_en = 1; pd_wr_en = 1; nph_wr_en = 1; 
        npd_wr_en = 1; ch_wr_en = 1; cd_wr_en = 1;

        //posted header
        repeat(70) begin  
            data_in = 8'b00110000;
            @(posedge clk);
        end
        //posted data with header
        repeat(70) begin
            data_in = 8'b01000000;
            @(posedge clk);
        end
        //non-posted header
        repeat(70) begin
            data_in =8'b00000101;
            @(posedge clk);
        end
        //completion header
        repeat(70) begin
            data_in =  8'b00001010;
            @(posedge clk);
        end
        //completion data
        repeat(70) begin
            data_in =  8'b01001010;
            @(posedge clk);
        end
        ph_wr_en = 0; pd_wr_en = 0; nph_wr_en = 0; 
        npd_wr_en = 0; ch_wr_en = 0; cd_wr_en = 0;
        repeat(10) @(posedge clk);
        
        repeat(100) begin
            ph_rd_en=1;
            pd_rd_en=1;
            nph_rd_en=1;
            npd_rd_en=1;
            ch_rd_en=1;
            cd_rd_en=1;
            @(posedge clk);
        end
        $stop;
    end
       /* run_tests();
        
        #100;
        $display("All tests completed");
        $finish;
    end

    task run_tests();
        begin
            $display("=== Test 1: Basic Packet Routing ===");
            test_basic_routing();
            
            $display("=== Test 2: Buffer Full Conditions ===");
            test_buffer_full();
            
            $display("=== Test 3: Error Case Handling ===");
            test_error_cases();
            
            $display("=== Test 4: Credit Limit Verification ===");
            test_credit_limits();
            
            $display("=== Test 5: Mixed Traffic ===");
            test_mixed_traffic();
        end
    endtask

    task test_basic_routing();
        begin
            // Test Posted Header
            send_packet(8'b010_00000, "PH");
            verify_buffer_write(ph_empty, "PH");
            
            // Test Posted Data
            send_packet(8'b010_00100, "PD");
            verify_buffer_write(pd_empty, "PD");
            
            // Test Non-Posted Header
            send_packet(8'b000_00000, "NPH");
            verify_buffer_write(nph_empty, "NPH");
            
            // Test Completion Header
            send_packet(8'b000_01010, "CH");
            verify_buffer_write(ch_empty, "CH");
            
            // Test Completion Data
            send_packet(8'b010_01010, "CD");
            verify_buffer_write(cd_empty, "CD");
        end
    endtask

    task send_packet(input [7:0] pkt_type, input string name);
        begin
            data_in = {pkt_type, {(DATA_WIDTH-8){1'b0}}};
            $display("Sending %s packet: %h", name, pkt_type);
            #10;
        end
    endtask

    task verify_buffer_write(input empty_flag, input string name);
        begin
            if (!empty_flag)
                $display("PASS: %s buffer received packet", name);
            else
                $error("FAIL: %s buffer did not receive packet", name);
        end
    endtask

    task test_buffer_full();
        begin
            // Fill PH buffer
            $display("Filling PH buffer...");
            repeat(FIFO_DEPTH) begin
                data_in = {8'b010_00000, {(DATA_WIDTH-8){1'b0}}};
                #10;
            end
            
            if (ph_full)
                $display("PASS: PH buffer full detected");
            else
                $error("FAIL: PH buffer full not detected");
                
            // Try to overflow
            data_in = {8'b010_00000, {(DATA_WIDTH-8){1'b0}}};
            #10;
            
            if (ph_full)
                $display("PASS: PH buffer overflow prevented");
            else
                $error("FAIL: PH buffer overflow occurred");
        end
    endtask

    task test_error_cases();
        begin
            // Send invalid packet type
            data_in = {8'b111_11111, {(DATA_WIDTH-8){1'b0}}};
            #10;
            
            // Check error flag
            if (dut.error_flag)
                $display("PASS: Error flag set for invalid packet");
            else
                $error("FAIL: Error flag not set for invalid packet");
        end
    endtask

    task test_credit_limits();
        begin
            // Verify initial credits
            if (ph_credit_limit == FIFO_DEPTH &&
                pd_credit_limit == FIFO_DEPTH &&
                nph_credit_limit == FIFO_DEPTH &&
                npd_credit_limit == FIFO_DEPTH &&
                ch_credit_limit == FIFO_DEPTH &&
                cd_credit_limit == FIFO_DEPTH)
                $display("PASS: Initial credit limits correct");
            else
                $error("FAIL: Initial credit limits incorrect");
                
            // Read from PH buffer to consume credits
            ph_rd_en = 1;
            #10;
            ph_rd_en = 0;
            
            // Verify credit update
            if (ph_credit_limit == FIFO_DEPTH-1)
                $display("PASS: PH credit limit updated correctly");
            else
                $error("FAIL: PH credit limit not updated correctly");
        end
    endtask

    task test_mixed_traffic();
        begin
            // Send mixed packet types
            fork
                begin // PH packets
                    repeat(10) begin
                        data_in = {8'b010_00000, {(DATA_WIDTH-8){1'b0}}};
                        #20;
                    end
                end
                begin // NPH packets
                    repeat(10) begin
                        data_in = {8'b000_00000, {(DATA_WIDTH-8){1'b0}}};
                        #30;
                    end
                end
                begin // CH packets
                    repeat(10) begin
                        data_in = {8'b000_01010, {(DATA_WIDTH-8){1'b0}}};
                        #40;
                    end
                end
            join
            
            // Verify all buffers received data
            if (!ph_empty && !nph_empty && !ch_empty)
                $display("PASS: Mixed traffic handled correctly");
            else
                $error("FAIL: Mixed traffic handling issue");
        end
    endtask

    // Monitor
    always @(posedge clk) begin
        $display("[%0t] PH: %s/%s (cred: %0d) | NPH: %s/%s (cred: %0d) | CH: %s/%s (cred: %0d)",
            $time,
            ph_full ? "FULL" : "    ", ph_empty ? "EMPTY" : "     ", ph_credit_limit,
            nph_full ? "FULL" : "    ", nph_empty ? "EMPTY" : "     ", nph_credit_limit,
            ch_full ? "FULL" : "    ", ch_empty ? "EMPTY" : "     ", ch_credit_limit);
    end*/

endmodule