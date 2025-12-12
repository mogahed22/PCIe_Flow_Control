vlib work
vlog  FC_gating_logic.v FC_gating_logic_tb.sv 
vsim -voptargs=+acc work.tb_FC_gating_logic
add wave *
run -all
#quit -sim