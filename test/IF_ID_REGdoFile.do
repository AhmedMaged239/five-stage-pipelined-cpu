vsim work.IF_ID_REG
add wave *
force -freeze sim:/if_id_reg/clk 1 0, 0 {50 ps} -r 100
force -freeze sim:/if_id_reg/Instruction_in x"ffff1213" 0
force -freeze sim:/if_id_reg/PCUpdated_in x"54565123" 0
force -freeze sim:/if_id_reg/IF_ID_Write 1 0
force -freeze sim:/if_id_reg/IF_Flush 0 0
run 300 ps
force -freeze sim:/if_id_reg/IF_ID_Write 0 0
run 10 ps
force -freeze sim:/if_id_reg/IF_Flush 0 0
force -freeze sim:/if_id_reg/PCUpdated_in x"88865123" 0
run 100 ps
force -freeze sim:/if_id_reg/IF_ID_Write 1 0
run 200 ps