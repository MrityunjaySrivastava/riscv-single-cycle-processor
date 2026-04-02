//==============================================================================
// Comprehensive RISC-V Single-Cycle Processor Testbench
//==============================================================================
`timescale 1ns/1ps

module comprehensive_testbench;

    reg clk, rst;

    wire [31:0] imem_addr, imem_data;
    wire [31:0] dmem_addr, dmem_wdata, dmem_rdata;
    wire        dmem_we;
    wire [31:0] pc_out, reg_write_data;

    reg [31:0] imem [0:1023];
    reg [31:0] dmem [0:1023];

    integer passed, failed, total, i;

    riscv_processor uut (
        .clk(clk), .rst(rst),
        .imem_addr(imem_addr), .imem_data(imem_data),
        .dmem_addr(dmem_addr), .dmem_wdata(dmem_wdata),
        .dmem_we(dmem_we),     .dmem_rdata(dmem_rdata),
        .pc_out(pc_out),       .reg_write_data(reg_write_data)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    assign imem_data  = imem[imem_addr[31:2]];
    assign dmem_rdata = dmem[dmem_addr[31:2]];
    always @(posedge clk) if (dmem_we) dmem[dmem_addr[31:2]] <= dmem_wdata;

    // ?? helpers ?????????????????????????????????????????????????????????????
    task clear_mem;
        integer j;
        begin
            for (j = 0; j < 1024; j = j + 1) begin
                imem[j] = 32'h00000013; // NOP
                dmem[j] = 32'h00000000;
            end
        end
    endtask

    task run_cycles;
        input integer n;
        integer j;
        begin
            rst = 1; #20; rst = 0;
            for (j = 0; j < n; j = j + 1) @(posedge clk);
            #1;
        end
    endtask

    task check;
        input [31:0] got;
        input [31:0] exp;
        input [200:0] name;
        begin
            total = total + 1;
            if (got === exp) begin
                $display("    PASS  %-35s  got=0x%08h", name, got);
                passed = passed + 1;
            end else begin
                $display("    FAIL  %-35s  got=0x%08h  exp=0x%08h", name, got, exp);
                failed = failed + 1;
            end
        end
    endtask

    // ========================================================================
    // GROUP 1 ? R-Type Arithmetic (ADD SUB SLL SRL AND OR XOR SLT SLTU)
    // ========================================================================
    task test_r_arithmetic;
        begin
            $display("\n[GROUP 1] R-Type Arithmetic  (x1=15, x2=6)");
            clear_mem();
            imem[0]  = 32'h00F00093; // ADDI x1, x0, 15
            imem[1]  = 32'h00600113; // ADDI x2, x0, 6
            imem[2]  = 32'h002081B3; // ADD  x3,  x1, x2   = 21
            imem[3]  = 32'h40208233; // SUB  x4,  x1, x2   = 9
            imem[4]  = 32'h002092B3; // SLL  x5,  x1, x2   = 960
            imem[5]  = 32'h0020D333; // SRL  x6,  x1, x2   = 0
            imem[6]  = 32'h0020F3B3; // AND  x7,  x1, x2   = 6
            imem[7]  = 32'h0020E433; // OR   x8,  x1, x2   = 15
            imem[8]  = 32'h0020C4B3; // XOR  x9,  x1, x2   = 9
            imem[9]  = 32'h0020A533; // SLT  x10, x1, x2   = 0
            imem[10] = 32'h0020B5B3; // SLTU x11, x1, x2   = 0
            imem[11] = 32'h00302023; // SW x3,  0(x0)
            imem[12] = 32'h00402223; // SW x4,  4(x0)
            imem[13] = 32'h00502423; // SW x5,  8(x0)
            imem[14] = 32'h00602623; // SW x6, 12(x0)
            imem[15] = 32'h00702823; // SW x7, 16(x0)
            imem[16] = 32'h00802A23; // SW x8, 20(x0)
            imem[17] = 32'h00902C23; // SW x9, 24(x0)
            imem[18] = 32'h00A02E23; // SW x10,28(x0)
            imem[19] = 32'h02B02023; // SW x11,32(x0)
            imem[20] = 32'h0000006F; // halt
            run_cycles(30);
            check(dmem[0],  32'd21,  "ADD  15+6=21");
            check(dmem[1],  32'd9,   "SUB  15-6=9");
            check(dmem[2],  32'd960, "SLL  15<<6=960");
            check(dmem[3],  32'd0,   "SRL  15>>6=0");
            check(dmem[4],  32'd6,   "AND  15&6=6");
            check(dmem[5],  32'd15,  "OR   15|6=15");
            check(dmem[6],  32'd9,   "XOR  15^6=9");
            check(dmem[7],  32'd0,   "SLT  15<6=0");
            check(dmem[8],  32'd0,   "SLTU 15<6=0 unsigned");
        end
    endtask

    // ========================================================================
    // GROUP 2 ? R-Type with Negatives (SRA, signed SLT, SLTU)
    // ========================================================================
    task test_r_negative;
        begin
            $display("\n[GROUP 2] R-Type Negatives  (x1=-8, x2=2)");
            clear_mem();
            imem[0]  = 32'hFF800093; // ADDI x1, x0, -8
            imem[1]  = 32'h00200113; // ADDI x2, x0,  2
            imem[2]  = 32'h4020D1B3; // SRA  x3, x1, x2  = -2   (arithmetic)
            imem[3]  = 32'h0020D233; // SRL  x4, x1, x2  = 0x3FFFFFFE
            imem[4]  = 32'h0020A2B3; // SLT  x5, x1, x2  = 1    (-8 < 2 signed)
            imem[5]  = 32'h0020B333; // SLTU x6, x1, x2  = 0    (0xFFFFFFF8 > 2)
            imem[6]  = 32'h401103B3; // SUB  x7, x2, x1  = 10   (2-(-8))
            imem[7]  = 32'h00302023; // SW x3,  0(x0)
            imem[8]  = 32'h00402223; // SW x4,  4(x0)
            imem[9]  = 32'h00502423; // SW x5,  8(x0)
            imem[10] = 32'h00602623; // SW x6, 12(x0)
            imem[11] = 32'h00702823; // SW x7, 16(x0)
            imem[12] = 32'h0000006F; // halt
            run_cycles(22);
            check(dmem[0], 32'hFFFFFFFE, "SRA  -8>>>2 = -2");
            check(dmem[1], 32'h3FFFFFFE, "SRL  -8>>2  = 0x3FFFFFFE (logical)");
            check(dmem[2], 32'd1,        "SLT  -8<2   = 1 signed");
            check(dmem[3], 32'd0,        "SLTU 0xFFFFFFF8<2 = 0");
            check(dmem[4], 32'd10,       "SUB  2-(-8) = 10");
        end
    endtask

    // ========================================================================
    // GROUP 3 ? I-Type ALU (ADDI ANDI ORI XORI SLTI SLTIU SLLI SRLI SRAI)
    // ========================================================================
    task test_i_alu;
        begin
            $display("\n[GROUP 3] I-Type ALU");
            clear_mem();
            imem[0]  = 32'h01400093; // ADDI  x1,  x0,  20
            imem[1]  = 32'h00F0F113; // ANDI  x2,  x1,  15    = 4
            imem[2]  = 32'h0F006193; // ORI   x3,  x0,  0xF0  = 240
            imem[3]  = 32'h0FF04213; // XORI  x4,  x0,  0xFF  = 255
            imem[4]  = 32'h00402293; // SLTI  x5,  x0,  4     = 1
            imem[5]  = 32'hFFC02313; // SLTI  x6,  x0,  -4    = 0
            imem[6]  = 32'h00403393; // SLTIU x7,  x0,  4     = 1
            imem[7]  = 32'h00100413; // ADDI  x8,  x0,  1
            imem[8]  = 32'h00341413; // SLLI  x8,  x8,  3     = 8
            imem[9]  = 32'h04000493; // ADDI  x9,  x0,  64
            imem[10] = 32'h0024D493; // SRLI  x9,  x9,  2     = 16
            imem[11] = 32'hFE000513; // ADDI  x10, x0,  -32
            imem[12] = 32'h40255513; // SRAI  x10, x10, 2     = -8
            imem[13] = 32'h00202023; // SW x2,  0(x0)
            imem[14] = 32'h00302223; // SW x3,  4(x0)
            imem[15] = 32'h00402423; // SW x4,  8(x0)
            imem[16] = 32'h00502623; // SW x5, 12(x0)
            imem[17] = 32'h00602823; // SW x6, 16(x0)
            imem[18] = 32'h00702A23; // SW x7, 20(x0)
            imem[19] = 32'h00802C23; // SW x8, 24(x0)
            imem[20] = 32'h00902E23; // SW x9, 28(x0)
            imem[21] = 32'h02A02023; // SW x10,32(x0)
            imem[22] = 32'h0000006F; // halt
            run_cycles(32);
            check(dmem[0], 32'd4,         "ANDI  20 & 15   = 4");
            check(dmem[1], 32'd240,       "ORI   0  | 0xF0 = 240");
            check(dmem[2], 32'd255,       "XORI  0  ^ 0xFF = 255");
            check(dmem[3], 32'd1,         "SLTI  0  <  4   = 1 signed");
            check(dmem[4], 32'd0,         "SLTI  0  < -4   = 0 signed");
            check(dmem[5], 32'd1,         "SLTIU 0  <  4   = 1 unsigned");
            check(dmem[6], 32'd8,         "SLLI  1  << 3   = 8");
            check(dmem[7], 32'd16,        "SRLI  64 >> 2   = 16");
            check(dmem[8], 32'hFFFFFFF8,  "SRAI -32 >>> 2  = -8");
        end
    endtask

    // ========================================================================
    // GROUP 4 ? Loads and Stores (LW LH LB LHU LBU SW)
    // ========================================================================
    task test_load_store;
        begin
            $display("\n[GROUP 4] Load / Store");
            clear_mem();
            dmem[0] = 32'hDEADBEEF;
            dmem[1] = 32'h12345678;
            imem[0]  = 32'h00002083; // LW   x1, 0(x0)  = 0xDEADBEEF
            imem[1]  = 32'h00001103; // LH   x2, 0(x0)  = sign(0xBEEF) = 0xFFFFBEEF
            imem[2]  = 32'h00000183; // LB   x3, 0(x0)  = sign(0xEF)   = 0xFFFFFFEF
            imem[3]  = 32'h00005203; // LHU  x4, 0(x0)  = zero(0xBEEF) = 0x0000BEEF
            imem[4]  = 32'h00004283; // LBU  x5, 0(x0)  = zero(0xEF)   = 0x000000EF
            imem[5]  = 32'h00402303; // LW   x6, 4(x0)  = 0x12345678
            imem[6]  = 32'h00102023; // SW x1,  0(x0)
            imem[7]  = 32'h00202223; // SW x2,  4(x0)
            imem[8]  = 32'h00302423; // SW x3,  8(x0)
            imem[9]  = 32'h00402623; // SW x4, 12(x0)
            imem[10] = 32'h00502823; // SW x5, 16(x0)
            imem[11] = 32'h00602A23; // SW x6, 20(x0)
            imem[12] = 32'h0000006F; // halt
            run_cycles(22);
            check(dmem[0], 32'hDEADBEEF, "LW   full word");
            check(dmem[1], 32'hFFFFBEEF, "LH   sign-extended");
            check(dmem[2], 32'hFFFFFFEF, "LB   sign-extended");
            check(dmem[3], 32'h0000BEEF, "LHU  zero-extended");
            check(dmem[4], 32'h000000EF, "LBU  zero-extended");
            check(dmem[5], 32'h12345678, "LW   second word");
        end
    endtask

    // ========================================================================
    // GROUP 5 ? Branch Instructions (BEQ BNE BLT BGE BLTU BGEU)
    // ========================================================================
    task test_branches;
        begin
            $display("\n[GROUP 5] Branch Instructions");
            clear_mem();
            // BEQ taken (x1==x2=5) -> skip imem[3], execute imem[4]
            imem[0]  = 32'h00500093; // ADDI x1,x0,5
            imem[1]  = 32'h00500113; // ADDI x2,x0,5
            imem[2]  = 32'h00208463; // BEQ  x1,x2,+8
            imem[3]  = 32'h06300193; // ADDI x3,x0,99  (skipped)
            imem[4]  = 32'h00100193; // ADDI x3,x0,1
            imem[5]  = 32'h00302023; // SW   x3,0(x0)  -> 1
            // BNE taken (x1=5 != x4=3)
            imem[6]  = 32'h00300213; // ADDI x4,x0,3
            imem[7]  = 32'h00409463; // BNE  x1,x4,+8
            imem[8]  = 32'h06300293; // ADDI x5,x0,99  (skipped)
            imem[9]  = 32'h00200293; // ADDI x5,x0,2
            imem[10] = 32'h00502223; // SW   x5,4(x0)  -> 2
            // BLT taken (x5=2 < x1=5 signed)
            imem[11] = 32'h0012C463; // BLT  x5,x1,+8
            imem[12] = 32'h06300313; // ADDI x6,x0,99  (skipped)
            imem[13] = 32'h00300313; // ADDI x6,x0,3
            imem[14] = 32'h00602423; // SW   x6,8(x0)  -> 3
            // BGE taken (x1=5 >= x5=2)
            imem[15] = 32'h0050D463; // BGE  x1,x5,+8
            imem[16] = 32'h06300393; // ADDI x7,x0,99  (skipped)
            imem[17] = 32'h00400393; // ADDI x7,x0,4
            imem[18] = 32'h00702623; // SW   x7,12(x0) -> 4
            // BLTU NOT taken (0xFFFFFFF8 is huge unsigned, NOT < 5)
            imem[19] = 32'hFF800413; // ADDI x8,x0,-8  (0xFFFFFFF8)
            imem[20] = 32'h00146463; // BLTU x8,x1,+8  (NOT taken)
            imem[21] = 32'h00500493; // ADDI x9,x0,5   (executes)
            imem[22] = 32'h00902823; // SW   x9,16(x0) -> 5
            // BGEU taken (0xFFFFFFF8 >= 5 unsigned)
            imem[23] = 32'h00147463; // BGEU x8,x1,+8  (taken)
            imem[24] = 32'h06300513; // ADDI x10,x0,99 (skipped)
            imem[25] = 32'h00600513; // ADDI x10,x0,6
            imem[26] = 32'h00A02A23; // SW   x10,20(x0)-> 6
            imem[27] = 32'h0000006F; // halt
            run_cycles(45);
            check(dmem[0], 32'd1, "BEQ  taken  (5==5)");
            check(dmem[1], 32'd2, "BNE  taken  (5!=3)");
            check(dmem[2], 32'd3, "BLT  taken  (2<5 signed)");
            check(dmem[3], 32'd4, "BGE  taken  (5>=2 signed)");
            check(dmem[4], 32'd5, "BLTU not-taken (big>=5 unsigned)");
            check(dmem[5], 32'd6, "BGEU taken  (big>=5 unsigned)");
        end
    endtask

    // ========================================================================
    // GROUP 6 ? JAL and JALR
    // ========================================================================
    task test_jumps;
        begin
            $display("\n[GROUP 6] JAL and JALR");
            clear_mem();
            // JAL x1,+8 from addr 0 -> PC=8, x1=4
            imem[0]  = 32'h008000EF; // JAL  x1, +8
            imem[1]  = 32'h06300513; // ADDI x10,x0,99  (skipped)
            imem[2]  = 32'h00100113; // ADDI x2, x0, 1  (addr 8)
            imem[3]  = 32'h00102023; // SW   x1, 0(x0)  -> dmem[0]=4
            imem[4]  = 32'h00202223; // SW   x2, 4(x0)  -> dmem[1]=1
            // JALR x4,x3,0: x3=32 -> PC=32, x4=28
            imem[5]  = 32'h02000193; // ADDI x3, x0, 32
            imem[6]  = 32'h00018267; // JALR x4, x3, 0
            imem[7]  = 32'h06300513; // skipped
            // addr 32 = imem[8]
            imem[8]  = 32'h00200293; // ADDI x5, x0, 2
            imem[9]  = 32'h00402423; // SW   x4, 8(x0)  -> dmem[2]=28
            imem[10] = 32'h00502623; // SW   x5,12(x0)  -> dmem[3]=2
            imem[11] = 32'h0000006F; // halt
            run_cycles(22);
            check(dmem[0], 32'd4,  "JAL  saves PC+4=4 in x1");
            check(dmem[1], 32'd1,  "JAL  jumps to correct addr");
            check(dmem[2], 32'd28, "JALR saves PC+4=28 in x4");
            check(dmem[3], 32'd2,  "JALR jumps to correct addr");
        end
    endtask

    // ========================================================================
    // GROUP 7 ? LUI and AUIPC
    // ========================================================================
    task test_upper_imm;
        begin
            $display("\n[GROUP 7] LUI and AUIPC");
            clear_mem();
            imem[0]  = 32'hABCDE0B7; // LUI   x1, 0xABCDE   -> 0xABCDE000
            imem[1]  = 32'h12308093; // ADDI  x1, x1, 0x123 -> 0xABCDE123
            imem[2]  = 32'h00001137; // LUI   x2, 1          -> 0x00001000
            imem[3]  = 32'h00000197; // AUIPC x3, 0    (addr=12) -> 12
            imem[4]  = 32'h00001217; // AUIPC x4, 1    (addr=16) -> 0x1010
            imem[5]  = 32'h00102023; // SW x1,  0(x0)
            imem[6]  = 32'h00202223; // SW x2,  4(x0)
            imem[7]  = 32'h00302423; // SW x3,  8(x0)
            imem[8]  = 32'h00402623; // SW x4, 12(x0)
            imem[9]  = 32'h0000006F; // halt
            run_cycles(18);
            check(dmem[0], 32'hABCDE123, "LUI+ADDI  = 0xABCDE123");
            check(dmem[1], 32'h00001000, "LUI 1     = 0x00001000");
            check(dmem[2], 32'd12,       "AUIPC pc=12 +0     = 12");
            check(dmem[3], 32'h00001010, "AUIPC pc=16 +0x1000= 0x1010");
        end
    endtask

    // ========================================================================
    // GROUP 8 ? Fibonacci Loop  (8 iterations: result=55)
    // ========================================================================
    task test_fibonacci;
        begin
            $display("\n[GROUP 8] Fibonacci Loop  (8 iters -> 55)");
            clear_mem();
            // a=x1=0, b=x2=1, count=x3=8, temp=x4
            imem[0]  = 32'h00000093; // ADDI x1,x0,0
            imem[1]  = 32'h00100113; // ADDI x2,x0,1
            imem[2]  = 32'h00900193; // ADDI x3,x0,9
            // loop addr=12
            imem[3]  = 32'h00208233; // ADD  x4,x1,x2    temp=a+b
            imem[4]  = 32'h00010093; // ADDI x1,x2,0     a=b
            imem[5]  = 32'h00020113; // ADDI x2,x4,0     b=temp
            imem[6]  = 32'hFFF18193; // ADDI x3,x3,-1    count--
            imem[7]  = 32'hFE0198E3; // BNE  x3,x0,-16   loop to addr 12
            imem[8]  = 32'h00202023; // SW   x2,0(x0)
            imem[9]  = 32'h0000006F; // halt
            run_cycles(80);
            check(dmem[0], 32'd55, "Fibonacci 9 iters = 55");
        end
    endtask

    // ========================================================================
    // GROUP 9 ? Sum 1..10 = 55
    // ========================================================================
    task test_sum_loop;
        begin
            $display("\n[GROUP 9] Sum 1 to 10 = 55");
            clear_mem();
            imem[0]  = 32'h00000093; // ADDI x1,x0,0   sum=0
            imem[1]  = 32'h00100113; // ADDI x2,x0,1   i=1
            imem[2]  = 32'h00B00193; // ADDI x3,x0,11  limit=11
            // loop addr=12
            imem[3]  = 32'h002080B3; // ADD  x1,x1,x2  sum+=i
            imem[4]  = 32'h00110113; // ADDI x2,x2,1   i++
            imem[5]  = 32'hFE314CE3; // BLT  x2,x3,-8  loop while i<11
            imem[6]  = 32'h00102023; // SW   x1,0(x0)
            imem[7]  = 32'h0000006F; // halt
            run_cycles(80);
            check(dmem[0], 32'd55, "Sum 1..10 = 55");
        end
    endtask

    // ========================================================================
    // GROUP 10 ? Array Sum (pointer-based loop)
    // ========================================================================
    task test_array_sum;
        begin
            $display("\n[GROUP 10] Array Sum  {3,1,4,1,5} = 14");
            clear_mem();
            dmem[10] = 32'd3;
            dmem[11] = 32'd1;
            dmem[12] = 32'd4;
            dmem[13] = 32'd1;
            dmem[14] = 32'd5;
            // x1=base ptr=40, x2=sum=0, x3=count=5
            imem[0]  = 32'h02800093; // ADDI x1,x0,40
            imem[1]  = 32'h00000113; // ADDI x2,x0,0
            imem[2]  = 32'h00500193; // ADDI x3,x0,5
            // loop addr=12
            imem[3]  = 32'h0000A203; // LW   x4,0(x1)
            imem[4]  = 32'h00220133; // ADD  x2,x4,x2
            imem[5]  = 32'h00408093; // ADDI x1,x1,4
            imem[6]  = 32'hFFF18193; // ADDI x3,x3,-1
            imem[7]  = 32'hFE0198E3; // BNE  x3,x0,-16
            imem[8]  = 32'h04202823; // SW   x2,80(x0)  -> dmem[20]=14
            imem[9]  = 32'h0000006F; // halt
            run_cycles(60);
            check(dmem[20], 32'd14, "Array sum {3,1,4,1,5} = 14");
        end
    endtask

    // ========================================================================
    // GROUP 11 ? Edge Cases (x0 immutable, imm limits, overflow, XORI -1)
    // ========================================================================
    task test_edge_cases;
        begin
            $display("\n[GROUP 11] Edge Cases");
            clear_mem();
            // x0 must stay 0 even when written
            imem[0]  = 32'h00500093; // ADDI x1,x0,5
            imem[1]  = 32'h00500013; // ADDI x0,x0,5   (write to x0 - must be ignored)
            imem[2]  = 32'h00002023; // SW   x0,0(x0)  -> dmem[0]=0
            // Max positive 12-bit immediate = 2047
            imem[3]  = 32'h7FF00093; // ADDI x1,x0,2047
            imem[4]  = 32'h00102223; // SW   x1,4(x0)
            // Min negative 12-bit immediate = -2048
            imem[5]  = 32'h80000093; // ADDI x1,x0,-2048
            imem[6]  = 32'h00102423; // SW   x1,8(x0)
            // XORI x,-1 = bitwise NOT
            imem[7]  = 32'h00A00093; // ADDI  x1,x0,10
            imem[8]  = 32'hFFF04093; // XORI  x1,x0,-1  -> 0xFFFFFFFF
            imem[9]  = 32'h00102623; // SW    x1,12(x0)
            // SLT equal values -> 0
            imem[10] = 32'h00700093; // ADDI x1,x0,7
            imem[11] = 32'h00700113; // ADDI x2,x0,7
            imem[12] = 32'h0020A1B3; // SLT  x3,x1,x2  -> 0
            imem[13] = 32'h00302823; // SW   x3,16(x0)
            // ADD wraps (no overflow exception in RV32I)
            imem[14] = 32'h800000B7; // LUI  x1,0x80000 -> 0x80000000
            imem[15] = 32'hFFF08093; // ADDI x1,x1,-1   -> 0x7FFFFFFF
            imem[16] = 32'h00100113; // ADDI x2,x0,1
            imem[17] = 32'h002080B3; // ADD  x1,x1,x2   -> wraps to neg
            imem[18] = 32'h00102A23; // SW   x1,20(x0)
            imem[19] = 32'h0000006F; // halt
            run_cycles(30);
            check(dmem[0], 32'd0,        "x0 hardwired to 0");
            check(dmem[1], 32'd2047,     "ADDI max imm = 2047");
            check(dmem[2], 32'hFFFFF800, "ADDI min imm = -2048");
            check(dmem[3], 32'hFFFFFFFF, "XORI -1 = bitwise NOT");
            check(dmem[4], 32'd0,        "SLT  equal operands = 0");
            check(dmem[5], 32'h80000000, "ADD  INT_MAX+1 wraps to INT_MIN");
        end
    endtask

    // ========================================================================
    // GROUP 12 ? Countdown Loop (backward branch)
    // ========================================================================
    task test_countdown;
        begin
            $display("\n[GROUP 12] Countdown  5+4+3+2+1 = 15");
            clear_mem();
            imem[0]  = 32'h00500093; // ADDI x1,x0,5
            imem[1]  = 32'h00000113; // ADDI x2,x0,0
            // loop addr=8
            imem[2]  = 32'h00110133; // ADD  x2,x2,x1
            imem[3]  = 32'hFFF08093; // ADDI x1,x1,-1
            imem[4]  = 32'hFE009CE3; // BNE  x1,x0,-8
            imem[5]  = 32'h00202023; // SW   x2,0(x0)
            imem[6]  = 32'h0000006F; // halt
            run_cycles(50);
            check(dmem[0], 32'd15, "Countdown 5+4+3+2+1 = 15");
        end
    endtask

    // ========================================================================
    // MAIN
    // ========================================================================
    initial begin
        $display("=======================================================");
        $display("   COMPREHENSIVE RV32I SINGLE-CYCLE PROCESSOR TEST");
        $display("=======================================================");
        passed = 0; failed = 0; total = 0; rst = 1; #20;

        test_r_arithmetic();
        test_r_negative();
        test_i_alu();
        test_load_store();
        test_branches();
        test_jumps();
        test_upper_imm();
        test_fibonacci();
        test_sum_loop();
        test_array_sum();
        test_edge_cases();
        test_countdown();

        $display("\n=======================================================");
        $display("  FINAL SCORE:  %0d PASSED  /  %0d FAILED  /  %0d TOTAL",
                  passed, failed, total);
        if (failed == 0)
            $display("  *** PERFECT SCORE ? ALL TESTS PASSED ***");
        else
            $display("  *** %0d FAILURE(S) ? CHECK OUTPUT ABOVE ***", failed);
        $display("=======================================================\n");
        $finish;
    end

    initial begin #1000000; $display("[TIMEOUT]"); $finish; end

endmodule