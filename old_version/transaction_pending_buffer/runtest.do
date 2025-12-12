vlib work
vlog  transaction_pending_buffer.v transaction_pending_buffer_tb.sv 
vsim -voptargs=+acc work.tb_transaction_pending_buffer
add wave *
add wave -position end  sim:/tb_transaction_pending_buffer/dut/mem
add wave -position end  sim:/tb_transaction_pending_buffer/dut/cd_packets_counter
add wave -position end  sim:/tb_transaction_pending_buffer/dut/ch_packets_counter
add wave -position end  sim:/tb_transaction_pending_buffer/dut/npd_packets_counter
add wave -position end  sim:/tb_transaction_pending_buffer/dut/nph_packets_counter
add wave -position end  sim:/tb_transaction_pending_buffer/dut/pd_packets_counter
add wave -position end  sim:/tb_transaction_pending_buffer/dut/ph_packets_counter
add wave -position end  sim:/tb_transaction_pending_buffer/dut/type_of_packet
add wave -position insertpoint  \
sim:/tb_transaction_pending_buffer/dut/rd_ptr \
sim:/tb_transaction_pending_buffer/dut/wr_ptr
add wave -position 5  sim:/tb_transaction_pending_buffer/dut/ack_dll_reg


run -all
#quit -sim