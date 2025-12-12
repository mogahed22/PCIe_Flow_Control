vlib work
vlog PH_receiver_buffer.v PD_receiver_buffer.sv NPH_receiver_buffer.sv NPD_receiver_buffer.sv CH_receiver_buffer.sv CD_receiver_buffer.sv RX_main.v transaction_pending_buffer.sv FC_gating_logic.v TX_main.sv TOP.sv TOP_tb.sv 
vsim -voptargs=+acc work.tb_TOP
add wave *
run -all
#quit -sim