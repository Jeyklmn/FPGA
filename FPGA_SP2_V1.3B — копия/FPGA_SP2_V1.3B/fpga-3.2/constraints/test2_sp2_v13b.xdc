# HelloFPGA Smart ZYNQ SP2 V1.3B. Schematic PDF pages 7, 8, 9, 11 and 12.
set_property -dict {PACKAGE_PIN M19 IOSTANDARD LVCMOS33} [get_ports clk]
create_clock -name clk_50m -period 20.000 [get_ports clk]

set_property -dict {PACKAGE_PIN P20 IOSTANDARD LVCMOS33} [get_ports led]
set_property -dict {PACKAGE_PIN L17 IOSTANDARD LVCMOS33} [get_ports uart_tx]
