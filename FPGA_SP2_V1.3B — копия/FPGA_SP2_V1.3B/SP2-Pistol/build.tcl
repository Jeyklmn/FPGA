# Usage: vivado -mode batch -source build.tcl ?-tclargs project|bit ?part??
set here [file dirname [file normalize [info script]]]
set game pistol
if {[llength $argv] > 2} {
    error "Usage: -tclargs ?project|bit? ?part?"
}
set action [lindex $argv 0]
if {$action eq ""} { set action bit }
if {$action ni {project bit}} {
    error "Choose project or bit"
}
set part [lindex $argv 1]
if {$part eq ""} { set part xc7z020clg484-1 }
if {![regexp {^xc7z020clg484-[123]([a-z])?$} $part]} {
    error "SP2 v1.3 requires the XC7Z020 in the CLG484 package"
}
if {[llength [get_parts -quiet $part]] != 1} {
    error "Part $part unavailable. Install Zynq-7000 device support in Vivado or check the part suffix."
}

set top ${game}_top
set project_dir [file join $here build $game]
set project_file [file join $project_dir ${game}.xpr]
if {[current_project -quiet] ne ""} {
    error "Close the open Vivado project before running build.tcl"
}
if {[file exists $project_file]} {
    open_project $project_file
    if {[get_property PART [current_project]] ne $part} {
        error "Existing project uses a different part. Rename its build/$game folder and run again."
    }
} else {
    create_project $game $project_dir -part $part
    add_files -norecurse -fileset sources_1 [lsort [glob [file join $here rtl *.sv]]]
    add_files -norecurse -fileset constrs_1 [file join $here constraints sp2_v13.xdc]
    add_files -norecurse -fileset sim_1 [file join $here sim pistol_tb.sv]
    set_property top $top [get_filesets sources_1]
    set_property top pistol_tb [get_filesets sim_1]
    update_compile_order -fileset sources_1
    update_compile_order -fileset sim_1
}
puts "Project: $project_file"

if {$action eq "bit"} {
    set delivery [file join $here build bitstreams]
    file mkdir $delivery
    set out [file join $delivery ${game}.bit]
    # Remove a previous exported bitstream so a failed rebuild cannot leave a stale one.
    file delete -force $out
    reset_run impl_1
    reset_run synth_1
    launch_runs synth_1 -jobs 2
    wait_on_run synth_1
    if {![string match "synth_design Complete*" [get_property STATUS [get_runs synth_1]]]} {
        error "Synthesis failed. See the synth_1 log."
    }
    launch_runs impl_1 -to_step write_bitstream -jobs 2
    wait_on_run impl_1

    set run [get_runs impl_1]
    set bit [file join [get_property DIRECTORY $run] ${top}.bit]
    if {![string match "write_bitstream Complete*" [get_property STATUS $run]] ||
        ![file isfile $bit]} {
        error "Bitstream generation failed. See the synth_1 and impl_1 logs."
    }

    open_run impl_1
    report_timing_summary -file [file join $project_dir timing.txt]
    foreach delay_type {max min} {
        set path [get_timing_paths -delay_type $delay_type -max_paths 1]
        if {![llength $path]} { error "Missing timing path ($delay_type)" }
        if {[get_property SLACK $path] < 0} {
            error "Negative timing slack ($delay_type). See $project_dir/timing.txt."
        }
    }
    close_design
    file copy -force $bit $out
    puts "Bitstream: $out"
}
