`timescale 1ns/1ps
module tb_systolic;

parameter RA = 2, CA = 2;
parameter RB = 2, CB = 2;
parameter RO = 2, CO = 2;
localparam RN = (RA*CB > RA*CA) ? RA*CB : RA*CA;

reg clk, reset, enable;
reg [RA*16-1:0] a_rows;
reg [CB*16-1:0] b_cols;
reg [RA*CA*16-1:0] a_flat, b_flat;
reg [2:0] op;
reg signed [15:0] kk;
wire [RA*CB*32-1:0] c_mul;
wire [RA*CA*32-1:0] c_ops;
reg  [RN*32-1:0] res;

integer A [0:RA*CA-1];
integer B [0:RB*CB-1];
integer fd, r, i, j, c, t, opi, kv;

systolic_array #(.M(RA), .P(CB)) uut (
    .clk(clk), .reset(reset), .enable(enable),
    .a_rows(a_rows), .b_cols(b_cols), .c_flat(c_mul)
);

matrix_ops #(.R(RA), .C(CA)) ops (
    .op(op), .a_flat(a_flat), .b_flat(b_flat), .k(kk), .c_flat(c_ops)
);

initial begin
    clk = 0;
    forever #5 clk = ~clk;
end

initial begin
    fd = $fopen("matrix.txt", "r");
    if (fd == 0) begin
        $display("ERROR: cannot open matrix.txt");
        $finish;
    end
    r = $fscanf(fd, "%d", opi);
    r = $fscanf(fd, "%d", kv);
    for (i = 0; i < RA*CA; i = i + 1) r = $fscanf(fd, "%d", A[i]);
    for (i = 0; i < RB*CB; i = i + 1) r = $fscanf(fd, "%d", B[i]);
    $fclose(fd);

    op = opi;
    kk = kv;
    for (i = 0; i < RA*CA; i = i + 1) begin
        a_flat[i*16 +: 16] = A[i];
        b_flat[i*16 +: 16] = (i < RB*CB) ? B[i] : 0;
    end

    $dumpfile("systolic_wave.vcd");
    $dumpvars(0, tb_systolic);

    reset = 1; enable = 0; a_rows = 0; b_cols = 0;
    repeat (2) @(negedge clk);
    reset = 0;

    if (opi == 0) begin
        enable = 1;
        for (c = 1; c <= CA + RA + CB - 2; c = c + 1) begin
            @(negedge clk);
            for (i = 0; i < RA; i = i + 1) begin
                t = c - 1 - i;
                a_rows[i*16 +: 16] = (t >= 0 && t < CA) ? A[i*CA+t] : 0;
            end
            for (j = 0; j < CB; j = j + 1) begin
                t = c - 1 - j;
                b_cols[j*16 +: 16] = (t >= 0 && t < RB) ? B[t*CB+j] : 0;
            end
        end
        @(posedge clk);
        #1;
        res = c_mul;
    end else begin
        #10;
        res = c_ops;
    end

    $display("RESULTS_START");
    for (i = 0; i < RO; i = i + 1) begin
        for (j = 0; j < CO; j = j + 1)
            $write("%0d ", $signed(res[(i*CO+j)*32 +: 32]));
        $write("\n");
    end
    $display("RESULTS_END");
    $finish;
end

endmodule
