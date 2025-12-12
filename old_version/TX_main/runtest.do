vlib work
vlog  transaction_pending_buffer.v FC_gating_logic.v TX_main.v TX_main.sv
vsim -voptargs=+acc work.TX_elements_VC0_tb
add wave *
add wave -position end  sim:/TX_elements_VC0_tb/uut/send_signal
add wave -position end  sim:/TX_elements_VC0_tb/uut/ptlp
add wave -position end  sim:/TX_elements_VC0_tb/uut/FCgl/type_of_packet
add wave -position end  sim:/TX_elements_VC0_tb/uut/FCgl/CD_credit_consumed
add wave -position end  sim:/TX_elements_VC0_tb/uut/FCgl/CH_credit_consumed
add wave -position end  sim:/TX_elements_VC0_tb/uut/FCgl/NPD_credit_consumed
add wave -position end  sim:/TX_elements_VC0_tb/uut/FCgl/NPH_credit_consumed
add wave -position end  sim:/TX_elements_VC0_tb/uut/FCgl/PD_credit_consumed
add wave -position end  sim:/TX_elements_VC0_tb/uut/FCgl/PH_credit_consumed
add wave -position end  sim:/TX_elements_VC0_tb/uut/tpb/cd_packets_counter
add wave -position end  sim:/TX_elements_VC0_tb/uut/tpb/ch_packets_counter
add wave -position end  sim:/TX_elements_VC0_tb/uut/tpb/npd_packets_counter
add wave -position end  sim:/TX_elements_VC0_tb/uut/tpb/nph_packets_counter
add wave -position end  sim:/TX_elements_VC0_tb/uut/tpb/pd_packets_counter
add wave -position end  sim:/TX_elements_VC0_tb/uut/tpb/ph_packets_counter
run -all
#quit -sim