vlib work
vlog PH_receiver_buffer.v PD_receiver_buffer.sv NPH_receiver_buffer.sv NPD_receiver_buffer.sv CH_receiver_buffer.sv CD_receiver_buffer.sv RX_main.v RX_main_tb.sv
vsim -voptargs=+acc work.tb_RX_element_VC0
add wave *
add wave -position end  sim:/tb_RX_element_VC0/dut/posted_header_buffer/mem
add wave -position end  sim:/tb_RX_element_VC0/dut/posted_data_buffer/mem
add wave -position end  sim:/tb_RX_element_VC0/dut/posted_header_buffer/data_out
add wave -position end  sim:/tb_RX_element_VC0/dut/completion_data_buffer/mem
add wave -position end  sim:/tb_RX_element_VC0/dut/completion_data_buffer/data_in
add wave -position end  sim:/tb_RX_element_VC0/dut/cd_data_in
add wave -position end  sim:/tb_RX_element_VC0/dut/ph_data_in
add wave -position end  sim:/tb_RX_element_VC0/dut/pd_data_in
add wave -position end  sim:/tb_RX_element_VC0/dut/nph_data_in
add wave -position end  sim:/tb_RX_element_VC0/dut/npd_data_in
add wave -position end  sim:/tb_RX_element_VC0/dut/ch_data_in

run -all
#quit -sim