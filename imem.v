module imem (
    input  wire [31:0] addr,
    output wire [31:0] inst
);
    reg [31:0] rom [0:1023];
    integer i;

    initial begin
        for (i = 0; i < 1024; i = i + 1)
            rom[i] = 32'h0000_0000;
        $readmemh("program.hex", rom);
    end

    assign inst = rom[addr[11:2]];
endmodule
