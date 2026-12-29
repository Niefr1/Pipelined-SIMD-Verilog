class alu_tr extends uvm_sequence_item;
    rand bit [24:0] instr;
    rand bit [127:0] rs1_fwd;
    rand bit [127:0] rs1_og;
    rand bit [127:0] rs2_fwd;
    rand bit [127:0] rs2_og;
    rand bit [127:0] rs3_fwd;
    rand bit [127:0] rs3_og;
    rand bit [127:0] rd_fwd;
    rand bit [127:0] rd_og;
    rand bit fwd_sel1;
    rand bit fwd_sel2;
    rand bit fwd_sel3;
    rand bit fwd_sel4;
    logic [127:0] result;
    logic regWrt;

    `uvm_object_utils(alu_tr)

    function new(string name = "alu_tr");
        super.new(name);
    endfunction

    function string convert2string();
        string s;
        s = $sformatf("instr=%07h sel=%b%b%b%b regWrt=%b", instr, fwd_sel1, fwd_sel2, fwd_sel3, fwd_sel4, regWrt);

        s = {s, $sformatf("\n rs1 og=%032h fwd=%032h (uses %s)",
                    rs1_og, rs1_fwd, fwd_sel1 ? "fwd" : "og")};

        s = {s, $sformatf("\n rs2 og=%032h fwd=%032h (uses %s)",
                    rs2_og, rs2_fwd, fwd_sel2 ? "fwd" : "og")};

        s = {s, $sformatf("\n rs3 og=%032h fwd=%032h (uses %s)",
                    rs3_og, rs3_fwd, fwd_sel3 ? "fwd" : "og")};

        s = {s, $sformatf("\n rd og=%032h fwd=%032h (uses %s)",
                    rd_og, rd_fwd, fwd_sel4 ? "fwd" : "og")};

        s = {s, $sformatf("\n result = %032h", result)};
        return s;
    endfunction
endclass