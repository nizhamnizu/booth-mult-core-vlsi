# =============================================================================
# Intel Quartus Prime TCL Project Script
# Author : Nizham Faris Hasbillah | NIM: 101032400142 | Dosen: [HBQ]
# Usage  : quartus_sh -t fpga/run_quartus.tcl
# =============================================================================

package require ::quartus::project
package require ::quartus::flow

set project_name "booth_mult_core"
set top_level    "booth_mult_core"

# Ubah FAMILY/DEVICE sesuai papan FPGA atau target Quartus yang terpasang
set family_name  "Cyclone V"
set device_name  "5CSEMA5F31C6"

if {[project_exists $project_name]} {
    project_open $project_name
} else {
    project_new $project_name -overwrite
}

set_global_assignment -name FAMILY $family_name
set_global_assignment -name DEVICE $device_name
set_global_assignment -name TOP_LEVEL_ENTITY $top_level
set_global_assignment -name VERILOG_FILE ../rtl/booth_mult_core.v
set_global_assignment -name SDC_FILE constraints.sdc
set_global_assignment -name PROJECT_OUTPUT_DIRECTORY output_files

export_assignments
execute_flow -compile
project_close
