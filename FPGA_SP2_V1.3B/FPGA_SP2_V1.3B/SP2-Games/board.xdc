# HelloFPGA Smart ZYNQ SP2 V1.3, schematic sheets 8, 11 and 12.
set_property -dict {PACKAGE_PIN M19 IOSTANDARD LVCMOS33} [get_ports clk_50]
create_clock -name clk_50 -period 20.000 [get_ports clk_50]

# Names and directions are from the FPGA's point of view.
set_property -dict {PACKAGE_PIN M17 IOSTANDARD LVCMOS33} [get_ports uart_rx]
set_property -dict {PACKAGE_PIN L17 IOSTANDARD LVCMOS33} [get_ports uart_tx]

# RX only feeds the first register of the synchronizer. The second stage
# and all game logic are timed on clk_50.
set_false_path -from [get_ports uart_rx]
set_property -dict {PACKAGE_PIN K21 IOSTANDARD LVCMOS33} [get_ports key1]
set_property -dict {PACKAGE_PIN P20 IOSTANDARD LVCMOS33} [get_ports led1]
set_property -dict {PACKAGE_PIN P21 IOSTANDARD LVCMOS33} [get_ports led2]
set_false_path -from [get_ports key1]
