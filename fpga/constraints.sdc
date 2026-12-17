# =============================================================================
# Intel Quartus Prime Timing Constraints (SDC)
# Module : booth_mult_core
# Author : Nizham Faris Hasbillah | NIM: 101032400142 | Dosen: [HBQ]
# =============================================================================

# Primary clock: 50 MHz (20.0 ns period) — ubah jika menguji target Fmax lebih tinggi
create_clock -name clk -period 20.000 [get_ports {clk}]

# Clock uncertainty (jitter margin)
derive_clock_uncertainty

# Input / Output delay assumptions (20% of clock period)
set_input_delay  -clock clk -max 4.000 [get_ports {rst_n start a[*] b[*]}]
set_input_delay  -clock clk -min 0.500 [get_ports {rst_n start a[*] b[*]}]
set_output_delay -clock clk -max 4.000 [get_ports {product[*] valid busy}]
set_output_delay -clock clk -min 0.500 [get_ports {product[*] valid busy}]
