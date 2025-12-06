# 1. CLEANUP: Quit any running simulation
quit -sim

# 2. COMPILE DESIGN FILES
# (Order matters: Components first, then Top Level, then Testbench)
vcom ALU.vhd
vcom RegisterFile.vhd
vcom ALU_Control.vhd
vcom Datapath_With_Control.vhd
vcom Datapath_With_Control_tb.vhd

# 3. LOAD SIMULATION
# IMPORTANT: 'Datapath_With_Control_tb' is the testbench entity name
# -voptargs=+acc is needed to see variables and internal signals
vsim -voptargs=+acc Datapath_With_Control_tb

# 4. ADD INTERNAL SIGNALS (The "X-Ray" Section)
# See the ALU Result and Flags
add wave /Datapath_With_Control_tb/uut/alu_result
add wave /Datapath_With_Control_tb/uut/alu_flags

# See the Instruction OpCode being tested
add wave /Datapath_With_Control_tb/uut/OpCode

# See INSIDE the Register File (The Array)
add wave /Datapath_With_Control_tb/uut/RegFile_Inst/registers

# 5. ADD ALL STANDARD SIGNALS (Inputs & Outputs)
add wave *

# 6. RUN SIMULATION
run 200 ns