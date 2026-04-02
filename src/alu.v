module ALU(ALU_inA, ALU_inB, ALUSel, ALU_result);

input  [31:0] ALU_inA, ALU_inB;
input  [3:0]  ALUSel;
output reg [31:0] ALU_result;

wire [4:0] shamt = ALU_inB[4:0]; // shift amount is lower 5 bits

always @(*)
begin
    case (ALUSel)
        4'b0000: ALU_result = ALU_inA & ALU_inB;                          // AND / ANDI
        4'b0001: ALU_result = ALU_inA | ALU_inB;                          // OR  / ORI
        4'b0010: ALU_result = ALU_inA + ALU_inB;                          // ADD / ADDI
        4'b0011: ALU_result = ALU_inA - ALU_inB;                          // SUB
        4'b0100: ALU_result = ALU_inA ^ ALU_inB;                          // XOR / XORI
        4'b0101: ALU_result = ALU_inA << shamt;                           // SLL / SLLI
        4'b0110: ALU_result = ALU_inA >> shamt;                           // SRL / SRLI (logical)
        4'b0111: ALU_result = $signed(ALU_inA) >>> shamt;                 // SRA / SRAI (arithmetic)
        4'b1000: ALU_result = ($signed(ALU_inA) < $signed(ALU_inB)) ? 32'd1 : 32'd0; // SLT / SLTI
        4'b1001: ALU_result = (ALU_inA < ALU_inB) ? 32'd1 : 32'd0;       // SLTU / SLTIU (unsigned)
        default: ALU_result = ALU_inA;
    endcase
end

endmodule