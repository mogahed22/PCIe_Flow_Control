vlib work
vlog FC_gating_logic.sv tb.sv
vsim -voptargs=+acc work.tb_fc_gating_logic
add wave *
run -all
#quit -sim