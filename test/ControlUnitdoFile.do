vsim work.ContolUnit
add wave * 
force -freeze sim:/controlunit/OpCode 00000 0
force -freeze sim:/controlunit/reset 0 0
run 50