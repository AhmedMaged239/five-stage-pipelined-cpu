-- NOTICE: only use this once you have started the simulation of the cpu instance

restart
delete wave *

-- Config
set include_control_signals 0

-- Waves
add wave -divider "General Signals"
add wave sim:/cpu/clk 

add wave -divider "Fetch Signals"
add wave sim:/cpu/pc_inc 
add wave sim:/cpu/pc_out 
add wave sim:/cpu/memory_data

add wave -divider "Decode Signals"
add wave -radix decimal /cpu/rs
add wave -radix decimal /cpu/rt

add wave -divider "Execute Signals"
add wave -radix decimal /cpu/alu_result
add wave /cpu/alu_flags

if {$include_control_signals} {
    add wave -divider "Control Unit Signals"

    add wave /cpu/IsRetINT
    add wave /cpu/ChooseZero
    add wave /cpu/CallOrINT
    add wave /cpu/AddressType
    add wave /cpu/MemoryRead
    add wave /cpu/MemoryWrite
    add wave /cpu/SPDir
    add wave /cpu/Jump
    add wave /cpu/BranchType
    add wave /cpu/FlagRestore
    add wave /cpu/INTindex
    add wave /cpu/ALUSource
    add wave /cpu/RegDst
    add wave /cpu/NeedsImmediate
    add wave /cpu/RemoveFreeze
    add wave /cpu/HltFreeze
    add wave /cpu/MemToReg
    add wave /cpu/RegWrite
    add wave /cpu/WriteOutput
    add wave /cpu/IsSwap
    add wave /cpu/SPWrite
    add wave /cpu/IsINT
    add wave /cpu/IsRet
}

-- Memory Loading
-- change the path to the appropriate path on your computer
mem load -i D:/Projects/arch-pipelined-cpu/scripts/out.mem /cpu/id_memory_inst/mem
mem load -i D:/Projects/arch-pipelined-cpu/scripts/reg.mem /cpu/registerfile_inst/registers

-- Force values
force -freeze sim:/cpu/clk 0 0, 1 {50 ps} -r 100
run