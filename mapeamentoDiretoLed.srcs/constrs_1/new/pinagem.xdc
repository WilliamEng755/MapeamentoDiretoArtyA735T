## Clock 100 MHz - Arty A7-35
set_property PACKAGE_PIN E3 [get_ports clk]
set_property IOSTANDARD LVCMOS33 [get_ports clk]
create_clock -add -name sys_clk -period 10.00 -waveform {0 5} [get_ports clk]

## Reset - BTN0
set_property PACKAGE_PIN D9 [get_ports reset]
set_property IOSTANDARD LVCMOS33 [get_ports reset]

## LED HIT - LD0 verde
set_property PACKAGE_PIN F6 [get_ports led_hit]
set_property IOSTANDARD LVCMOS33 [get_ports led_hit]

## LED MISS - LD0 vermelho
set_property PACKAGE_PIN G6 [get_ports led_miss]
set_property IOSTANDARD LVCMOS33 [get_ports led_miss]

## LEDs de endereço
## addr 22 - LD4
set_property PACKAGE_PIN H5 [get_ports led_addr22]
set_property IOSTANDARD LVCMOS33 [get_ports led_addr22]

## addr 26 - LD5
set_property PACKAGE_PIN J5 [get_ports led_addr26]
set_property IOSTANDARD LVCMOS33 [get_ports led_addr26]

## addr 16 - LD6
set_property PACKAGE_PIN T9 [get_ports led_addr16]
set_property IOSTANDARD LVCMOS33 [get_ports led_addr16]

## addr 3 - LD7
set_property PACKAGE_PIN T10 [get_ports led_addr3]
set_property IOSTANDARD LVCMOS33 [get_ports led_addr3]

## addr 18 - LD8 (RGB LD0 azul)
set_property PACKAGE_PIN H6 [get_ports led_addr18]
set_property IOSTANDARD LVCMOS33 [get_ports led_addr18]
