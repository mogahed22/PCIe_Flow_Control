vlib work
vlog buffer.sv testbench.sv
vsim -voptargs=+acc work.tb_fifo_tlp_buffer
add wave *
add wave -position end  sim:/tb_fifo_tlp_buffer/dut/write_enable
add wave -position end  sim:/tb_fifo_tlp_buffer/dut/fifo_mem
add wave -position end  sim:/tb_fifo_tlp_buffer/dut/output_phase
add wave -position end  sim:/tb_fifo_tlp_buffer/dut/read_phase
add wave -position end  sim:/tb_fifo_tlp_buffer/dut/type_of_packet
add wave -position end  sim:/tb_fifo_tlp_buffer/dut/write_ptr
add wave -position end  sim:/tb_fifo_tlp_buffer/dut/fifo_count

run -all
#quit -sim