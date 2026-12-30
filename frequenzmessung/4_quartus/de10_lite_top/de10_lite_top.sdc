# ---------------------------------------------------
# Project : first_example
# ---------------------------------------------------
# File    : de10_lite_top.sdc
# Author  : michael.pichler@fhnw.ch
# Date    : 2025.09.23
# Content : Timing constraints
# ---------------------------------------------------

# ---------------------------------------------------
# Create Clock
# ---------------------------------------------------
create_clock -period 20 -name clk [get_ports {clk_50}]

#derive_pll_clocks
#derive_clock_uncertainty


# ---------------------------------------------------
# Set Input Delay
# ---------------------------------------------------
set_false_path -from sw[*]


# ---------------------------------------------------
# Set Output Delay
# ---------------------------------------------------
set_false_path -to hex*[*]
