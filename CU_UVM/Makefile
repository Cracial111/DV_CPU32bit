##################################################################################################
# Makefile tự động hóa mô phỏng Verilog/SystemVerilog với ModelSim/QuestaSim
# Người dùng chỉ cần cấu hình file 'config.mk' và chạy các lệnh make từ thư mục này.
##################################################################################################

# Nạp file cấu hình của người dùng. Dừng lại nếu file không tồn tại.
ifeq ($(wildcard config.mk),)
$(error "Lỗi: Không tìm thấy file 'config.mk'. Vui lòng tạo file này và định nghĩa các biến cần thiết.")
endif
include config.mk

#====================================================================================
# BIẾN MÔI TRƯỜNG (KHÔNG CẦN SỬA)
#====================================================================================
# Định nghĩa các đường dẫn tới thư mục con trong dự án
PROJ_ROOT     = $(SRC_DIRS)
RTL_DIR       = $(PROJ_ROOT)/rtl
TB_DIR        = $(PROJ_ROOT)/tb
TC_DIR        = $(PROJ_ROOT)/tc
SIM_DIR       = $(PROJ_ROOT)/sim

# Biến cho các lệnh mô phỏng
TESTNAME      ?= $(firstword $(subst ., ,$(notdir $(wildcard $(TC_DIR)/*.sv)))))
TB_MODULE     ?= $(TB_NAME)
RADIX         ?= decimal
COMPILE_FILE  = $(PROJ_ROOT)/compile.f

#====================================================================================
# CÁC TARGET (LỆNH MAKE)
#====================================================================================

# Sử dụng .PHONY để đảm bảo các target luôn chạy dù có file cùng tên tồn tại
.PHONY: all all_wave all_cov build build_cov run run_cov wave gen_cov gen_html clean help init

#------------------------------------------------------------------------------------
# Target thiết lập cây thư mục 
#------------------------------------------------------------------------------------
init:
	@echo "============================================================"
	@echo "🚀 Bắt đầu khởi tạo cây thư mục tại: $(PROJ_ROOT)"
	@echo "============================================================"
	# Tạo các thư mục cần thiết
	@mkdir -p $(RTL_DIR) $(TB_DIR) $(TC_DIR) $(SIM_DIR)
	@echo "✅ Đã tạo các thư mục: rtl, tb, testcases, sim."
	@echo "⏳ Đang di chuyển các file mã nguồn..."
	
	# Sử dụng 'bash' (shell) để kiểm tra tiền tố
	@bash -c ' \
	    for f in $(wildcard $(PROJ_ROOT)/*.v $(PROJ_ROOT)/*.sv); do \
	        filename=$$(basename $$f); \
	        if [[ "$$filename" == tb_* ]]; then \
	            mv $$f $(TB_DIR)/; \
	            echo "   -> Đã chuyển $$filename (Testbench) tới $(TB_DIR)"; \
	        elif [[ "$$filename" == tc_* ]]; then \
	            mv $$f $(TC_DIR)/; \
	            echo "   -> Đã chuyển $$filename (Testcase) tới $(TC_DIR)"; \
	        else \
	            mv $$f $(RTL_DIR)/; \
	            echo "   -> Đã chuyển $$filename (RTL) tới $(RTL_DIR)"; \
	        fi \
	    done \
	'
	
	# Tạo file compile.f để liệt kê các file cần biên dịch
	@echo "📝 Đang tạo file compile.f ..."
	@( \
	    echo "// --- RTL Files ---"; \
	    find $(RTL_DIR) -type f \( -name "*.v" -o -name "*.sv" \); \
	    echo "// --- Testbench Files ---"; \
	    find $(TB_DIR) -type f \( -name "*.v" -o -name "*.sv" \); \
	    echo "// --- Testcase Files (sẽ được 'include', không biên dịch trực tiếp) ---"; \
	) > $(COMPILE_FILE)
	@echo "✅ Đã tạo file $(COMPILE_FILE)"
	@echo "============================================================"
	@echo "🎉 Hoàn tất! Cây thư mục dự án đã sẵn sàng."
	@echo "============================================================"
#------------------------------------------------------------------------------------
# Các target chạy mô phỏng
#------------------------------------------------------------------------------------
all: build run
all_wave: build run wave
all_cov: build_cov run_cov

# Target biên dịch mã nguồn
build:
	@mkdir -p $(SIM_DIR)/log
	@echo "---[Cracial] Bắt đầu biên dịch (build) ---"
	# Chạy các lệnh từ bên trong thư mục sim
	cd $(SIM_DIR) && vlib work
	cd $(SIM_DIR) && vmap work work
	cd $(SIM_DIR) && vlog -f ../compile.f +incdir+../rtl | tee log/compile.log
	@echo "--- Biên dịch hoàn tất ---"

# Target biên dịch mã nguồn với chế độ coverage
build_cov:
	@mkdir -p $(SIM_DIR)/log
	@echo "---[Cracial] Bắt đầu biên dịch với coverage (build_cov) ---"
	cd $(SIM_DIR) && vlib work
	cd $(SIM_DIR) && vmap work work
	cd $(SIM_DIR) && vlog +cover=bcesft -f ../compile.f | tee log/compile.log
	@echo "--- Biên dịch hoàn tất ---"

# Target chạy mô phỏng
run:
	@echo "---[Cracial] Bắt đầu mô phỏng (run) ---"
	cd $(SIM_DIR) && vsim -debugDB -l sim.log -voptargs="+acc" -assertdebug -c $(TB_MODULE) -do "log -r /*; run -all; quit"
	@echo "--- Mô phỏng hoàn tất. Log file được lưu tại: $(SIM_DIR)/sim.log ---"
# Target chạy mô phỏng với chế độ coverage
run_cov:
	@echo "---[Cracial] Bắt đầu mô phỏng với coverage (run_cov) ---"
	cd $(SIM_DIR) && vsim -coverage -l sim.log -c $(TB_MODULE) -voptargs="+cover=bcesft" -assertdebug -do "coverage save -onexit coverage.ucdb; log -r /*; run -all; quit"
	@echo "--- Mô phỏng hoàn tất. Coverage database được lưu tại: $(SIM_DIR)/coverage.ucdb ---"

#------------------------------------------------------------------------------------
# Các target phụ trợ
#------------------------------------------------------------------------------------
# Target mở giao diện xem sóng
wave:
	@echo "---[Cracial] Mở waveform ---"
	cd $(SIM_DIR) && vsim -i -view vsim.wlf -do "add wave -r /*; radix -$(RADIX)" &

# Target tổng hợp và tạo báo cáo coverage dạng text
gen_cov:
	@echo "---[Cracial] Tạo báo cáo coverage (text) ---"
	@mkdir -p $(SIM_DIR)/coverage
	cd $(SIM_DIR) && vcover report coverage.ucdb -output coverage/summary_report.txt
	cd $(SIM_DIR) && vcover report -details -code bcesft coverage.ucdb -output coverage/detail_report.txt
	@echo "--- Báo cáo đã được tạo trong $(SIM_DIR)/coverage ---"

# Target tổng hợp và tạo báo cáo coverage dạng HTML
gen_html:
	#@echo "---[Cracial] Tạo báo cáo coverage (HTML) ---"
	#@mkdir -p $(SIM_DIR)/coverage
	#cd $(SIM_DIR) && vcover report -zeros -details -code bcesft -annotate -html coverage.ucdb
	#@echo "--- Báo cáo HTML đã được tạo trong $(SIM_DIR)/covhtmlreport ---"

	#@echo "---[Cracial] Tạo báo cáo coverage (HTML) ---"
	#@rm -rf $(SIM_DIR)/covhtmlreport
	#cd $(SIM_DIR) && vcover report -html -output covhtmlreport -details -zeros -code bcesft coverage.ucdb
	#@echo "--- Báo cáo HTML đã được tạo tại: $(SIM_DIR)/covhtmlreport/index.html ---"
	
	@echo "---[Cracial] Tạo báo cáo coverage (HTML) ---"
	cd $(SIM_DIR) && rm -rf covhtmlreport
	cd $(SIM_DIR) && vcover report -html -output covhtmlreport coverage.ucdb
	@echo "--- Báo cáo HTML đã được tạo trong $(SIM_DIR)/covhtmlreport ---"
# Target dọn dẹp các file rác
clean:
	@echo "---[Cracial] Dọn dẹp thư mục mô phỏng ---"
	rm -rf $(SIM_DIR)/*
	rm -rf $(SIM_DIR)
	@echo "--- Đã dọn dẹp xong ---"

# Target hiển thị hướng dẫn sử dụng
help:
	@echo ""
	@echo "*******************************************************************************"
	@echo "** HƯỚNG DẪN SỬ DỤNG MAKEFILE [Cracial]                        **"
	@echo "*******************************************************************************"
	@echo "** make init      : Khởi tạo cây thư mục, tự động sắp xếp file và tạo compile.f."
	@echo "**"
	@echo "** make build     : Biên dịch thiết kế."
	@echo "** make run       : Chạy mô phỏng sau khi đã build."
	@echo "** make all       : Thực hiện cả 'build' và 'run'."
	@echo "**"
	@echo "** make build_cov : Biên dịch thiết kế với chế độ thu thập coverage."
	@echo "** make run_cov   : Chạy mô phỏng với chế độ thu thập coverage."
	@echo "** make all_cov   : Thực hiện cả 'build_cov' và 'run_cov'."
	@echo "**"
	@echo "** make wave      : Mở cửa sổ xem dạng sóng (sau khi đã chạy 'run')."
	@echo "** make gen_cov   : Tạo báo cáo coverage dạng text."
	@echo "** make gen_html  : Tạo báo cáo coverage dạng HTML."
	@echo "**"
	@echo "** make clean     : Xóa tất cả các file được tạo ra trong quá trình mô phỏng."
	@echo "*******************************************************************************"
	@echo ""