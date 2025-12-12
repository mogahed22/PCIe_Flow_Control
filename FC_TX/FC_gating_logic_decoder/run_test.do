vlib work
vlog FC_gating_logic_decoders.sv tb.sv
vsim -voptargs=+acc work.fc_gating_logic_decoders_tb
add wave *
run -all
#quit -sim