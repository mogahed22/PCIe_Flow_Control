vlib work
vlog posted_hdr&data_buffers.sv  posted_hdr&data_buffers_tb.sv 
vsim -voptargs=+acc work.tb_PH_receiver_buffer
add wave *
add wave -position end  sim:/tb_PH_receiver_buffer/dut/data_mem
add wave -position end  sim:/tb_PH_receiver_buffer/dut/hdr_mem

run -all
#quit -sim