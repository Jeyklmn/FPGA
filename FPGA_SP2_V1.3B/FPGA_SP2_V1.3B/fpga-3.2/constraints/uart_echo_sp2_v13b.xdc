# HelloFPGA Smart ZYNQ SP2 V1.3B. Schematic PDF pages 7, 8, 9, 11 and 12.
# This file is for the uart_echo top module.
set_property -dict {PACKAGE_PIN M19 IOSTANDARD LVCMOS33} [get_ports clk_50m]
create_clock -name clk_50m -period 20.000 [get_ports clk_50m]

set_property -dict {PACKAGE_PIN M17 IOSTANDARD LVCMOS33} [get_ports uart_rx]
set_property -dict {PACKAGE_PIN L17 IOSTANDARD LVCMOS33} [get_ports uart_tx]
