// M rows of PEs, P columns of PEs. Result is M x P.
module systolic_array #(parameter M = 2, parameter P = 2) (
    input clk,
    input reset,
    input enable,
    input  [M*16-1:0]   a_rows,
    input  [P*16-1:0]   b_cols,
    output [M*P*32-1:0] c_flat
);

wire [M*(P+1)*16-1:0] a_bus;
wire [(M+1)*P*16-1:0] b_bus;

genvar i, j;
generate
    for (i = 0; i < M; i = i + 1) begin : feed_a
        assign a_bus[(i*(P+1))*16 +: 16] = a_rows[i*16 +: 16];
    end
    for (j = 0; j < P; j = j + 1) begin : feed_b
        assign b_bus[j*16 +: 16] = b_cols[j*16 +: 16];
    end
    for (i = 0; i < M; i = i + 1) begin : row
        for (j = 0; j < P; j = j + 1) begin : col
            pe PE (
                .clk(clk), .reset(reset), .enable(enable),
                .a_in (a_bus[(i*(P+1)+j)*16 +: 16]),
                .b_in (b_bus[(i*P+j)*16 +: 16]),
                .a_out(a_bus[(i*(P+1)+j+1)*16 +: 16]),
                .b_out(b_bus[((i+1)*P+j)*16 +: 16]),
                .acc  (c_flat[(i*P+j)*32 +: 32])
            );
        end
    end
endgenerate

endmodule
