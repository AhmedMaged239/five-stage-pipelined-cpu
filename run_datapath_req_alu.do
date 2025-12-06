# 1. CLEANUP
quit -sim

# 2. COMPILE (Order matters!)
vcom ALU.vhd
vcom RegisterFile.vhd
vcom Datapath_Reg_Alu.vhd
vcom Datapath_Reg_Alu_tb.vhd

# 3. LOAD SIMULATION
vsim Datapath_Reg_Alu_tb

# 4. ADD INTERNAL SIGNALS (The "X-Ray" Section)
# Show the intermediate wires connecting RegFile to ALU
add wave -group "Internal Wires" /Datapath_Reg_Alu_tb/uut/data_a_wire
add wave -group "Internal Wires" /Datapath_Reg_Alu_tb/uut/data_b_wire

# Show the Registers inside the Register File!
# Logic: /TB_Name/UUT_Name/RegFile_Instance_Name/Signal_Name
add wave -group "Registers" /Datapath_Reg_Alu_tb/uut/RegFile_Inst/registers

# 5. ADD STANDARD SIGNALS
add wave *

# 6. RUN
run 200 ns