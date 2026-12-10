`timescale 1ns/1ps
module tb_systolic;

parameter N = 2;

reg clk, reset, enable;
reg [N*8-1:0] a_rows, b_cols;
wire [N*N*24-1:0] c_flat;

integer A [0:N*N-1];
integer B [0:N*N-1];
integer fd, r, i, j, c, k;

systolic_array #(.N(N)) uut (
    .clk(clk), .reset(reset), .enable(enable),
    .a_rows(a_rows), .b_cols(b_cols), .c_flat(c_flat)
);

initial begin
    clk = 0;
    forever #5 clk = ~clk;
end

initial begin
    fd = $fopen("matrix.txt", "r");
    if (fd == 0) begin
        $display("ERROR: Cannot open matrix.txt");
        $finish;
    end
    for (i = 0; i < N*N; i = i + 1) r = $fscanf(fd, "%d", A[i]);
    for (i = 0; i < N*N; i = i + 1) r = $fscanf(fd, "%d", B[i]);
    $fclose(fd);

    reset = 1; enable = 0; a_rows = 0; b_cols = 0;
    repeat (2) @(negedge clk);
    reset = 0; enable = 1;

    for (c = 1; c <= 3*N-2; c = c + 1) begin
        @(negedge clk);
        for (i = 0; i < N; i = i + 1) begin
            k = c - 1 - i;
            if (k >= 0 && k < N) a_rows[i*8 +: 8] = A[i*N+k];
            else                 a_rows[i*8 +: 8] = 0;
        end
        for (j = 0; j < N; j = j + 1) begin
            k = c - 1 - j;
            if (k >= 0 && k < N) b_cols[j*8 +: 8] = B[k*N+j];
            else                 b_cols[j*8 +: 8] = 0;
        end
    end

    @(posedge clk);
    #1;

    $display("RESULTS_START");
    for (i = 0; i < N; i = i + 1) begin
        $write("Row %0d:  ", i);
        for (j = 0; j < N; j = j + 1)
            $write("%0d  ", $signed(c_flat[(i*N+j)*24 +: 24]));
        $write("\n");
    end
    $display("RESULTS_END");
    $finish;
end

endmodule
