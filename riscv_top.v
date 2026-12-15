module riscv_top (
    input  wire        clk,
    input  wire        reset,
    output wire [31:0] pc,
    output wire [31:0] inst,
    output wire [31:0] alu_out,
    output wire [31:0] wb
);
    wire [31:0] pc4, DataA, DataB, Imm, A, B, mem;
    wire        BrEq, BrLT;

    wire        PCSel, RegWEn, BrUn, Asel, Bsel, MemRW;
    wire [2:0]  ImmSel;
    wire [3:0]  ALUSel;
    wire [1:0]  WBSel;

    program_counter PC (
        .clk(clk), .reset(reset), .PCSel(PCSel), .alu(alu_out),
        .pc(pc), .pc4(pc4)
    );

    imem IMEM (
        .addr(pc), .inst(inst)
    );

    reg_file RF (
        .clk(clk), .RegWEn(RegWEn),
        .AddrA(inst[19:15]), .AddrB(inst[24:20]), .AddrD(inst[11:7]),
        .DataD(wb), .DataA(DataA), .DataB(DataB)
    );

    imm_gen IG (
        .inst(inst[31:7]), .ImmSel(ImmSel), .Imm(Imm)
    );

    branch_comp BC (
        .A(DataA), .B(DataB), .BrUn(BrUn), .BrEq(BrEq), .BrLT(BrLT)
    );

    assign A = Asel ? pc  : DataA;
    assign B = Bsel ? Imm : DataB;

    alu ALU (
        .A(A), .B(B), .ALUSel(ALUSel), .result(alu_out)
    );

    dmem DMEM (
        .clk(clk), .MemRW(MemRW), .funct3(inst[14:12]),
        .addr(alu_out), .DataW(DataB), .DataR(mem)
    );

    assign wb = (WBSel == 2'b00) ? mem :
                (WBSel == 2'b01) ? alu_out : pc4;

    control_unit CU (
        .inst(inst), .BrEq(BrEq), .BrLT(BrLT),
        .PCSel(PCSel), .ImmSel(ImmSel), .RegWEn(RegWEn), .BrUn(BrUn),
        .Asel(Asel), .Bsel(Bsel), .ALUSel(ALUSel), .MemRW(MemRW), .WBSel(WBSel)
    );
endmodule
