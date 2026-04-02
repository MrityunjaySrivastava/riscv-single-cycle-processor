module BranchComp(
    input  [31:0] A,
    input  [31:0] B,
    input  BrUn,          // 0 = signed compare, 1 = unsigned compare
    output BrEq,
    output BrLT
);

assign BrEq = (A == B);//beq,bne

assign BrLT = (BrUn) ? (A < B) : ($signed(A) < $signed(B));//blt, bge

endmodule
