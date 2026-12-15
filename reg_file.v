module reg_file (
    input  wire        clk,
    input  wire        RegWEn,
    input  wire [4:0]  AddrA,
    input  wire [4:0]  AddrB,
    input  wire [4:0]  AddrD,
    input  wire [31:0] DataD,
    output wire [31:0] DataA,
    output wire [31:0] DataB
);
    reg [31:0] regs [0:31];
    integer i;

    initial
        for (i = 0; i < 32; i = i + 1)
            regs[i] = 32'h0000_0000;

    assign DataA = (AddrA == 5'd0) ? 32'h0000_0000 : regs[AddrA];
    assign DataB = (AddrB == 5'd0) ? 32'h0000_0000 : regs[AddrB];

    always @(posedge clk) begin
        if (RegWEn && AddrD != 5'd0)
            regs[AddrD] <= DataD;
    end
endmodule
