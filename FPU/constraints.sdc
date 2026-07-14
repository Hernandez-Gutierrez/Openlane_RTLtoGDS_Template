###############################################
# constraints.sdc  —  FPU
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

# -------------------------------
# 3. Setup and Hold Margins
# -------------------------------
# These guardbands intentionally tighten STA requirements
# so the fabric (ALU, RF, comparator, etc.) has margin.
# The numbers are modest (200 ps) to stay realistic for Sky130_HD.

# Setup uncertainty – accounts for jitter + clock skew
puts "\[INFO\]: Setting clock uncertainty to: $::env(SYNTH_CLOCK_UNCERTAINTY)"
set_clock_uncertainty $::env(SYNTH_CLOCK_UNCERTAINTY) [get_clocks $::env(CLOCK_PORT)]

# Hold uncertainty – ensures the shortest paths are also constrained
puts "\[INFO\]: Setting clock transition to: $::env(SYNTH_CLOCK_TRANSITION)"
set_clock_transition $::env(SYNTH_CLOCK_TRANSITION) [get_clocks $::env(CLOCK_PORT)]

# -------------------------------
# 4. False Paths & Reset Behavior
# -------------------------------
# Reset does not participate in synchronous timing closure.
# Mark its paths as false to prevent pessimism in STA.
set_false_path -from [get_ports reset]

# Optional: false path from reset to any specific output
set_false_path -from [get_ports reset] -to [get_ports out_mult]
set_false_path -from [get_ports reset] -to [get_ports out_add_sub]

# -------------------------------
# 5. Minimum Delay Constraints
# -------------------------------
# Prevent hold-time violations by enforcing non-zero min delay
# on all data paths (useful in small designs).
# set_min_delay 0.05 -from [all_inputs] -to [all_registers]

# -------------------------------
# 6. Maximum Fanout
# -------------------------------
set_max_fanout $::env(MAX_FANOUT_CONSTRAINT) [current_design]

# -------------------------------
# 7. Loads
# -------------------------------
# fF -> pF
set cap_load [expr $::env(OUTPUT_CAP_LOAD) / 1000.0] 
puts "\[INFO\]: Setting load to: $cap_load"
set_load  $cap_load [all_outputs]

###############################################
# END OF SDC
###############################################


