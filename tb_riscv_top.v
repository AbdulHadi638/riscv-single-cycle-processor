module tb_riscv_top();
    reg         clk, reset;
    wire [31:0] pc, inst, alu_out, wb;
    integer     cycle, errors;

    riscv_top dut (
        .clk(clk), .reset(reset),
        .pc(pc), .inst(inst), .alu_out(alu_out), .wb(wb)
    );

    initial clk = 1'b0;
    always #5 clk = ~clk;

    task check_reg(input integer r, input [31:0] expected);
        begin
            if (dut.RF.regs[r] !== expected)
                errors = errors + 1;
        end
    endtask

    task check_mem(input [31:0] byte_addr, input [31:0] expected);
        begin
            if (dut.DMEM.mem[byte_addr[11:2]] !== expected)
                errors = errors + 1;
        end
    endtask

    task check_wb(input [31:0] at_pc, input [31:0] expected);
        begin
            if (pc === at_pc && wb !== expected)
                errors = errors + 1;
        end
    endtask

    initial begin
        errors = 0;
        cycle  = 0;

        reset = 1'b1;
        @(posedge clk); #1;
        reset = 1'b0;

        while (pc !== 32'h0000_00e0 && cycle < 100) begin
            @(posedge clk); #1;
            cycle = cycle + 1;

            check_wb(32'h58, 32'hfffffff6);
            check_wb(32'h5c, 32'h00002800);
            check_wb(32'h64, 32'h00000000);
            check_wb(32'h68, 32'h21524117);
            check_wb(32'h6c, 32'h00000fff);
            check_wb(32'h70, 32'hffffffff);
            check_wb(32'h74, 32'h0000001e);
            check_wb(32'h7c, 32'h00000001);
        end

        if (pc !== 32'h0000_00e0)
            errors = errors + 1;

        @(posedge clk); #1;

        check_reg( 0, 32'h00000000);
        check_reg( 1, 32'h0000000a); check_reg( 2, 32'h00000014); check_reg( 3, 32'h0000001e);
        check_reg( 4, 32'h0000001e); check_reg( 5, 32'h00000000); check_reg( 6, 32'h00000020);
        check_reg( 7, 32'h00000000); check_reg( 8, 32'hdeadbeef); check_reg( 9, 32'hffffffef);
        check_reg(10, 32'h000000ef); check_reg(11, 32'hffffbeef); check_reg(12, 32'h0000beef);
        check_reg(13, 32'h000000aa); check_reg(14, 32'hdeadaaef); check_reg(15, 32'h00aaaaef);
        check_reg(16, 32'h0000000d); check_reg(17, 32'hfffffffd); check_reg(18, 32'h0000109c);
        check_reg(19, 32'h00000001); check_reg(20, 32'h00000005); check_reg(21, 32'h00000007);
        check_reg(22, 32'h00000009); check_reg(23, 32'h000000d0); check_reg(24, 32'h000000d8);
        check_reg(25, 32'hdeadbee8); check_reg(26, 32'h00000002); check_reg(27, 32'h00000000);
        check_reg(28, 32'hfffffff5); check_reg(29, 32'h0000010a); check_reg(30, 32'h000000ef);
        check_reg(31, 32'h000000a0);
        check_mem(32'h00, 32'h0000001e);
        check_mem(32'h14, 32'h00aaaaef);

        #10;
        $stop;
    end
endmodule
