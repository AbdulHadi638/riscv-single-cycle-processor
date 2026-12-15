module branch_comp (
    input  wire [31:0] A,
    input  wire [31:0] B,
    input  wire        BrUn,
    output wire        BrEq,
    output wire        BrLT
);
    assign BrEq = (A == B);
    assign BrLT = BrUn ? (A < B) : ($signed(A) < $signed(B));
endmodule
