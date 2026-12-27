# =============================================================================
# run.do - compile + simulate + coverage report for pc_controller (QuestaSim)
# Usage (Questa Transcript, after "cd" to this project root):   do run.do
# =============================================================================
catch {quit -sim}
file mkdir sim
if {[file exists work]} {vdel -lib work -all}
vlib work

# +cover only on the RTL -> Total = DUT code coverage + functional coverage
vlog -sv -timescale 1ns/1ps +cover=bcesft rtl/PC_Controller.v
vlog -sv -timescale 1ns/1ps +incdir+tb tb/if.sv tb/pkg.sv tb/pc_controller.sv

vsim -coverage -voptargs=+acc -onfinish stop -sv_seed 1 work.tb_pc_controller
run -all

# ---- coverage exclusions: unreachable BY CONSTRUCTION of the RTL (reviewed, see comment) ----
# Lines 21/24/27 use "trapped == 1'b0 && X" inside an else-if chain whose first branch is
# already "if (trapped)", so "trapped = 1" can never reach these conditions (FEC row 2).
foreach ln {21 24 27} {
    if {[catch {coverage exclude -srcfile rtl/PC_Controller.v -feccondrow $ln 1 2 \
            -comment "redundant trapped==0 term: unreachable, trapped already handled by earlier if"} msg]} {
        echo "WARNING: exclusion of line $ln failed: $msg"
    }
}

coverage save sim/pc_controller.ucdb
coverage report -totals  -output sim/coverage_total.txt
coverage report -details -cvg -code bcesft -output sim/coverage_detail.txt
coverage report -zeros -details -cvg -code bcesf -output sim/coverage_holes.txt

echo "=================== COVERAGE TOTAL ==================="
coverage report -totals
echo "details: sim/coverage_detail.txt | not covered yet: sim/coverage_holes.txt"
