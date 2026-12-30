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
    ../modules/Immediate_Generator.v \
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

# 4. Tạo thư mục lưu report theo tên testbench và xuất báo cáo coverage
set rep_dir "report_${2}"
file mkdir $rep_dir

# 4.1. Vẫn in tóm tắt ra màn hình Transcript
vcover report -total ${2}.ucdb

# 4.2. Xuất tổng hợp (Code + Functional) ra file riêng
vcover report -total -output ${rep_dir}/${2}_summary.txt ${2}.ucdb

# 4.3. Xuất chi tiết Code Coverage (Stmts, Branches, Cond, Expr, Toggle)
vcover report -details -codeAll -output ${rep_dir}/${2}_code_cov.txt ${2}.ucdb

# 4.4. Xuất chi tiết Functional Coverage (Covergroup, Coverpoints, Crosses, Assertions)
vcover report -details -cvg -assert -output ${rep_dir}/${2}_func_cov.txt ${2}.ucdb

# 4.5. Xuất danh sách RIÊNG các mục/bins/dòng CHƯA được cover (missed/uncovered)
vcover report -details -zeros -output ${rep_dir}/${2}_uncovered.txt ${2}.ucdb

puts "=== Da xuat xong tat ca bao cao coverage vao thu muc ${rep_dir}/ ==="
