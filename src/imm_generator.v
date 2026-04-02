module IMM_GEN(inst,ImmSel,Imm);
input [24:0] inst;
input [2:0] ImmSel;

output reg [31:0]Imm;

always @ (*)
begin
case(ImmSel)
3'b000 : begin Imm = {{20{inst[24]}}, inst[24:13]};end//I
3'b001 : begin Imm = {{20{inst[24]}}, inst[24:18], inst[4:0]}; end//s
3'b010 : begin Imm = {{19{inst[24]}}, inst[24], inst[0],inst[23:18], inst[4:1], 1'b0}; end//b
3'b011 : begin Imm = {inst[24:5], 12'b0}; end//u
3'b100 : begin Imm = {{11{inst[24]}}, inst[24], inst[12:5],inst[13], inst[23:14], 1'b0}; end//j
default : begin Imm = 32'b0; end
endcase
end
endmodule
