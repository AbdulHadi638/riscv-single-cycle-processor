module program_counter (
    input  wire        clk,
    input  wire        reset,
    input  wire        PCSel,
    input  wire [31:0] alu,
    output reg  [31:0] pc,
    output wire [31:0] pc4
);
    assign pc4 = pc + 32'd4;

    always @(posedge clk or posedge reset) begin
        if (reset)
            pc <= 32'h0000_0000;
        else if (PCSel)
            pc <= {alu[31:1], 1'b0};
        else
            pc <= pc4;
    end
endmodule
