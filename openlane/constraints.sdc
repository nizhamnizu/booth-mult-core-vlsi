# =============================================================================
# OpenLane / LibreLane Timing Constraints (SDC) — SkyWater 130nm (sky130A)
# Module : booth_mult_core
# Author : Nizham Faris Hasbillah | NIM: 101032400142 | Dosen: [HBQ]
# =============================================================================

set clock_port clk
create_clock [get_ports $clock_port] -name $clock_port -period 10.0

set_clock_uncertainty 0.25 [get_clocks $clock_port]
set_input_delay  2.0 -clock [get_clocks $clock_port] [all_inputs]
set_input_delay  0.0 -clock [get_clocks $clock_port] [get_ports $clock_port]
set_output_delay 2.0 -clock [get_clocks $clock_port] [all_outputs]
set_driving_cell -lib_cell sky130_fd_sc_hd__inv_2 [all_inputs]
set_load 0.033442 [all_outputs]
