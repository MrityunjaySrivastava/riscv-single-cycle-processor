module REG(clk,rst,AddrA,AddrB,AddrD,DataD,RegWEn,DataA,DataB);

input [4:0] AddrD;// 5bit register address imm[11:7]
input [4:0] AddrB;// 5bit register address imm[24:20] 
input [4:0] AddrA;// 5bit register address imm[19:15]
input [31:0] DataD;
input clk, RegWEn,rst;

output [31:0] DataA;
output [31:0] DataB;

reg [31:0] Registers [31:0]; //32*32 REgisters
assign DataA = Registers[AddrA];
assign DataB = Registers[AddrB];
integer i ;
always @(posedge clk or posedge rst)
begin
    if (rst)
    begin
        for(i=0;i<32;i=i+1)
            Registers[i] <= 32'b0;
    end
    else if (RegWEn && AddrD != 5'b00000)
        Registers[AddrD] <= DataD;
end

endmodule
