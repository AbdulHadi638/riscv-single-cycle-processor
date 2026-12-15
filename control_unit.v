module control_unit (
    input  wire [31:0] inst,
    input  wire        BrEq,
    input  wire        BrLT,
    output reg         PCSel,
    output reg  [2:0]  ImmSel,
    output reg         RegWEn,
    output reg         BrUn,
    output reg         Asel,
    output reg         Bsel,
    output reg  [3:0]  ALUSel,
    output reg         MemRW,
    output reg  [1:0]  WBSel
);
    wire [6:0] opcode = inst[6:0];
    wire [2:0] funct3 = inst[14:12];
    wire       inst30 = inst[30];

    localparam IMM_I = 3'b000, IMM_S = 3'b001, IMM_B = 3'b010, IMM_U = 3'b011, IMM_J = 3'b100;
    localparam ADD = 4'b0000, SUB = 4'b0001, SLL = 4'b0010, SLT = 4'b0011, SLTU = 4'b0100,
               XOR = 4'b0101, SRL = 4'b0110, SRA  = 4'b0111, OR  = 4'b1000, AND  = 4'b1001,
               BSEL = 4'b1010;
    localparam WB_MEM = 2'b00, WB_ALU = 2'b01, WB_PC4 = 2'b10;

    reg [3:0] alu_op;
    always @(*) begin
        case (funct3)
            3'b000:  alu_op = ADD;
            3'b001:  alu_op = SLL;
            3'b010:  alu_op = SLT;
            3'b011:  alu_op = SLTU;
            3'b100:  alu_op = XOR;
            3'b101:  alu_op = inst30 ? SRA : SRL;
            3'b110:  alu_op = OR;
            default: alu_op = AND;
        endcase
    end

    reg taken;
    always @(*) begin
        case (funct3)
            3'b000:  taken =  BrEq;
            3'b001:  taken = ~BrEq;
            3'b100:  taken =  BrLT;
            3'b101:  taken = ~BrLT;
            3'b110:  taken =  BrLT;
            3'b111:  taken = ~BrLT;
            default: taken = 1'b0;
        endcase
    end

    always @(*) begin
        PCSel = 1'b0; ImmSel = IMM_I; RegWEn = 1'b0; BrUn = 1'b0;
        Asel  = 1'b0; Bsel   = 1'b0;  ALUSel = ADD;  MemRW = 1'b0; WBSel = WB_ALU;

        case (opcode)
            7'b0110011: begin
                RegWEn = 1'b1;
                ALUSel = (funct3 == 3'b000 && inst30) ? SUB : alu_op;
            end
            7'b0010011: begin
                RegWEn = 1'b1; Bsel = 1'b1; ImmSel = IMM_I;
                ALUSel = alu_op;
            end
            7'b0000011: begin
                RegWEn = 1'b1; Bsel = 1'b1; ImmSel = IMM_I; WBSel = WB_MEM;
            end
            7'b0100011: begin
                Bsel = 1'b1; ImmSel = IMM_S; MemRW = 1'b1;
            end
            7'b1100011: begin
                Asel = 1'b1; Bsel = 1'b1; ImmSel = IMM_B;
                BrUn = funct3[1];
                PCSel = taken;
            end
            7'b1101111: begin
                PCSel = 1'b1; RegWEn = 1'b1; Asel = 1'b1; Bsel = 1'b1;
                ImmSel = IMM_J; WBSel = WB_PC4;
            end
            7'b1100111: begin
                PCSel = 1'b1; RegWEn = 1'b1; Bsel = 1'b1;
                ImmSel = IMM_I; WBSel = WB_PC4;
            end
            7'b0110111: begin
                RegWEn = 1'b1; Bsel = 1'b1; ImmSel = IMM_U; ALUSel = BSEL;
            end
            7'b0010111: begin
                RegWEn = 1'b1; Asel = 1'b1; Bsel = 1'b1; ImmSel = IMM_U;
            end
            default: ;
        endcase
    end
endmodule
