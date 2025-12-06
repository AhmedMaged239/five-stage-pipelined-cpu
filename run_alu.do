# 1. CLEANUP: Quit any running simulation
quit -sim

# 2. COMPILE DESIGN FILES
# (Change these names to match your .vhd files)
vcom ALU.vhd
vcom ALU_tb.vhd

# 3. LOAD SIMULATION
# IMPORTANT: 'ALU_tb' must match the ENTITY name inside your testbench file!
vsim ALU_tb

# 4. ADD INTERNAL SIGNALS (The "X-Ray" Section)
# Use this format: /Testbench_Entity/Instance_Name/Signal_Name
add wave /ALU_tb/uut/result_temp

# 5. ADD ALL STANDARD SIGNALS (Inputs & Outputs)
add wave *

# 6. RUN SIMULATION
run 200 ns