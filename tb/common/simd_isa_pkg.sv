package simd_isa_pkg;

// Enumerations
typedef enum bit [3:0] {
    NOP = 4'd0, ABSDB = 4'd1, AU = 4'd2, CNT1W = 4'd3, AHS = 4'd4, AND = 4'd5,
    BCW = 4'd6, MAXWS = 4'd7, MINWS = 4'd8, MLHU = 4'd9, MLHCU = 4'd10, OR = 4'd11,
    CNTLZ = 4'd12, ROTW = 4'd13, SFWU = 4'd14, SFHS = 4'd15
} r3_op_e;

endpackage
