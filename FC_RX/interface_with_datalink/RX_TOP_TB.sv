`timescale 1ns/1ps

module DLL_RX_TOP_TB();


`define demux dut.demux_inst 
`define seq_chkr dut.seq_checker
    reg clk;
    reg rst;
    reg data_link_active;
    
    // Input interface
    reg [127:0] I_DLL;
    reg In_vld;
    reg [5:0] In_len;
    reg In_end;
    reg In_type;
    
    // Output interface to Transaction Layer
    wire [127:0] Data_o;
    wire Data_vld;
    wire Data_end;
    wire [5:0] Data_len;
    
    // Sequence number interface
    wire [11:0] req_seq_num;
    wire schedule_ack;
    wire NAK_SCHEDULED;
    
    // CRC status outputs
    wire CRC_CHK_vld_dllp;
    wire ack_nak_time_out;
    
    // Instantiate the DUT
    DLL_RX_TOP dut (
        // Global signals
        .clk(clk),
        .rst(rst),
        .data_link_active(data_link_active),
        
        // Input interface
        .I_DLL(I_DLL),
        .In_vld(In_vld),
        .In_len(In_len),
        .In_end(In_end),
        .In_type(In_type),
        
        // Output interface to Transaction Layer
        .Data_o(Data_o),
        .Data_vld(Data_vld),
        .Data_end(Data_end),
        .Data_len(Data_len),
        
        // Sequence number interface
        .req_seq_num(req_seq_num),
        .schedule_ack(schedule_ack),
        .NAK_SCHEDULED(NAK_SCHEDULED),
        
        // CRC status outputs
        .CRC_CHK_vld_dllp(CRC_CHK_vld_dllp),
        .ack_nak_time_out(ack_nak_time_out)
    );
    

    always #0.5  clk = ~clk ;
    

    integer crr_cnt , err_cnt ; 


    task initialize ; 
       data_link_active = 1; 
        clk = 0;    
        I_DLL = 0;
        In_vld = 0;
        In_len = 0;
        In_end = 0;
        In_type = 0; 
        crr_cnt = 0 ; 
        err_cnt = 0 ;
    endtask 

    task reset ; 
       rst = 1 ;
       #3; 
       rst = 0 ;
       #3 ; 
       rst = 1 ;

    endtask 

    task  full_tlp_route_send ; 

    input   [127:0]   trans1 ;
    input   [127:0]   trans2 ;
    input   [127:0]   trans3 ;
    input             vld ;
    input   [5:0]     _len ; 
    input              _type;
    begin 
 
     In_vld = vld ;
     I_DLL = trans1 ;
     In_len = _len ; 
     In_type = _type     ;
     #1 ; 
     I_DLL = trans2 ;
     #1 ;
     I_DLL = trans3 ;
     In_end  =1 ;
   if(`demux.Dmux_o_len == 32 && `demux.Dmux_vld_tlp && !`demux.Dmux_vld_dllp) begin 
       $display("%0t,case passed o_len is %0d, tlp vld =%0d , dllp_vld = %0d",$time,`demux.Dmux_o_len,
                `demux.Dmux_vld_tlp,`demux.Dmux_vld_dllp);
        crr_cnt++ ;
     end 
    else    begin  
       err_cnt++ ;  
          $display("%0t,case failed o_len is %0d, tlp vld =%0d , dllp_vld = %0d",$time,`demux.Dmux_o_len,
                `demux.Dmux_vld_tlp,`demux.Dmux_vld_dllp);
    end  

     #1;  
  
     In_vld = 0 ;   
     In_end  =0 ;  
     In_type = 0;

 

    end 

    endtask 

    task  short_tlp_route_send ; 

    input   [127:0]   trans1 ;
    input   [127:0]   trans2 ;
    input             vld ;
    input   [5:0]     _len ; 
    input              _type;
    begin 
 
     In_vld = vld ;
     I_DLL = trans1 ;
     In_len = _len ; 
     In_type = _type     ;
     #1 ; 
     I_DLL = trans2 ;
     In_end  =1 ;
   if(`demux.Dmux_o_len == 16 && `demux.Dmux_vld_tlp && !`demux.Dmux_vld_dllp) begin 
       $display("%0t,output correct o_len is %0d, tlp vld =%0d , dllp_vld = %0d",$time,`demux.Dmux_o_len,
                `demux.Dmux_vld_tlp,`demux.Dmux_vld_dllp);
     end 
    else    begin 
          $display("%0t,output wrong o_len is %0d, tlp vld =%0d , dllp_vld = %0d",$time,`demux.Dmux_o_len,
                `demux.Dmux_vld_tlp,`demux.Dmux_vld_dllp);
    end 
     #1; 
     In_vld = 0 ;   
     In_end  =0 ;  
     In_type = 0; 

    end 
    endtask


    initial begin
    initialize(); 
    reset() ;
   
    #5;  
    @(posedge clk) ; 
    //dut.nrs_counter.next_rcv_seq_counter = 12'h111;
    full_tlp_route_send({16'h0000,112'hEEEEEEEE},{128'h999999999},{16'hAAAA,32'h6e14bb51,80'h0},1,38 , 1); 
      
    #1;
    if (`seq_chkr.schedule_ack == 1 ) begin 
        crr_cnt ++;  
        $display("%0t,PASS packet is handeled correctly",$time);
    end 
    else begin 
         err_cnt++;  
        $display("%0t,FAIL packet is handeled wrong",$time);
    end


    short_tlp_route_send({16'h0001,112'hFFFFFFFF},{16'hAAAA,32'h16eb_141d,80'h0},1,22,1);
    #1; 
     if (`seq_chkr.schedule_ack == 1 ) begin 
        crr_cnt ++;  
        $display("%0t,PASS packet is handeled correctly",$time);
    end 
    else begin 
         err_cnt++;  
        $display("%0t,FAIL packet is handeled wrong",$time);
    end 

    if(dut.latency_timer.timer_nxt !== 0)   
      begin 
       crr_cnt++ ;   
        $display("%0t,case passed timer is = %0d",$time,dut.latency_timer.timer_nxt);
      end
    else   begin 
       err_cnt++ ;
       $display("%0t,case failed timer is = %0d",$time,dut.latency_timer.timer_nxt); 
    end
    $display("Test completed with %0d correct cases and %0d errors", crr_cnt, err_cnt);
/**/
    #10;
    $stop;
    end
    
    
endmodule