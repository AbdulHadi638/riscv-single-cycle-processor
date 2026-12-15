module dmem (
    input  wire        clk,
    input  wire        MemRW,
    input  wire [2:0]  funct3,
    input  wire [31:0] addr,
    input  wire [31:0] DataW,
    output reg  [31:0] DataR
);
    reg [31:0] mem [0:1023];
    integer i;

    initial
        for (i = 0; i < 1024; i = i + 1)
            mem[i] = 32'h0000_0000;

    wire [31:0] word  = mem[addr[11:2]];
    wire [4:0]  shamt = {addr[1:0], 3'b000};
    wire [31:0] rdata = word >> shamt;

    always @(*) begin
        case (funct3)
            3'b000:  DataR = {{24{rdata[7]}},  rdata[7:0]};
            3'b001:  DataR = {{16{rdata[15]}}, rdata[15:0]};
            3'b100:  DataR = {24'b0, rdata[7:0]};
            3'b101:  DataR = {16'b0, rdata[15:0]};
            default: DataR = word;
        endcase
    end

    reg [31:0] mask;
    always @(*) begin
        case (funct3[1:0])
            2'b00:   mask = 32'h0000_00FF << shamt;
            2'b01:   mask = 32'h0000_FFFF << shamt;
            default: mask = 32'hFFFF_FFFF;
        endcase
    end

    always @(posedge clk) begin
        if (MemRW)
            mem[addr[11:2]] <= (word & ~mask) | ((DataW << shamt) & mask);
    end
endmodule
