
# ============================================================
# FNPJ - RISC-V SoC
# Technology : GPDK45
# Clock      : 50 MHz
# Period     : 20 ns
# ============================================================

# 1. Clock definition
create_clock -name clk \
    -period 20.000 \
    -waveform {0.000 10.000} \
    [get_ports clk]

# 2. Clock uncertainty
set_clock_uncertainty -setup 0.15 [get_clocks clk]
set_clock_uncertainty -hold  0.08 [get_clocks clk]

# 3. Clock transition
set_clock_transition 0.08 [get_clocks clk]

# 4. Input transition
set_input_transition 0.20 [get_ports {reset uart_rx}]

# 5. Reset timing assumption
# External reset release is assumed to meet this timing budget.
set_input_delay -clock clk -max 2.00 [get_ports reset]
set_input_delay -clock clk -min 0.30 [get_ports reset]

# 6. UART RX asynchronous input
# Internal synchronizer paths remain timed.
set_false_path -from [get_ports uart_rx]

# 7. UART TX output load
set_load 0.05 [get_ports uart_tx]

# 8. UART TX asynchronous output
set_false_path -to [get_ports uart_tx]
