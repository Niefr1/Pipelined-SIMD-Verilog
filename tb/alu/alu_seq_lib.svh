class alu_sequence_li extends uvm_sequence #(alu_tr);
    `uvm_object_utils(alu_sequence_li)

    function new(string name = "alu_sequence_li");
        super.new(name);
    endfunction

    task body();
        repeat (50) begin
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
        for (int op = 0; op < 16; op++) begin
            repeat (5) begin
            alu_tr tr = alu_tr::type_id::create("tr");
            start_item(tr);
            if (tr.randomize() with { 
                            instr[24:23] == 2'b11;
                            instr[18:15] == local::op; // sequence all ops
                            } == 0)
                    `uvm_fatal("RAND", "randomize failed")
            finish_item(tr);
            end
        end
    endtask
endclass

class alu_sequence_AHS_MAX extends uvm_sequence #(alu_tr);
    `uvm_object_utils(alu_sequence_AHS_MAX)

    function new(string name = "alu_sequence_AHS_MAX");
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

class alu_sequence_AHS_MIN extends uvm_sequence #(alu_tr);
    `uvm_object_utils(alu_sequence_AHS_MIN)

    function new(string name = "alu_sequence_AHS_MIN");
        super.new(name);
    endfunction

    task body();
        alu_tr tr = alu_tr::type_id::create("tr");
        start_item(tr);
        tr.instr = {2'b11, 4'b0000, 4'b0100, 5'd2, 5'd1, 5'd3};
        tr.rs1_og = {8{16'h8000}}; // -32768 MIN VAL
        tr.rs2_og = {8{16'hFFFF}}; // -1 for under flow
        tr.fwd_sel1 = 0;
        tr.fwd_sel2 = 0;
        tr.fwd_sel3 = 0;
    endtask
endclass

class alu_sequence_R4 extends uvm_sequence #(alu_tr);
    `uvm_object_utils(alu_sequence_R4)

    function new(string name = "alu_sequence_R4");
        super.new(name);
    endfunction

    task body();
        repeat(50) begin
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