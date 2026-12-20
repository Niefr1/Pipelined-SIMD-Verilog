class fwd_unit_sequence extends uvm_sequence#(fwd_unit_tr);
    `uvm_object_utils(fwd_unit_sequence)

    function new(string name = "fwd_unit_sequence");
        super.new(name);
    endfunction

    task body();
        repeat(5) begin
            fwd_unit_tr tr = fwd_unit_tr::type_id::create("tr");
            start_item(tr);
            if (tr.randomize() with { wb_rdi == ex_rs1i; } == 0)
                `uvm_fatal("RAND", "randomize failed")
            finish_item(tr);
        end

        repeat(5) begin
            fwd_unit_tr tr = fwd_unit_tr::type_id::create("tr");
            start_item(tr);
            if (tr.randomize() with { wb_rdi == ex_rs2i; } == 0)
                `uvm_fatal("RAND", "randomize failed")
            finish_item(tr);
        end

        repeat(5) begin
            fwd_unit_tr tr = fwd_unit_tr::type_id::create("tr");
            start_item(tr);
            if (tr.randomize() with { wb_rdi == ex_rs3i; } == 0)
                `uvm_fatal("RAND", "randomize failed")
            finish_item(tr);
        end

        repeat(5) begin
            fwd_unit_tr tr = fwd_unit_tr::type_id::create("tr");
            start_item(tr);
            if (tr.randomize() with { wb_rdi == ex_rdi; } == 0)
                `uvm_fatal("RAND", "randomize failed")
            finish_item(tr);
        end
    endtask
endclass