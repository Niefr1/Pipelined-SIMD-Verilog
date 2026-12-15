package alu_agent_pkg;
import uvm_pkg::*;
`include "uvm_macros.svh"
import simd_isa_pkg::*;

// Transaction
class alu_tr extends uvm_sequence_item;
    rand bit [24:0] instr;
    rand bit [127:0] rs1_fwd;
    rand bit [127:0] rs1_og;
    rand bit [127:0] rs2_fwd;
    rand bit [127:0] rs2_og;
    rand bit [127:0] rs3_fwd;
    rand bit [127:0] rs3_og;
    rand bit [127:0] rd;
    rand bit fwd_sel1;
    rand bit fwd_sel2;
    rand bit fwd_sel3;
    logic [127:0] result;
    logic regWrt;

    `uvm_object_utils(alu_tr)

    function new(string name = "alu_tr");
        super.new(name);
    endfunction

    function string convert2string();
        string s;
        s = $sformatf("instr=%07h sel=%b%b%b regWrt=%b", instr, fwd_sel1, fwd_sel2, fwd_sel3, regWrt);

        s = {s, $sformatf("\n rs1 og=%032h fwd=%032h (uses %s)",
                    rs1_og, rs1_fwd, fwd_sel1 ? "fwd" : "og")};

        s = {s, $sformatf("\n rs2 og=%032h fwd=%032h (uses %s)",
                    rs2_og, rs2_fwd, fwd_sel2 ? "fwd" : "og")};

        s = {s, $sformatf("\n rs3 og=%032h fwd=%032h (uses %s)",
                    rs3_og, rs3_fwd, fwd_sel3 ? "fwd" : "og")};

        s = {s, $sformatf("\n rd = %032h", rd)};

        s = {s, $sformatf("\n result = %032h", result)};
        return s;
    endfunction
endclass

// Sequences
class alu_sequence_li extends uvm_sequence #(alu_tr);
    `uvm_object_utils(alu_sequence_li)

    function new(string name = "alu_sequence_li");
        super.new(name);
    endfunction

    task body();
        repeat (20) begin
           alu_tr tr = alu_tr::type_id::create("tr");
           start_item(tr);
           if (tr.randomize() with { instr[24] == 1'b0; } == 0)
                `uvm_fatal("RAND", "randomize failed")
           finish_item(tr); 
        end
    endtask
endclass

class alu_sequence_R3 extends uvm_sequence #(alu_tr);
    `uvm_object_utils(alu_sequence_R3)

    function new(string name = "alu_sequence_R3");
        super.new(name);
    endfunction

    task body();
        repeat (20) begin
           alu_tr tr = alu_tr::type_id::create("tr");
           start_item(tr);
           if (tr.randomize() with { 
                        instr[24:23] == 2'b11;
                        instr[18:15] inside {NOP, ABSDB, AU, CNT1W, AHS, AND, BCW,
                                            MAXWS, MINWS, MLHU, MLHCU, OR, CNTLZ,
                                            ROTW, SFWU, SFHS}; // sequence all ops
                        } == 0)
                `uvm_fatal("RAND", "randomize failed")
           finish_item(tr);
        end
    endtask
endclass

class alu_sequence_AHS extends uvm_sequence #(alu_tr);
    `uvm_object_utils(alu_sequence_AHS)

    function new(string name = "alu_sequence_AHS");
        super.new(name);
    endfunction

    task body();
        alu_tr tr = alu_tr::type_id::create("tr");
        start_item(tr);
        tr.instr = {2'b11, 4'b0000, 4'b0100, 5'd2, 5'd1, 5'd3};
        tr.rs1_og = {8{16'h7FFF}}; // +32767 MAX VAL
        tr.rs2_og = {8{16'h0001}}; // 1 for overflow -> should clamp result
        tr.fwd_sel1 = 0;
        tr.fwd_sel2 = 0;
        tr.fwd_sel3 = 0;
        finish_item(tr);
    endtask
endclass

class alu_sequence_R4 extends uvm_sequence #(alu_tr);
    `uvm_object_utils(alu_sequence_R4)

    function new(string name = "alu_sequence_R4");
        super.new(name);
    endfunction

    task body();
        repeat(20) begin
            alu_tr tr = alu_tr::type_id::create("tr");
            start_item(tr);
            if (tr.randomize() with {
                        instr[24:23] == 2'b10;
                } == 0)
                `uvm_fatal("RAND", "randomize failed")
            finish_item(tr);
        end
    endtask
endclass

// Sequencer
class alu_sequencer extends uvm_sequencer #(alu_tr);
    `uvm_component_utils(alu_sequencer)
    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction
endclass

// Driver
class alu_driver extends uvm_driver #(alu_tr);
    `uvm_component_utils(alu_driver)
    virtual alu_if vif;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual alu_if)::get(this, "", "vif", vif))
            `uvm_fatal("NOVIF", "No virtual interface")
    endfunction

    task run_phase(uvm_phase phase);
        vif.valid <= 0;
        forever begin
            alu_tr tr;
            seq_item_port.get_next_item(tr);
            @ (posedge vif.clk);
            vif.instr <= tr.instr;
            vif.rs1_fwd <= tr.rs1_fwd;
            vif.rs1_og <= tr.rs1_og;
            vif.rs2_fwd <= tr.rs2_fwd;
            vif.rs2_og <= tr.rs2_og;
            vif.rs3_fwd <= tr.rs3_fwd;
            vif.rs3_og <= tr.rs3_og;
            vif.rd <= tr.rd;
            vif.fwd_sel1 <= tr.fwd_sel1;
            vif.fwd_sel2 <= tr.fwd_sel2;
            vif.fwd_sel3 <= tr.fwd_sel3;
            vif.valid <= 1;
            seq_item_port.item_done();
        end
    endtask
endclass

// Monitor
class alu_monitor extends uvm_monitor;
    `uvm_component_utils(alu_monitor)
    virtual alu_if vif;
    uvm_analysis_port#(alu_tr) ap;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual alu_if)::get(this, "", "vif", vif))
            `uvm_fatal("NOVIF", "Monitor unable to get virtual interface")
        ap = new("ap", this);
    endfunction

    task run_phase(uvm_phase phase);
        alu_tr tr;
        forever begin
            @ (negedge vif.clk);
            if (vif.valid) begin
                tr = alu_tr::type_id::create("mon_tr", this);
                tr.instr = vif.instr;
                tr.rs1_fwd = vif.rs1_fwd;
                tr.rs1_og = vif.rs1_og;
                tr.rs2_fwd = vif.rs2_fwd;
                tr.rs2_og = vif.rs2_og;
                tr.rs3_fwd = vif.rs3_fwd;
                tr.rs3_og = vif.rs3_og;
                tr.rd = vif.rd;
                tr.fwd_sel1 = vif.fwd_sel1;
                tr.fwd_sel2 = vif.fwd_sel2;
                tr.fwd_sel3 = vif.fwd_sel3;
                tr.result = vif.result;
                tr.regWrt = vif.regWrt;
                ap.write(tr);
            end
        end
    endtask
endclass

// Agents
class alu_agent extends uvm_agent;
    `uvm_component_utils(alu_agent)

    alu_sequencer sqr;
    alu_driver drv;
    alu_monitor mon;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        sqr = alu_sequencer::type_id::create("sqr", this);
        drv = alu_driver::type_id::create("drv", this);
        mon = alu_monitor::type_id::create("mon", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        drv.seq_item_port.connect(sqr.seq_item_export);
    endfunction
endclass

endpackage