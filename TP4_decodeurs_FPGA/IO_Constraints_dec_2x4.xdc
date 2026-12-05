## TP4 Partie 1 - Dec_2x4 on the Basys 3 (same pins as the figure of the TP)
## G = SW0, e_in(0) = SW1, e_in(1) = SW2, s_out = LEDs LD0..LD3. All in LVCMOS33 (3.3 V).
set_property -dict { PACKAGE_PIN V17 IOSTANDARD LVCMOS33 } [get_ports {G}]
set_property -dict { PACKAGE_PIN V16 IOSTANDARD LVCMOS33 } [get_ports {e_in[0]}]
set_property -dict { PACKAGE_PIN W16 IOSTANDARD LVCMOS33 } [get_ports {e_in[1]}]
set_property -dict { PACKAGE_PIN U16 IOSTANDARD LVCMOS33 } [get_ports {s_out[0]}]
set_property -dict { PACKAGE_PIN E19 IOSTANDARD LVCMOS33 } [get_ports {s_out[1]}]
set_property -dict { PACKAGE_PIN U19 IOSTANDARD LVCMOS33 } [get_ports {s_out[2]}]
set_property -dict { PACKAGE_PIN V19 IOSTANDARD LVCMOS33 } [get_ports {s_out[3]}]
