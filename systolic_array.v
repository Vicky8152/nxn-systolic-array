module systolic_array #(parameter N = 2) (
    input clk,
    input reset,
    input enable,
    input [N*8-1:0] a_rows,
    input [N*8-1:0] b_cols,
    output [N*N*24-1:0] c_flat
);

wire [N*(N+1)*8-1:0] a_bus;
wire [(N+1)*N*8-1:0] b_bus;

genvar i, j;
generate
    for (i = 0; i < N; i = i + 1) begin : feed
        assign a_bus[(i*(N+1))*8 +: 8] = a_rows[i*8 +: 8];
        assign b_bus[i*8 +: 8]         = b_cols[i*8 +: 8];
    end
    for (i = 0; i < N; i = i + 1) begin : row
        for (j = 0; j < N; j = j + 1) begin : col
            pe PE (
                .clk(clk), .reset(reset), .enable(enable),
                .a_in (a_bus[(i*(N+1)+j)*8 +: 8]),
                .b_in (b_bus[(i*N+j)*8 +: 8]),
                .a_out(a_bus[(i*(N+1)+j+1)*8 +: 8]),
                .b_out(b_bus[((i+1)*N+j)*8 +: 8]),
                .acc  (c_flat[(i*N+j)*24 +: 24])
            );
        end
    end
endgenerate

endmodule
