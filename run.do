vlib work
vlog RX.v TX.v REG.v baud_generator.v TOP_tb.v TOP.v
vsim -voptargs=+acc work.tb_TOP
add wave *
add wave -position insertpoint sim:/tb_TOP/*
add wave -position end  sim:/tb_TOP/dut/d1/current_state
add wave -position end  sim:/tb_TOP/dut/d1/next_state
add wave -position end  sim:/tb_TOP/dut/d1/bit_count
add wave -position end  sim:/tb_TOP/dut/d1/tick_count
run -all
