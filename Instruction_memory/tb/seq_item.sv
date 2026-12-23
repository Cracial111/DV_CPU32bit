typedef enum {PC_IN, PC_EDGE, PC_OOR, PC_FAR}       im_pc_region_e;    // pc word index region
typedef enum {ROM_IN, ROM_EDGE, ROM_GAP, ROM_NOACC} im_rom_region_e;   // rom_address region

class im_seq_item extends uvm_sequence_item;

    // ---------------- stimulus ----------------
    rand bit [31:0]      pc;
    rand bit [31:0]      rom_address;
    rand im_pc_region_e  pc_region;      // helpers for random generation only
    rand im_rom_region_e rom_region;
    rand bit [1:0]       pc_lsb;
    rand bit [1:0]       rom_lsb;

    // ---------------- observation (filled by the monitor) ----------------
    logic [31:0]         instruction;     // logic: keeps X/Z visible
    logic [31:0]         rom_read_data;

    `uvm_object_utils(im_seq_item)

    constraint c_dist {
        pc_region  dist {PC_IN := 55, PC_EDGE := 15, PC_OOR := 15, PC_FAR := 15};
        rom_region dist {ROM_IN := 55, ROM_EDGE := 15, ROM_GAP := 15, ROM_NOACC := 15};
        pc_lsb     dist {2'b00 := 70, 2'b01 := 10, 2'b10 := 10, 2'b11 := 10};
        rom_lsb    dist {2'b00 := 70, 2'b01 := 10, 2'b10 := 10, 2'b11 := 10};
    }

    // 2048-word ROM: word index = address[31:2]; valid words 0..2047
    constraint c_pc {
        pc[1:0] == pc_lsb;
        (pc_region == PC_IN)   -> pc[31:2] inside {[0:2047]};
        (pc_region == PC_EDGE) -> pc[31:2] inside {0, 1, 98, 99, 100, 1023, 1024, 1038, 1039, 1042, 1043, 2046, 2047};
        (pc_region == PC_OOR)  -> pc[31:2] inside {[2048:65535]};
        (pc_region == PC_FAR)  -> pc[31:2] inside {[65536:32'h3FFF_FFFF]};
    }

    // rom port: address[31:16] != 0 -> not accessible (RTL returns 0); word index = address[15:2]
    constraint c_rom {
        rom_address[1:0] == rom_lsb;
        (rom_region == ROM_IN)    -> rom_address[31:2] inside {[0:2047]};
        (rom_region == ROM_EDGE)  -> rom_address[31:2] inside {0, 1, 98, 99, 100, 1023, 1024, 1038, 1039, 1042, 1043, 2046, 2047};
        (rom_region == ROM_GAP)   -> rom_address[31:2] inside {[2048:16383]};
        (rom_region == ROM_NOACC) -> rom_address[31:16] != 16'h0000;
    }

    function new(string name = "im_seq_item");
        super.new(name);
    endfunction

    function string convert2string();
        return $sformatf("pc=%08h instruction=%08h | rom_address=%08h rom_read_data=%08h",
                         pc, instruction, rom_address, rom_read_data);
    endfunction

endclass
