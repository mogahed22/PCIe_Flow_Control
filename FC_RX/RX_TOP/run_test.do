vlib work
vlog compeletion_hdr&data_buffers.sv nonposted_hdr&data_buffers.sv posted_hdr&data_buffers.sv RX_main.sv RX_main_tb.sv 
vsim -voptargs=+acc work.tb_RX_element_VC0
add wave *
add wave -position end  sim:/tb_RX_element_VC0/dut/ch_data_in
add wave -position end  sim:/tb_RX_element_VC0/dut/posted_header_data_buffer/hdr_mem
add wave -position end  sim:/tb_RX_element_VC0/dut/posted_header_data_buffer/data_mem
add wave -position end  sim:/tb_RX_element_VC0/dut/ph_data_in
add wave -position end  sim:/tb_RX_element_VC0/dut/cd_data_in
add wave -position end  sim:/tb_RX_element_VC0/dut/npd_data_in
add wave -position end  sim:/tb_RX_element_VC0/dut/nph_data_in
add wave -position end  sim:/tb_RX_element_VC0/dut/pd_data_in
add wave -position end  sim:/tb_RX_element_VC0/dut/Non_posted_header_data_buffer/hdr_mem
add wave -position end  sim:/tb_RX_element_VC0/dut/Non_posted_header_data_buffer/data_mem
add wave -position end  sim:/tb_RX_element_VC0/dut/completion_header_data_buffer/data_mem
add wave -position end  sim:/tb_RX_element_VC0/dut/completion_header_data_buffer/hdr_mem
add wave -position end  sim:/tb_RX_element_VC0/dut/posted_header_data_buffer/hdr_credit_received
add wave -position end  sim:/tb_RX_element_VC0/dut/posted_header_data_buffer/hdr_full
add wave -position end  sim:/tb_RX_element_VC0/dut/posted_header_data_buffer/hdr_wr_en
add wave -position end  sim:/tb_RX_element_VC0/dut/posted_header_data_buffer/running_time
add wave -position end  sim:/tb_RX_element_VC0/dut/posted_header_data_buffer/data_data_in
add wave -position end  sim:/tb_RX_element_VC0/dut/posted_header_data_buffer/hdr_data_in
add wave -position end  sim:/tb_RX_element_VC0/dut/posted_header_data_buffer/hdr_wr_ptr
add wave -position end  sim:/tb_RX_element_VC0/dut/completion_header_data_buffer/data_wr_en
add wave -position end  sim:/tb_RX_element_VC0/dut/completion_header_data_buffer/data_wr_ptr
run -all
#quit -sim