package alu_env_pkg;
import uvm_pkg::*;
`include "uvm_macros.svh"
import simd_isa_pkg::*;
import alu_agent_pkg::*;

// Scoreboard
class alu_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(alu_scoreboard)
    int n_skip, n_pass, n_fail;

    uvm_analysis_imp#(alu_tr, alu_scoreboard) sb_ap;

    function new(string name, uvm_component parent);
        super.new(name, parent);
        sb_ap = new("sb_ap", this);
    endfunction

    function bit [15:0] saturate16(int value);
        if (value > 32767) return 16'h7FFF;
        if (value < -32768) return 16'h8000;
        return value[15:0];
    endfunction

    function bit predict(alu_tr tr, output bit [127:0] expected_result, output bit expected_regWrt);
        bit [127:0] rs1, rs2, rs3;
        r3_op_e op;
        rs1 = tr.fwd_sel1 ? tr.rs1_fwd : tr.rs1_og;
        rs2 = tr.fwd_sel2 ? tr.rs2_fwd : tr.rs2_og;
        rs3 = tr.fwd_sel3 ? tr.rs3_fwd : tr.rs3_og;
        expected_result = 128'd0;
        expected_regWrt = 1;

        if (tr.instr[24] == 1'b0) begin
            int index = tr.instr[23:21];
            expected_result = tr.rd;
            expected_result[index*16 +: 16] = tr.instr[20:5];
            return 1;
        end

        if (tr.instr[24:23] == 2'b10) begin
            bit long = tr.instr[22];
            bit sub = tr.instr[21];
            bit high = tr.instr[20];

            int width = long ? 64 : 32;
            int mwidth = width / 2;
            int lanes = 128 / width;

            logic signed [127:0] maxv = (128'sd1 <<< (width - 1)) - 1;
            logic signed [127:0] minv = -(128'sd1 <<< (width - 1));
            logic [127:0] mask = (128'd1 << width) - 1;
            logic signed [127:0] acc, a, b, exact, clamped;

            for (int lane = 0; lane < lanes; lane++) begin
                int base = lane * width;
                int moff = base + (high ? mwidth : 0);

                acc = $signed((rs1 >> base) << (128 - width)) >>> (128 - width);
                a = $signed((rs2 >> moff) << (128 - mwidth)) >>> (128 - mwidth);
                b = $signed((rs3 >> moff) << (128 - mwidth)) >>> (128 - mwidth);

                exact = sub ? (acc - a * b) : (acc + a * b);

                if (exact > maxv)
                    clamped = maxv;
                else if (exact < minv)
                    clamped = minv;
                else
                    clamped = exact;

                expected_result |= (clamped & mask) << base;
            end
            return 1;
        end

        op = r3_op_e'(tr.instr[18:15]);
        case (op)
            NOP: begin
                expected_regWrt = 0;
            end

            ABSDB: begin
                for (int i = 0; i < 16; i++) begin
                    bit [7:0] x = rs1[i*8 +: 8];
                    bit [7:0] y = rs2[i*8 +: 8];
                    expected_result[i*8 +: 8] = (x > y) ? (x - y) : (y - x);
                end
            end

            AU: begin
                for (int i = 0; i < 4; i++)
                    expected_result[i*32 +: 32] = rs1[i*32 +: 32] + rs2[i*32 +: 32];
            end

            CNT1W: begin
                for (int i = 0; i < 4; i++)
                    expected_result[i*32 +: 32] = $countones(rs1[i*32 +: 32]);
            end

            AHS: begin
                for (int i = 0; i < 8; i++) begin
                    int sum = $signed(rs1[i*16 +: 16]) + $signed(rs2[i*16 +: 16]);
                    expected_result[i*16 +: 16] = saturate16(sum);
                end
            end

            AND: begin
                expected_result = rs1 & rs2;
            end

            BCW: begin
                expected_result = {4{rs1[31:0]}};
            end

            MAXWS: begin
                for (int i = 0; i < 4; i++) begin
                    bit signed [31:0] x = rs1[i*32 +: 32];
                    bit signed [31:0] y = rs2[i*32 +: 32];
                    expected_result[i*32 +: 32] = (x > y) ? x : y;
                end
            end

            MINWS: begin
                for (int i = 0; i < 4; i++) begin
                    bit signed [31:0] x = rs1[i*32 +: 32];
                    bit signed [31:0] y = rs2[i*32 +: 32];
                    expected_result[i*32 +: 32] = (x < y) ? x : y;
                end
            end

            MLHU: begin
                for (int i = 0; i < 4; i++) begin
                    int unsigned x = rs1[i*32 +: 16];
                    int unsigned y = rs2[i*32 +: 16];
                    expected_result[i*32 +: 32] = x * y;
                end
            end

            MLHCU: begin
                int unsigned k = tr.instr[14:10];
                for (int i = 0; i < 4; i++) begin
                    int unsigned x = rs1[i*32 +: 16];
                    expected_result[i*32 +: 32] = x * k;
                end
            end

            OR: begin
                expected_result = rs1 | rs2;
            end

            CNTLZ: begin
                for (int i = 0; i < 4; i++) begin
                    bit [31:0] w = rs1[i*32 +: 32];
                    int n = 0;
                    while (n < 32 && w[31 - n] == 1'b0)
                        n++;
                    expected_result[i*32 +: 32] = n;
                end
            end

            ROTW: begin
                for (int i = 0; i < 4; i++) begin
                    bit [31:0] w = rs1[i*32 +: 32];
                    int amt = rs2[i*32 +: 5];
                    bit [63:0] twice = {w, w};
                    expected_result[i*32 +: 32] = twice >> amt;
                end
            end

            SFWU: begin
                for (int i = 0; i < 4; i++)
                    expected_result[i*32 +: 32] = rs2[i*32 +: 32] - rs1[i*32 +: 32];
            end

            SFHS: begin
                for (int i = 0; i < 8; i++) begin
                    int diff = $signed(rs2[i*16 +: 16]) - $signed(rs1[i*16 +: 16]);
                    expected_result[i*16 +: 16] = saturate16(diff);
                end
            end
        endcase
        return 1;
    endfunction

    function void write(alu_tr tr);
        bit [127:0] exp_res;
        bit exp_regWrt;
        if (!predict(tr, exp_res, exp_regWrt)) begin
            n_skip++;
            return;
        end

        if (tr.regWrt !== exp_regWrt || (exp_regWrt && tr.result !== exp_res)) begin
            n_fail++;
            `uvm_error("MISMATCH", $sformatf("%s\n  expected result = %032h, expected regWrt = %b", tr.convert2string(), exp_res, exp_regWrt))
        end else begin
            n_pass++;
            `uvm_info("MATCH", tr.convert2string(), UVM_HIGH)
        end
    endfunction

    function void report_phase(uvm_phase phase);
        super.report_phase(phase);
        if (n_pass + n_fail == 0)
            `uvm_error("NOCHECK", "scoreboard checked 0 transactions")
        `uvm_info("SCORE", $sformatf("pass = %0d, fail = %0d, skipped(unmodeled) = %0d", n_pass, n_fail, n_skip), UVM_NONE)
    endfunction
endclass

// Environment
class alu_environment extends uvm_env;
    `uvm_component_utils(alu_environment)

    alu_agent agt;
    alu_scoreboard sbd;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        agt = alu_agent::type_id::create("agt", this);
        sbd = alu_scoreboard::type_id::create("sbd", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        agt.mon.ap.connect(sbd.sb_ap);
    endfunction
endclass

// Tests
class alu_base_test extends uvm_test;
    `uvm_component_utils(alu_base_test)

    alu_environment env;
    // Multiple sequences
    alu_sequence_li seq_li;
    alu_sequence_R3 seq_R3;
    alu_sequence_R4 seq_R4;
    alu_sequence_AHS seq_AHS;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env = alu_environment::type_id::create("env", this);
        seq_li = alu_sequence_li::type_id::create("seq_li", this);
        seq_R3 = alu_sequence_R3::type_id::create("seq_R3", this);
        seq_R4 = alu_sequence_R4::type_id::create("seq_R4", this);
        seq_AHS = alu_sequence_AHS::type_id::create("seq_AHS", this);
    endfunction

    task run_phase(uvm_phase phase);
        phase.raise_objection(this);
        seq_li.start(env.agt.sqr);
        seq_R3.start(env.agt.sqr);
        seq_R4.start(env.agt.sqr);
        seq_AHS.start(env.agt.sqr);
        #20;
        phase.drop_objection(this);
    endtask
endclass

endpackage
