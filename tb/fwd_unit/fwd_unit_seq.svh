class fwd_unit_sequence extends uvm_sequence#(fwd_unit_tr);
    `uvm_object_utils(fwd_unit_sequence)

    function new(string name = "fwd_unit_sequence");
        super.new(name);
    endfunction

    task body();
        for (int rw = 0; rw < 2; rw++) begin
            for (int m = 0; m < 16; m++) begin
                repeat (3) begin
                    fwd_unit_tr tr = fwd_unit_tr::type_id::create("tr");
                    start_item(tr);
                    if (!tr.randomize() with {
                            regWrt == rw;
                            (wb_rdi == ex_rs1i) == m[0];  
                            (wb_rdi == ex_rs2i) == m[1];
                            (wb_rdi == ex_rs3i) == m[2];
                            (wb_rdi == ex_rdi) == m[3];   
                    })
                    `uvm_fatal("RAND", "randomize failed")
                    finish_item(tr);
                end
            end
        end
    endtask
endclass