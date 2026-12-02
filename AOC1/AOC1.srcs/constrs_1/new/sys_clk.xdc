# Arty Z7-20: 125 MHz clock on pin H16 -> block design port sys_clk
set_property -dict { PACKAGE_PIN H16  IOSTANDARD LVCMOS33 } [get_ports sys_clk]
create_clock -name sys_clk -period 8.000 [get_ports sys_clk]

# sys_clk and the PS clock (FCLK_CLK0) are not related to each other
set_clock_groups -asynchronous -group [get_clocks sys_clk] -group [get_clocks clk_fpga_0]
