vlib work
vlog compeletion_hdr&data_buffers.sv nonposted_hdr&data_buffers.sv posted_hdr&data_buffers.sv RX_main.sv RX_main_tb.sv 
vsim -voptargs=+acc work.tb_RX_element_VC0
add wave *
add wave -position end  sim:/tb_RX_element_VC0/dut/ch_data_in


run -all
#quit -sim