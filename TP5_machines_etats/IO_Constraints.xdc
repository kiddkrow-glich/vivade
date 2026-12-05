## TP5 - DET_Mealy or DET_Moore on the Basys 3 (same ports, so the same file works for both)
##
## CLK   = center button BTNC : each press = ONE clock edge, so you can enter the bits one by one.
##         (The 100 MHz clock of the board would be far too fast to see anything.)
## reset = up button BTNU
## din   = switch SW0
## dout  = LED LD0
##
## How to test "101": SW0 up, press BTNC / SW0 down, press BTNC / SW0 up, press BTNC -> LD0 lights.
set_property -dict { PACKAGE_PIN U18 IOSTANDARD LVCMOS33 } [get_ports {CLK}]
set_property -dict { PACKAGE_PIN T18 IOSTANDARD LVCMOS33 } [get_ports {reset}]
set_property -dict { PACKAGE_PIN V17 IOSTANDARD LVCMOS33 } [get_ports {din}]
set_property -dict { PACKAGE_PIN U16 IOSTANDARD LVCMOS33 } [get_ports {dout}]

## A button is not on a real "clock" pin of the FPGA. Without this line, Vivado stops with an
## error during implementation. It tells Vivado: "I know, use it as a clock anyway".
set_property CLOCK_DEDICATED_ROUTE FALSE [get_nets CLK_IBUF]
