# =============================================================================
# run.do - compile + simulate + coverage report for pc_plus4 (QuestaSim)
# Usage (Questa Transcript, after "cd" to this project root):   do run.do
# =============================================================================
catch {quit -sim}
file mkdir sim
if {[file exists work]} {vdel -lib work -all}
vlib work

# +cover only on the RTL -> Total = DUT code coverage + functional coverage
vlog -sv -timescale 1ns/1ps +cover=bcesft rtl/pc_plus4.sv
vlog -sv -timescale 1ns/1ps +incdir+tb tb/if.sv tb/pkg.sv tb/pc_plus4.sv

vsim -coverage -voptargs=+acc -onfinish stop -sv_seed 1 work.tb_pc_plus4
run -all

coverage save sim/pc_plus4.ucdb
coverage report -totals  -output sim/coverage_total.txt
coverage report -details -cvg -code bcesft -output sim/coverage_detail.txt
coverage report -zeros -details -cvg       -output sim/coverage_holes.txt

echo "=================== COVERAGE TOTAL ==================="
coverage report -totals
echo "details: sim/coverage_detail.txt | not covered yet: sim/coverage_holes.txt"
