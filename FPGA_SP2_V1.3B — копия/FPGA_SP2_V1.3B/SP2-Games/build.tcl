cd [file dirname [file normalize [info script]]]
set part xc7z020clg484-1
if {$argc > 0} {set part [lindex $argv 0]}
file mkdir build
foreach {name mode} {maze 0 flight 1} {
    create_project -in_memory -part $part
    read_verilog -sv {uart.sv maze.sv flight.sv games.sv}
    read_xdc board.xdc
    synth_design -top games -part $part -generic FLIGHT=$mode
    opt_design
    place_design
    route_design
    report_timing_summary -file build/${name}_timing.txt
    report_utilization -file build/${name}_usage.txt
    write_bitstream -force build/$name.bit
    close_project
}
