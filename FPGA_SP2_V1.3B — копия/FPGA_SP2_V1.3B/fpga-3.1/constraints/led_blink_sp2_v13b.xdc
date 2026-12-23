# HelloFPGA Smart ZYNQ SP2 V1.3B. Schematic PDF pages 7, 9, 11 and 12.
# Top module: test1. The underlying led_blink module uses the same port names.
set_property -dict {PACKAGE_PIN M19 IOSTANDARD LVCMOS33} [get_ports clk]
create_clock -name clk_50m -period 20.000 [get_ports clk]

set_property -dict {PACKAGE_PIN P20 IOSTANDARD LVCMOS33} [get_ports led]
