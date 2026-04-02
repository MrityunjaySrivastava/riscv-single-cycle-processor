module riscv_processor(
    input wire clk,
    input wire rst,

    // instruction memory
    output wire [31:0] imem_addr,
    input wire [31:0] imem_data,

    // data memory
    output wire [31:0] dmem_addr,
    output wire [31:0] dmem_wdata,
    output wire dmem_we,
    input wire [31:0] dmem_rdata,

    // debug
    output wire [31:0] pc_out,
    output wire [31:0] reg_write_data
);

// Wires
//wires for pc
wire [31:0] pc_final;
wire [31:0] pc_next;
wire [31:0] pc_plus4;
//wire [31:0] Inst;
wire PCSel;
//wires for register
wire [31:0] DataA;
wire [31:0] DataB;
wire RegWEn;
wire [1:0] WBSel;
//for imm gen
wire [31:0] Imm;
wire [2:0] ImmSel;
//for alu
wire [31:0] ALU_inA;
wire [31:0] ALU_inB;
wire [31:0] ALU_result;
wire [3:0] ALUSel;
wire ASel;
wire BSel;
wire [31:0] WB_data;
wire MemRW;
//for branch comparator
wire BrEq;
wire BrLT;
wire BrUn;

// PC
PC pc(
    .clk(clk),
    .pc_next(pc_next),
    .pc_final(pc_final),
    .rst(rst)
);

// PC + 4
assign pc_plus4 = pc_final + 32'd4;

// Instruction Memory
assign imem_addr = pc_final;
wire [31:0] Inst = imem_data;

// Register File

REG regt(
    .clk(clk),
    .AddrA(Inst[19:15]),
    .AddrB(Inst[24:20]),
    .AddrD(Inst[11:7]),
    .DataD(WB_data),
    .RegWEn(RegWEn),
    .DataA(DataA),
    .DataB(DataB),
    .rst(rst)
);


// Immediate Generator

IMM_GEN immgen(
    .inst(Inst[31:7]),
    .ImmSel(ImmSel),
    .Imm(Imm)
);


// Branch Comparator

BranchComp branchcomp(
    .A(DataA),
    .B(DataB),
    .BrUn(BrUn),
    .BrEq(BrEq),
    .BrLT(BrLT)
);

// ALU Input MUX

assign ALU_inA = (ASel) ? pc_final : DataA;
assign ALU_inB = (BSel) ? Imm : DataB;

// ALU

ALU alu(
    .ALU_inA(ALU_inA),
    .ALU_inB(ALU_inB),
    .ALUSel(ALUSel),
    .ALU_result(ALU_result)
);


// Data Memory
assign dmem_addr  = ALU_result;
assign dmem_we    = MemRW;
reg [31:0] store_data;
always @(*) begin
    case (Inst[14:12])
        3'b000: begin // SB ? replicate byte to all lanes; byte-enable handled externally
            store_data = {4{DataB[7:0]}};
        end
        3'b001: begin // SH
            store_data = {2{DataB[15:0]}};
        end
        default: begin // SW
            store_data = DataB;
        end
    endcase
end
assign dmem_wdata = store_data;

wire [31:0] DataR ;
assign DataR = dmem_rdata;
reg  [31:0] load_result;
 
always @(*) begin
    case (Inst[14:12])
        3'b000: load_result = {{24{DataR[7]}},  DataR[7:0]};   // LB  sign-extend
        3'b001: load_result = {{16{DataR[15]}}, DataR[15:0]};  // LH  sign-extend
        3'b010: load_result = DataR;                                // LW
        3'b100: load_result = {24'b0, DataR[7:0]};                 // LBU zero-extend
        3'b101: load_result = {16'b0, DataR[15:0]};                // LHU zero-extend
        default: load_result = DataR;
    endcase
end

// Write Back MUX
assign WB_data =
       (WBSel == 2'b00) ? load_result :
       (WBSel == 2'b01) ? ALU_result :
       (WBSel == 2'b10) ? pc_plus4 :
	32'b0;
       
// Next PC Logic

assign pc_next = (PCSel) ? {ALU_result[31:1], 1'b0} : pc_plus4;

// Control Unit

Control control(
    .Inst(Inst),
    .BrEq(BrEq),
    .BrLT(BrLT),
    .PCSel(PCSel),
    .ImmSel(ImmSel),
    .RegWEn(RegWEn),
    .BrUn(BrUn),
    .ASel(ASel),
    .BSel(BSel),
    .ALUSel(ALUSel),
    .MemRW(MemRW),
    .WBSel(WBSel)
);
//debug output
assign pc_out = pc_final;
assign reg_write_data = WB_data;
endmodule