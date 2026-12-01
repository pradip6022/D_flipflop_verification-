
module dff(
    input  logic din,
    input  logic clk,
    input  logic rst,
    output logic dout
);

    // Active-low asynchronous reset
    always @(posedge clk or negedge rst) begin
        if (!rst)
            dout <= 1'b0;
        else
            dout <= din;
    end

endmodule
