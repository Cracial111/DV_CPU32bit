# =============================================================================
# run.do - compile + simulate + coverage report for instruction_memory (QuestaSim)
# Usage (Questa Transcript, after "cd" to this project root):   do run.do
# Needs: rtl/InstructionMemory.v (your original RTL) and modules/headers/*.vh
# =============================================================================
catch {quit -sim}
file mkdir sim
if {[file exists work]} {vdel -lib work -all}
vlib work

# +incdir+. : the RTL does  `include "modules/headers/xxx.vh"
# +cover only on the RTL -> Total = DUT code coverage + functional coverage
vlog -sv -timescale 1ns/1ps +cover=bcesft +incdir+. rtl/InstructionMemory.v
vlog -sv -timescale 1ns/1ps +incdir+tb tb/if.sv tb/pkg.sv tb/instruction_memory.sv

vsim -coverage -voptargs=+acc -onfinish stop -sv_seed 1 work.tb_instruction_memory
run -all

# ---- toggle exclusions: unreachable BY CONSTRUCTION (reviewed, see comments) ----
# 1) instruction[1:0] : every 32-bit RISC-V instruction ends with 2'b11 and the ROM holds only
#    32-bit instructions, so these two bits can never go to 0 (out-of-range reads give X, not 0).
# 2) i[31:0] : loop variable of the ROM-initialisation loop in the RTL ("initial" block), it is
#    not driven by any input, so stimulus cannot toggle it.
set tgl_dut /tb_instruction_memory/dut
foreach nd [list "$tgl_dut/instruction\[0\]" "$tgl_dut/instruction\[1\]"] {
    if {[catch {coverage exclude -togglenode $nd -comment "RV32 instructions always end with 11"} msg]} {
        echo "WARNING: toggle exclusion of $nd failed: $msg"
    }
}
for {set b 0} {$b < 32} {incr b} {
    if {[catch {coverage exclude -togglenode "$tgl_dut/i\[$b\]" -comment "ROM init loop variable"} msg]} {
        echo "WARNING: toggle exclusion of i\[$b\] failed: $msg"
        break
    }
}

coverage save sim/instruction_memory.ucdb
coverage report -totals  -output sim/coverage_total.txt
coverage report -details -cvg -code bcesft -output sim/coverage_detail.txt
coverage report -zeros -details -cvg -code bcesft -output sim/coverage_holes.txt

echo "=================== COVERAGE TOTAL ==================="
coverage report -totals
echo "details: sim/coverage_detail.txt | not covered yet: sim/coverage_holes.txt"
