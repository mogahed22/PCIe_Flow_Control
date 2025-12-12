vlib work
vlog PH_receiver_buffer.v PH_receiver_buffer_tb.sv 
vsim -voptargs=+acc work.tb_PH_receiver_buffer
add wave *
run -all
#quit -sim