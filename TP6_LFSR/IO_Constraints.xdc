## TP6 - LFSR on the Basys 3
## CLK   = 100 MHz oscillator of the board (pin W5)
## START = switch SW0   (down = '0' = load 11111110, up = '1' = run)
## S     = LEDs LD0..LD7
set_property -dict { PACKAGE_PIN W5 IOSTANDARD LVCMOS33 } [get_ports {CLK}]
## Clock properties (taken from Digilent's Basys-3-Master.xdc): period 10 ns = 100 MHz
create_clock -add -name sys_clk_pin -period 10.00 -waveform {0 5} [get_ports {CLK}]

set_property -dict { PACKAGE_PIN V17 IOSTANDARD LVCMOS33 } [get_ports {START}]

set_property -dict { PACKAGE_PIN U16 IOSTANDARD LVCMOS33 } [get_ports {S[0]}]
set_property -dict { PACKAGE_PIN E19 IOSTANDARD LVCMOS33 } [get_ports {S[1]}]
set_property -dict { PACKAGE_PIN U19 IOSTANDARD LVCMOS33 } [get_ports {S[2]}]
set_property -dict { PACKAGE_PIN V19 IOSTANDARD LVCMOS33 } [get_ports {S[3]}]
set_property -dict { PACKAGE_PIN W18 IOSTANDARD LVCMOS33 } [get_ports {S[4]}]
set_property -dict { PACKAGE_PIN U15 IOSTANDARD LVCMOS33 } [get_ports {S[5]}]
set_property -dict { PACKAGE_PIN U14 IOSTANDARD LVCMOS33 } [get_ports {S[6]}]
set_property -dict { PACKAGE_PIN V14 IOSTANDARD LVCMOS33 } [get_ports {S[7]}]

## WARNING: at 100 MHz the LEDs change 100 million times per second, so you will only see
## all LEDs half-lit. To SEE the sequence step by step, use a button as clock instead:
## put a "#" in front of the 2 W5 lines above, and remove the "#" of the 2 lines below.
## Then each press on BTNC = one step.
#set_property -dict { PACKAGE_PIN U18 IOSTANDARD LVCMOS33 } [get_ports {CLK}]
#set_property CLOCK_DEDICATED_ROUTE FALSE [get_nets CLK_IBUF]
