# AES-128 Accelerator Hardware Download Script
# Zybo Z7-10 | Vivado/Vitis 2024.2

proc download_aes {hw elf bit} {
    set init [file normalize [file join $hw ps7_init.tcl]]
    set elf  [file normalize $elf]
    set bit  [file normalize $bit]

    # Verify that the required files exist
    foreach path [list $init $elf $bit] {
        if {![file isfile $path]} {
            error "Required file not found: $path"
        }
    }

    # Connect and reset the system
    connect
    targets -set -nocase -filter {name =~ "APU*"}
    rst -system
    after 1000

    # Program FPGA
    targets -set -nocase -filter {name =~ "APU*"}
    fpga -file $bit

    # Initialize the processing system
    uplevel #0 [list source $init]
    ps7_init
    ps7_post_config

    # Select Cortex-A9 processor
    targets -set -nocase -filter {name =~ "*A9*#0"}
    mrd -force 0x40400004 1

    # Download bare-metal application
    bpremove -all
    rst -processor
    dow $elf

    puts "Application downloaded. Start the host checker, then enter con."
}