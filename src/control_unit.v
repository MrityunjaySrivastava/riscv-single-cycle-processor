module Control(
input [31:0] Inst,
input BrEq,
input BrLT,
output reg PCSel,
output reg [2:0]ImmSel,
output reg RegWEn,
output reg BrUn,
output reg ASel,
output reg BSel,
output reg [3:0] ALUSel,
output reg MemRW,
output reg [1:0] WBSel);

wire [6:0] opcode = Inst[6:0];
wire [2:0] funct3 = Inst[14:12];
wire [6:0] funct7 = Inst[31:25];

always @(*) 
begin

// default values
PCSel = 0;
ImmSel = 3'b000;
RegWEn = 0;
BrUn = 0;
ASel = 0;
BSel = 0;
ALUSel = 4'b0010;
MemRW = 0;
WBSel = 2'b01;

case(opcode)

7'b0110011: begin// R-TYPE
    RegWEn = 1;
    ASel = 0;
    BSel = 0;
    WBSel = 2'b01;

    case({funct7,funct3})

        10'b0000000111: ALUSel = 4'b0000; // AND
	10'b0000000110: ALUSel = 4'b0001; // OR
        10'b0000000000: ALUSel = 4'b0010; // ADD
        10'b0100000000: ALUSel = 4'b0011; // SUB
        10'b0000000100: ALUSel = 4'b0100; // XOR
        10'b0000000001: ALUSel = 4'b0101; // SLL
        10'b0000000101: ALUSel = 4'b0110; // SRL
        10'b0100000101: ALUSel = 4'b0111; // SRA
        10'b0000000010: ALUSel = 4'b1000; // SLT
        10'b0000000011: ALUSel = 4'b1001; // SLTU
	default : ALUSel = 4'b0010;
    endcase
end


7'b0010011: begin // I-TYPE ALU
    RegWEn = 1;
    ImmSel = 3'b000;
    ASel = 0;
    BSel = 1;
    WBSel = 2'b01;
    case(funct3)
        3'b111: ALUSel = 4'b0000; // ANDI
        3'b110: ALUSel = 4'b0001; // ORI
        3'b000: ALUSel = 4'b0010; // ADDI
        3'b100: ALUSel = 4'b0100; // XORI
        3'b010: ALUSel = 4'b1000; // SLTI
        3'b011: ALUSel = 4'b1001; // SLTIU
        3'b001: ALUSel = 4'b0101; // SLLI
        3'b101: begin
            if (funct7 == 7'b0100000)
                ALUSel = 4'b0111; // SRAI
            else
                ALUSel = 4'b0110; // SRLI
        end
        default: ALUSel = 4'b0010;
    endcase
end

7'b0000011: begin// LOAD
    RegWEn = 1;
    ImmSel = 3'b000;
    ASel = 0;
    BSel = 1;
    ALUSel = 4'b0010;
    WBSel = 2'b00;
end

7'b0100011: begin// STORE
    ImmSel = 3'b001;
    ASel = 0;
    BSel = 1;
    ALUSel = 4'b0010;
    MemRW = 1;
end

7'b1100011: begin// BRANCH
    ImmSel = 3'b010;
    ASel = 1;
    BSel = 1;
    ALUSel = 4'b0010;

    case(funct3)

        3'b000: PCSel = BrEq;          // BEQ
        3'b001: PCSel = ~BrEq;         // BNE
        3'b100: PCSel = BrLT;          // BLT
        3'b101: PCSel = ~BrLT;         // BGE
        3'b110: begin BrUn = 1; PCSel = BrLT; end // BLTU
        3'b111: begin BrUn = 1; PCSel = ~BrLT; end // BGEU

    endcase
end

7'b0110111: begin// LUI
    ImmSel = 3'b011;
    RegWEn = 1;
    ASel =0;
    BSel = 1;
    WBSel = 2'b01;
    ALUSel = 4'b0010;
end

7'b0010111: begin// AUIPC
    ImmSel = 3'b011;
    RegWEn = 1;
    ASel = 1;
    BSel = 1;
    ALUSel = 4'b0010;
    WBSel = 2'b01;
end

7'b1101111: begin// JAL
    PCSel = 1;
    ImmSel = 3'b100;
    RegWEn = 1;
    WBSel = 2'b10;
    ASel = 1;
    BSel = 1;
    ALUSel = 4'b0010;
end

7'b1100111: begin// JALR
    PCSel = 1;
    ImmSel = 3'b000;
    RegWEn = 1;
    ASel = 0;
    BSel = 1;
    WBSel = 2'b10;
    ALUSel = 4'b0010;
end

endcase

end

endmodule
