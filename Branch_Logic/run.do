# Cú pháp: do run.do <tên_thư_mục_và_file_tb> <tên_module_top> <tên_uvm_test>
# Ví dụ:
#   do run.do ALU ALU_tb alu_test
#   do run.do ALU_Controller ALU_Controller_tb alu_ctrl_test
#   do run.do Immediate_Generator Immediate_Generator_tb imm_gen_test

if {[file exists work]} {
    vdel -lib work -all
}
vlib work
vmap work work

# 1. Biên dịch các file RTL gốc
vlog -sv +incdir+.. +cover=bcesft \
    ../modules/ALU.v \
    ../modules/ALU_Controller.v \
    ../modules/Immediate_Generator.v\
    ../modules/Branch_Logic.v

# 2. Biên dịch Testbench UVM (hỗ trợ cả file rời và thư mục tách file)
if {[file exists "../testbenches/uvm/${1}/${2}.sv"]} {
    vlog -sv +incdir+.. +incdir+../testbenches/uvm/${1} ../testbenches/uvm/${1}/${2}.sv
} else {
    vlog -sv +incdir+.. ../testbenches/uvm/${1}.sv
}

# 3. Chạy mô phỏng và tự động lưu coverage khi xong
vsim -c -coverage work.$2 +UVM_TESTNAME=$3 -do "
    coverage save -onexit ${2}.ucdb;
    run -all;
    quit -sim;
"

# 4. In báo cáo coverage
vcover report -total ${2}.ucdb
