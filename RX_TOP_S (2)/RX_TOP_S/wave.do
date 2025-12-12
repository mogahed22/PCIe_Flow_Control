onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /DLL_RX_TOP_TB/clk
add wave -noupdate /DLL_RX_TOP_TB/schedule_ack
add wave -noupdate /DLL_RX_TOP_TB/rst
add wave -noupdate /DLL_RX_TOP_TB/req_seq_num
add wave -noupdate /DLL_RX_TOP_TB/NAK_SCHEDULED
add wave -noupdate /DLL_RX_TOP_TB/In_vld
add wave -noupdate /DLL_RX_TOP_TB/In_type
add wave -noupdate -radix unsigned /DLL_RX_TOP_TB/In_len
add wave -noupdate /DLL_RX_TOP_TB/In_end
add wave -noupdate /DLL_RX_TOP_TB/I_DLL
add wave -noupdate /DLL_RX_TOP_TB/Data_vld
add wave -noupdate /DLL_RX_TOP_TB/Data_o
add wave -noupdate /DLL_RX_TOP_TB/data_link_active
add wave -noupdate /DLL_RX_TOP_TB/Data_len
add wave -noupdate /DLL_RX_TOP_TB/Data_end
add wave -noupdate /DLL_RX_TOP_TB/CRC_CHK_vld_dllp
add wave -noupdate /DLL_RX_TOP_TB/ack_nak_time_out
add wave -noupdate -expand -group dmux -radix unsigned /DLL_RX_TOP_TB/dut/demux_inst/Dmux_o_len
add wave -noupdate -expand -group dmux /DLL_RX_TOP_TB/dut/demux_inst/Dmux_o_end
add wave -noupdate -expand -group dmux /DLL_RX_TOP_TB/dut/demux_inst/Dmux_vld_tlp
add wave -noupdate -expand -group dmux /DLL_RX_TOP_TB/dut/demux_inst/Dmux_vld_dllp
add wave -noupdate -expand -group dmux /DLL_RX_TOP_TB/dut/demux_inst/DLLP_Dmux_o
add wave -noupdate -expand -group dmux /DLL_RX_TOP_TB/dut/demux_inst/TLP_Dmux_o
add wave -noupdate -expand -group seq_chkr /DLL_RX_TOP_TB/dut/seq_checker/received_tlp_seq
add wave -noupdate -expand -group seq_chkr /DLL_RX_TOP_TB/dut/seq_checker/TLP_Dmux_o_reg
add wave -noupdate -expand -group seq_chkr /DLL_RX_TOP_TB/dut/seq_checker/NRS
add wave -noupdate -expand -group seq_chkr /DLL_RX_TOP_TB/dut/seq_checker/lat_timer_start
add wave -noupdate -expand -group seq_chkr /DLL_RX_TOP_TB/dut/seq_checker/NRS_INC
add wave -noupdate -expand -group seq_chkr /DLL_RX_TOP_TB/dut/seq_checker/schedule_ack
add wave -noupdate -expand -group seq_chkr /DLL_RX_TOP_TB/dut/seq_checker/NAK_SCHEDULED
add wave -noupdate -expand -group seq_chkr /DLL_RX_TOP_TB/dut/seq_checker/req_seq_num
add wave -noupdate -expand -group seq_chkr /DLL_RX_TOP_TB/dut/seq_checker/Data_vld
add wave -noupdate -expand -group seq_chkr /DLL_RX_TOP_TB/dut/seq_checker/Data_end
add wave -noupdate -expand -group seq_chkr /DLL_RX_TOP_TB/dut/seq_checker/Data_o
add wave -noupdate -expand -group seq_chkr -radix unsigned /DLL_RX_TOP_TB/dut/seq_checker/Data_len
add wave -noupdate -expand -group seq_chkr /DLL_RX_TOP_TB/dut/seq_checker/req_seq_num
add wave -noupdate -expand -group seq_chkr /DLL_RX_TOP_TB/dut/seq_checker/current_state
add wave -noupdate -expand -group seq_chkr /DLL_RX_TOP_TB/dut/seq_checker/curr_s
add wave -noupdate -expand -group seq_chkr /DLL_RX_TOP_TB/dut/seq_checker/LCRC_chk_vld_tlp
add wave -noupdate -expand -group seq_chkr /DLL_RX_TOP_TB/dut/seq_checker/r_ptr
add wave -noupdate -expand -group seq_chkr /DLL_RX_TOP_TB/dut/seq_checker/w_ptr
add wave -noupdate -expand -group seq_chkr -expand /DLL_RX_TOP_TB/dut/seq_checker/tlp_payload_buff
add wave -noupdate -expand -group seq_chkr /DLL_RX_TOP_TB/dut/seq_checker/receive_segs
add wave -noupdate -expand -group seq_chkr /DLL_RX_TOP_TB/dut/seq_checker/trans_segs
add wave -noupdate -expand -group lcrc /DLL_RX_TOP_TB/dut/lcrc_checker/LCRC_chk_vld_tlp
add wave -noupdate -expand -group lcrc /DLL_RX_TOP_TB/dut/lcrc_checker/generated_lcrc
add wave -noupdate -expand -group lcrc /DLL_RX_TOP_TB/dut/lcrc_checker/lcrc_received
add wave -noupdate -expand -group lcrc /DLL_RX_TOP_TB/dut/lcrc_checker/data_collected
add wave -noupdate -expand -group lcrc /DLL_RX_TOP_TB/dut/lcrc_checker/current_state
add wave -noupdate -expand -group lcrc /DLL_RX_TOP_TB/dut/lcrc_checker/clk
add wave -noupdate -expand -group NRS /DLL_RX_TOP_TB/dut/nrs_counter/next_rcv_seq
add wave -noupdate -expand -group NRS /DLL_RX_TOP_TB/dut/nrs_counter/NRS_INC
add wave -noupdate -expand -group NRS /DLL_RX_TOP_TB/dut/nrs_counter/data_link_active
add wave -noupdate -expand -group lat_timer /DLL_RX_TOP_TB/dut/latency_timer/ack_nak_time_out
add wave -noupdate -expand -group lat_timer /DLL_RX_TOP_TB/dut/latency_timer/timer_nxt
add wave -noupdate -expand -group lat_timer /DLL_RX_TOP_TB/dut/latency_timer/current_state
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {14904 ps} 0}
quietly wave cursor active 1
configure wave -namecolwidth 150
configure wave -valuecolwidth 481
configure wave -justifyvalue left
configure wave -signalnamewidth 1
configure wave -snapdistance 10
configure wave -datasetprefix 0
configure wave -rowmargin 4
configure wave -childrowmargin 2
configure wave -gridoffset 0
configure wave -gridperiod 1
configure wave -griddelta 40
configure wave -timeline 0
configure wave -timelineunits ns
update
WaveRestoreZoom {10892 ps} {29427 ps}
