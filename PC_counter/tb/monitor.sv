// Two independent observation threads:
//   1) CLK_EDGE     : at every posedge clk, samples reset/next_pc/pc BEFORE the edge
//                     (clocking block, #1step). tr.pc = value the register held during the
//                     previous cycle -> lets the scoreboard check "hold until next clock".
//   2) ASYNC_RESET  : at every posedge reset, samples pc 1 ns later -> async reset check.
class pc_counter_monitor extends uvm_monitor;

    `uvm_component_utils(pc_counter_monitor)

    virtual tb_pc_counter_if vif;

    uvm_analysis_port #(pc_counter_seq_item) ap;

    function new(string name = "pc_counter_monitor", uvm_component parent = null);
        super.new(name, parent);
        ap = new("ap", this);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual tb_pc_counter_if)::get(this, "", "vif", vif)) begin
            `uvm_fatal("MON", "Virtual interface not found")
        end
    endfunction

    task run_phase(uvm_phase phase);
        fork
            collect_clk_edge();
            collect_async_reset();
        join
    endtask

    task collect_clk_edge();
        pc_counter_seq_item tr;
        forever begin
            @(vif.mon_cb);
            tr         = pc_counter_seq_item::type_id::create("tr_clk");
            tr.kind    = PC_CLK_EDGE;
            tr.reset   = vif.mon_cb.reset;
            tr.next_pc = vif.mon_cb.next_pc;
            tr.pc      = vif.mon_cb.pc;
            ap.write(tr);
        end
    endtask

    task collect_async_reset();
        pc_counter_seq_item tr;
        forever begin
            @(posedge vif.reset);
            tr           = pc_counter_seq_item::type_id::create("tr_async");
            tr.kind      = PC_ASYNC_RESET;
            tr.clk_level = vif.clk;
            tr.pc_before = vif.pc;        // active region: DUT's NBA update not applied yet
            #1ns;
            tr.reset     = vif.reset;
            tr.next_pc   = vif.next_pc;
            tr.pc        = vif.pc;
            ap.write(tr);
        end
    endtask

endclass
