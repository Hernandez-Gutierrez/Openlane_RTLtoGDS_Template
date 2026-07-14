###############################################
# constraints.sdc  —  RISC-V Single-Cycle Core
# Target: Sky130_HD, 20 ns clock period
###############################################

# -------------------------------
# 1. Design Clocks
# -------------------------------
create_clock [get_ports $::env(CLOCK_PORT)]  -name $::env(CLOCK_PORT)  -period $::env(CLOCK_PERIOD)

# -------------------------------
# 2. Input & Output Delays
# -------------------------------
# Inputs (except clk) may arrive up to 4 ns after the clock edge.
set input_delay_value [expr $::env(CLOCK_PERIOD) * $::env(IO_PCT)]
puts "\[INFO\]: Setting input delay to: $input_delay_value"


# Outputs must be stable 4 ns before they are sampled by external logic.
set output_delay_value [expr $::env(CLOCK_PERIOD) * $::env(IO_PCT)]
puts "\[INFO\]: Setting output delay to: $output_delay_value"

# 3. Loads
# =======================================================
 set_load 0.050 [all_outputs]
# =======================================================

# -------------------------------
# 4. Setup and Hold Margins
# -------------------------------
set_clock_uncertainty -setup 0.200 [get_clocks clk]
set_clock_uncertainty -hold  0.100 [get_clocks clk]

# Hold uncertainty – ensures the shortest paths are also constrained
puts "\[INFO\]: Setting clock transition to: $::env(SYNTH_CLOCK_TRANSITION)"
set_clock_transition $::env(SYNTH_CLOCK_TRANSITION) [get_clocks $::env(CLOCK_PORT)]

# -------------------------------
# 5. False Paths & Reset Behavior
# -------------------------------
# Reset does not participate in synchronous timing closure.
# Mark its paths as false to prevent pessimism in STA.
set_false_path -from [get_ports reset]

# Optional: false path from reset to any specific output
set_false_path -from [get_ports reset] -to [get_ports WriteData]
set_false_path -from [get_ports reset] -to [get_ports DataAdr]
set_false_path -from [get_ports reset] -to [get_ports MemWrite]

# -------------------------------
# 6. Maximum Fanout
# -------------------------------
set_max_fanout $::env(MAX_FANOUT_CONSTRAINT) [current_design]

# Optional DRV cap (To enforce slew explicitly)
set_max_transition 0.500 [current_design]
# =======================================================


###############################################
# END OF SDC
###############################################


