// PREDICTOR: không biết UVM/interface. Viết theo ISA (LOAD/STORE) và doc 37F BE_Logic.

typedef struct packed {
    logic        memory_read;
    logic        memory_write;
    logic [2:0]  funct3;
    logic [1:0]  addr;
    logic [31:0] rf_data;     // register_file_read_data
    logic [31:0] dm_data;     // data_memory_read_data
} be_in_t;

typedef struct packed {
    logic [31:0] rf_wd;       // register_file_write_data
    logic [31:0] dm_wd;       // data_memory_write_data
    logic [3:0]  mask;        // write_mask
} be_out_t;

// Kết quả kỳ vọng + cờ cho biết output nào CÓ Ý NGHĨA để so sánh
typedef struct packed {
    be_out_t out;
    logic    chk_rf_wd;
    logic    chk_dm_wd;
} be_exp_t;

class be_predictor;

    function be_exp_t predict(be_in_t i);
        be_exp_t    e = '0;
        logic [7:0]  b;
        logic [15:0] h;

        // memory_read && memory_write không bao giờ xảy ra (Control Unit chặn),
        // nên không model trường hợp đó.
        if (i.memory_read) begin
            case (i.funct3)
                `LOAD_LB, `LOAD_LBU: begin
                    b = i.dm_data[8*i.addr +: 8];
                    e.out.rf_wd = (i.funct3 == `LOAD_LBU) ? {24'b0, b}
                                                          : {{24{b[7]}}, b};
                    e.chk_rf_wd = 1;
                end
                `LOAD_LH, `LOAD_LHU: if (!i.addr[0]) begin
                    h = i.dm_data[16*i.addr[1] +: 16];
                    e.out.rf_wd = (i.funct3 == `LOAD_LHU) ? {16'b0, h}
                                                          : {{16{h[15]}}, h};
                    e.chk_rf_wd = 1;
                end
                `LOAD_LW: if (i.addr == 2'b00) begin
                    e.out.rf_wd = i.dm_data;
                    e.chk_rf_wd = 1;
                end
                default: ;   // funct3 reserved
            endcase
            // Load lệch địa chỉ / funct3 reserved: kết quả là don't-care
            // (Exception Detector xử lý); mask luôn = 0
        end
        else if (i.memory_write) begin
            case (i.funct3)
                `STORE_SB: begin
                    e.out.dm_wd = {4{i.rf_data[7:0]}};
                    e.out.mask  = 4'b0001 << i.addr;
                    e.chk_dm_wd = 1;
                end
                `STORE_SH: if (!i.addr[0]) begin
                    e.out.dm_wd = {2{i.rf_data[15:0]}};
                    e.out.mask  = 4'b0011 << {i.addr[1], 1'b0};
                    e.chk_dm_wd = 1;
                end
                `STORE_SW: if (i.addr == 2'b00) begin
                    e.out.dm_wd = i.rf_data;
                    e.out.mask  = 4'b1111;
                    e.chk_dm_wd = 1;
                end
                default: ;   // store lệch địa chỉ / reserved: không được ghi gì (mask = 0)
            endcase
        end

        return e;
    endfunction

endclass
