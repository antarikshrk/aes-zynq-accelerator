/*ECE 8903: FPGA Design and Verification
tb_pkg.sv: Calls all the UVM Components
*/
package tb_pkg;

    import uvm_pkg::*;
    `include "uvm_macros.svh"

    `include "seq_item.sv"
    `include "driver.sv"
    `include "monitor.sv"
    `include "scoreboard.sv"

endpackage