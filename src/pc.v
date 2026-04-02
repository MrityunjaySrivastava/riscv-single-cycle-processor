module PC(
input clk,rst,
input [31:0] pc_next,
output reg [31:0] pc_final);

initial begin
pc_final = 32'b0;
end

always @ (posedge clk or posedge rst)
begin
    if (rst)
        pc_final <= 32'b0;        // start from address 0
    else
        pc_final <= pc_next;
end
endmodule

