## Nexys A7-100T Clock
create_clock -name clk_100MHz -period 10.000 [get_ports clk_100MHz]

set_property -dict { PACKAGE_PIN E3 IOSTANDARD LVCMOS33 } [get_ports clk_100MHz]

## Pmod I2S - JA Port

set_property -dict { PACKAGE_PIN C17 IOSTANDARD LVCMOS33 } [get_ports dac_MCLK]

set_property -dict { PACKAGE_PIN D18 IOSTANDARD LVCMOS33 } [get_ports dac_LRCK]

set_property -dict { PACKAGE_PIN E18 IOSTANDARD LVCMOS33 } [get_ports dac_SCLK]

set_property -dict { PACKAGE_PIN G17 IOSTANDARD LVCMOS33 } [get_ports dac_SDIN]
