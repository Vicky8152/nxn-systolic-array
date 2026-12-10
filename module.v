module pe (
    input clk,
    input reset,
    input enable,

    input signed [7:0] a_in,
    input signed [7:0] b_in,

    output reg signed [7:0] a_out,
    output reg signed [7:0] b_out,

    output reg signed [23:0] acc
);

always @(posedge clk) begin

    if (reset) begin
        a_out <= 0;
        b_out <= 0;
        acc   <= 0;
    end

    else begin
        // Pass input data to the next PE
        a_out <= a_in;
        b_out <= b_in;

        // Multiply and accumulate
        if (enable) begin
            acc <= acc + (a_in * b_in);
        end
    end

end

endmodule