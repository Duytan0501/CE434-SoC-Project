# ####################################################################

#  Created by Genus(TM) Synthesis Solution 21.10-p002_1 on Wed Dec 09 13:30:29 +07 2026

# ####################################################################

set sdc_version 2.0

set_units -capacitance 1000fF
set_units -time 1000ps

# Set the current design
current_design top

create_clock -name "clk" -period 20.0 -waveform {0.0 10.0} [get_ports clk]
set_clock_transition 0.08 [get_clocks clk]
set_load -pin_load 0.05 [get_ports uart_tx]
set_load -pin_load 0.05 [get_ports {gpio_out[7]}]
set_load -pin_load 0.05 [get_ports {gpio_out[6]}]
set_load -pin_load 0.05 [get_ports {gpio_out[5]}]
set_load -pin_load 0.05 [get_ports {gpio_out[4]}]
set_load -pin_load 0.05 [get_ports {gpio_out[3]}]
set_load -pin_load 0.05 [get_ports {gpio_out[2]}]
set_load -pin_load 0.05 [get_ports {gpio_out[1]}]
set_load -pin_load 0.05 [get_ports {gpio_out[0]}]
set_load -pin_load 0.05 [get_ports {gpio_oe[7]}]
set_load -pin_load 0.05 [get_ports {gpio_oe[6]}]
set_load -pin_load 0.05 [get_ports {gpio_oe[5]}]
set_load -pin_load 0.05 [get_ports {gpio_oe[4]}]
set_load -pin_load 0.05 [get_ports {gpio_oe[3]}]
set_load -pin_load 0.05 [get_ports {gpio_oe[2]}]
set_load -pin_load 0.05 [get_ports {gpio_oe[1]}]
set_load -pin_load 0.05 [get_ports {gpio_oe[0]}]
set_false_path -from [list \
  [get_ports uart_rx]  \
  [get_ports {gpio_in[0]}]  \
  [get_ports {gpio_in[1]}]  \
  [get_ports {gpio_in[2]}]  \
  [get_ports {gpio_in[3]}]  \
  [get_ports {gpio_in[4]}]  \
  [get_ports {gpio_in[5]}]  \
  [get_ports {gpio_in[6]}]  \
  [get_ports {gpio_in[7]}] ]
set_false_path -to [get_ports uart_tx]
set_clock_gating_check -setup 0.0 
set_input_delay -clock [get_clocks clk] -add_delay -max 2.0 [get_ports reset]
set_input_delay -clock [get_clocks clk] -add_delay -min 0.3 [get_ports reset]
set_output_delay -clock [get_clocks clk] -add_delay -max 2.0 [get_ports {gpio_out[7]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 2.0 [get_ports {gpio_out[6]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 2.0 [get_ports {gpio_out[5]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 2.0 [get_ports {gpio_out[4]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 2.0 [get_ports {gpio_out[3]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 2.0 [get_ports {gpio_out[2]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 2.0 [get_ports {gpio_out[1]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 2.0 [get_ports {gpio_out[0]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 2.0 [get_ports {gpio_oe[7]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 2.0 [get_ports {gpio_oe[6]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 2.0 [get_ports {gpio_oe[5]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 2.0 [get_ports {gpio_oe[4]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 2.0 [get_ports {gpio_oe[3]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 2.0 [get_ports {gpio_oe[2]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 2.0 [get_ports {gpio_oe[1]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 2.0 [get_ports {gpio_oe[0]}]
set_output_delay -clock [get_clocks clk] -add_delay -min 0.0 [get_ports {gpio_out[7]}]
set_output_delay -clock [get_clocks clk] -add_delay -min 0.0 [get_ports {gpio_out[6]}]
set_output_delay -clock [get_clocks clk] -add_delay -min 0.0 [get_ports {gpio_out[5]}]
set_output_delay -clock [get_clocks clk] -add_delay -min 0.0 [get_ports {gpio_out[4]}]
set_output_delay -clock [get_clocks clk] -add_delay -min 0.0 [get_ports {gpio_out[3]}]
set_output_delay -clock [get_clocks clk] -add_delay -min 0.0 [get_ports {gpio_out[2]}]
set_output_delay -clock [get_clocks clk] -add_delay -min 0.0 [get_ports {gpio_out[1]}]
set_output_delay -clock [get_clocks clk] -add_delay -min 0.0 [get_ports {gpio_out[0]}]
set_output_delay -clock [get_clocks clk] -add_delay -min 0.0 [get_ports {gpio_oe[7]}]
set_output_delay -clock [get_clocks clk] -add_delay -min 0.0 [get_ports {gpio_oe[6]}]
set_output_delay -clock [get_clocks clk] -add_delay -min 0.0 [get_ports {gpio_oe[5]}]
set_output_delay -clock [get_clocks clk] -add_delay -min 0.0 [get_ports {gpio_oe[4]}]
set_output_delay -clock [get_clocks clk] -add_delay -min 0.0 [get_ports {gpio_oe[3]}]
set_output_delay -clock [get_clocks clk] -add_delay -min 0.0 [get_ports {gpio_oe[2]}]
set_output_delay -clock [get_clocks clk] -add_delay -min 0.0 [get_ports {gpio_oe[1]}]
set_output_delay -clock [get_clocks clk] -add_delay -min 0.0 [get_ports {gpio_oe[0]}]
set_input_transition 0.2 [get_ports reset]
set_input_transition 0.2 [get_ports uart_rx]
set_input_transition 0.2 [get_ports {gpio_in[7]}]
set_input_transition 0.2 [get_ports {gpio_in[6]}]
set_input_transition 0.2 [get_ports {gpio_in[5]}]
set_input_transition 0.2 [get_ports {gpio_in[4]}]
set_input_transition 0.2 [get_ports {gpio_in[3]}]
set_input_transition 0.2 [get_ports {gpio_in[2]}]
set_input_transition 0.2 [get_ports {gpio_in[1]}]
set_input_transition 0.2 [get_ports {gpio_in[0]}]
set_wire_load_mode "enclosed"
set_clock_uncertainty -setup 0.15 [get_clocks clk]
set_clock_uncertainty -hold 0.08 [get_clocks clk]
