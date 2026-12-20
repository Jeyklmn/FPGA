# ===== Clock =====
set_property PACKAGE_PIN M19 [get_ports clk50]
set_property IOSTANDARD LVCMOS33 [get_ports clk50]

# ===== LEDs =====
set_property PACKAGE_PIN P20 [get_ports led1]
set_property PACKAGE_PIN P21 [get_ports led2]
set_property IOSTANDARD LVCMOS33 [get_ports {led1 led2}]