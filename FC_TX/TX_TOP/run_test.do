vlib work
vlog buffer.sv credits_limit_controller.sv FC_gating_logic.sv FC_gating_logic_decoders.sv TOP.sv TOP_tb.sv 
vsim -voptargs=+acc work.TOP_tb
add wave *
add wave -position end  sim:/TOP_tb/dut/credit_limit_controller_dut/exit_fc_init1
add wave -position end  sim:/TOP_tb/dut/fc_gating_logic_dut/send_ptlp
add wave -position end  sim:/TOP_tb/dut/fifo_dut/fifo_mem
add wave -position end  sim:/TOP_tb/dut/fifo_dut/fifo_data_in
add wave -position end  sim:/TOP_tb/dut/fifo_dut/write_enable
add wave -position end  sim:/TOP_tb/dut/fifo_dut/write_ptr
add wave -position end  sim:/TOP_tb/dut/fifo_dut/fifo_full
add wave -position end  sim:/TOP_tb/dut/credit_limit_controller_dut/counter
add wave -position end  sim:/TOP_tb/dut/fc_gating_logic_dut/ph_credit_consumed
add wave -position end  sim:/TOP_tb/dut/fc_gating_logic_dut/ph_credit_limit
add wave -position end  sim:/TOP_tb/dut/fc_gating_logic_dut/ph_ptlp_required_credits
add wave -position end  sim:/TOP_tb/dut/fc_gating_logic_decoders_dut/ph_credit_consumed
add wave -position end  sim:/TOP_tb/dut/fc_gating_logic_decoders_dut/ph_ptlp_required_credits
add wave -position end  sim:/TOP_tb/dut/fc_gating_logic_decoders_dut/type_of_ptlp_out
add wave -position end  sim:/TOP_tb/dut/fc_gating_logic_decoders_dut/type_of_ptlp
add wave -position end  sim:/TOP_tb/dut/fifo_dut/temp
add wave -position end  sim:/TOP_tb/dut/fifo_dut/type_of_packet
add wave -position end  sim:/TOP_tb/dut/fc_gating_logic_dut/ph_send_ptlp
add wave -position end  sim:/TOP_tb/dut/fc_gating_logic_dut/nph_send_ptlp
add wave -position end  sim:/TOP_tb/dut/fc_gating_logic_dut/ch_send_ptlp
add wave -position end  sim:/TOP_tb/dut/fc_gating_logic_dut/cd_send_ptlp
add wave -position end  sim:/TOP_tb/dut/fc_gating_logic_dut/pd_send_ptlp
add wave -position end  sim:/TOP_tb/dut/fc_gating_logic_dut/npd_send_ptlp
run -all
#quit -sim