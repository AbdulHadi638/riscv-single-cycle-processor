module imm_gen (
    input  wire [31:7] inst,
    input  wire [2:0]  ImmSel,
    output reg  [31:0] Imm
);
    always @(*) begin
        case (ImmSel)
            3'b000: Imm = {{20{inst[31]}}, inst[31:20]};
            3'b001: Imm = {{20{inst[31]}}, inst[31:25], inst[11:7]};
            3'b010: Imm = {{19{inst[31]}}, inst[31], inst[7], inst[30:25], inst[11:8], 1'b0};
            3'b011: Imm = {inst[31:12], 12'b0};
            3'b100: Imm = {{11{inst[31]}}, inst[31], inst[19:12], inst[20], inst[30:21], 1'b0};
            default: Imm = 32'h0000_0000;
        endcase
    end
endmodule
