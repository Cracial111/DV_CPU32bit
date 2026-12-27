// kind of observation made by the monitor
typedef enum bit {PC_CLK_EDGE = 1'b0, PC_ASYNC_RESET = 1'b1} pc_counter_kind_e;

class pc_counter_seq_item extends uvm_sequence_item;

    // ---------------- stimulus (randomizable) ----------------
    rand bit          reset;         // reset level held for the whole cycle
    rand bit [31:0]   next_pc;
    rand bit          glitch;        // 1 = short reset PULSE inside the cycle (reset level stays 0)
    rand int unsigned glitch_delay;  // ns, from the drive point to the start of the pulse
    rand int unsigned glitch_width;  // ns

    // ---------------- observation (filled by the monitor) ----------------
    pc_counter_kind_e kind;
    logic [31:0]      pc;            // CLK_EDGE: pc value just BEFORE the edge | ASYNC_RESET: pc 1 ns after reset rose
    logic [31:0]      pc_before;       // ASYNC_RESET only: pc right before reset took effect
    bit               clk_level;       // ASYNC_RESET only: clk level when reset rose (1 = high phase)

    `uvm_object_utils(pc_counter_seq_item)

    // reset is rare, glitch is rarer
    constraint c_reset_dist  { reset  dist {1'b0 := 90, 1'b1 := 10}; }
    constraint c_glitch_dist { glitch dist {1'b0 := 95, 1'b1 := 5 }; }
    constraint c_glitch_excl { glitch -> (reset == 1'b0); }

    // pulse must start/stop inside the cycle, away from clk edges (period 10 ns, drive point = posedge+1 ns)
    //   delay 1..3 -> pulse starts in clk HIGH phase | delay 5..6 -> pulse starts in clk LOW phase
    constraint c_glitch_timing {
        glitch_delay inside {[1:3], [5:6]};
        glitch_width inside {[2:3]};
        glitch_delay + glitch_width <= 8;
    }

    // mix of corner values and uniform random values
    constraint c_next_pc_dist {
        next_pc dist {
            32'h0000_0000        := 4,
            32'hFFFF_FFFF        := 2,
            32'h8000_0000        := 1,
            32'h7FFF_FFFF        := 1,
            [32'h1 : 32'hFFFF_FFFE] :/ 92
        };
    }

    function new(string name = "pc_counter_seq_item");
        super.new(name);
    endfunction

    function string convert2string();
        return $sformatf("kind=%s reset=%0b glitch=%0b next_pc=%08h pc=%08h",
                         kind.name(), reset, glitch, next_pc, pc);
    endfunction

endclass
