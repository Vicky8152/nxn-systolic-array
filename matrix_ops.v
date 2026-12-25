// Element-wise operations on an R x C matrix A (and B for + and -)
module matrix_ops #(parameter R = 2, parameter C = 2) (
    input [2:0] op,
    input [R*C*16-1:0] a_flat,
    input [R*C*16-1:0] b_flat,
    input signed [15:0] k,
    output reg [R*C*32-1:0] c_flat
);

integer i, j;
reg signed [15:0] av, bv;

always @(*) begin
    c_flat = 0;
    for (i = 0; i < R; i = i + 1) begin
        for (j = 0; j < C; j = j + 1) begin
            av = a_flat[(i*C+j)*16 +: 16];
            bv = b_flat[(i*C+j)*16 +: 16];
            case (op)
                3'd1: c_flat[(i*C+j)*32 +: 32] = av + bv;
                3'd2: c_flat[(i*C+j)*32 +: 32] = av - bv;
                3'd3: c_flat[(i*C+j)*32 +: 32] = av * k;
                3'd4: c_flat[(j*R+i)*32 +: 32] = av;
                default: ;
            endcase
        end
    end
end

endmodule
