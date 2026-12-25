module pe (
    input clk,
    input reset,
    input enable,

    input signed [15:0] a_in,
    input signed [15:0] b_in,

    output reg signed [15:0] a_out,
    output reg signed [15:0] b_out,

    output reg signed [31:0] acc
);

always @(posedge clk) begin
    if (reset) begin
        a_out <= 0;
        b_out <= 0;
        acc   <= 0;
    end
    else begin
        a_out <= a_in;
        b_out <= b_in;

        if (enable)
            acc <= acc + (a_in * b_in);
    end
end

endmodule
