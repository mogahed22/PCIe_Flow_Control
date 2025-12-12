vlib work
vlog credits_limit_controller.sv tb.sv
vsim -voptargs=+acc work.credit_limit_controller_tb
add wave *
add wave -position end  sim:/credit_limit_controller_tb/dut/counter

run -all
#quit -sim