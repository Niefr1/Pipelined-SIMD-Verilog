class fwd_unit_tr extends uvm_sequence_item;
    rand bit [127:0] result;
    rand bit [4:0] wb_rdi;
    rand bit [4:0] ex_rs1i;
    rand bit [4:0] ex_rs2i;
    rand bit [4:0] ex_rs3i;
    rand bit [4:0] ex_rdi;
    rand bit regWrt;
    logic fwd_sel1;
    logic fwd_sel2;
    logic fwd_sel3;
    logic fwd_sel4;
    logic [127:0] result_fwd;

    `uvm_object_utils(fwd_unit_tr)

    function new(string name = "fwd_unit_tr");
        super.new(name);
    endfunction

    function string convert2string();
        string s;
        s = $sformatf("result=%32h wb_rdi=%5b ex_rs1i=%5b ex_rs2i=%5b ex_rs3i=%5b ex_rdi=%5b regWrt=%b",
            result, wb_rdi, ex_rs1i, ex_rs2i, ex_rs3i, ex_rdi, regWrt);

        s = {s, $sformatf("\n sel=%b%b%b%b", fwd_sel1, fwd_sel2, fwd_sel3, fwd_sel4)};

        s = {s, $sformatf("\n result_fwd=%32h", result_fwd)};

        return s;
    endfunction
endclass