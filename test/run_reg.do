# 1. CLEANUP
quit -sim

# 2. COMPILE
vcom RegisterFile.vhd
vcom RegisterFile_tb.vhd

# 3. LOAD
vsim RegisterFile_tb

# 4. ADD INTERNAL SIGNALS
# This is crucial: We want to see the array of registers inside!
add wave /RegisterFile_tb/uut/registers

# 5. ADD STANDARD SIGNALS
add wave *

# 6. RUN
run 200 ns