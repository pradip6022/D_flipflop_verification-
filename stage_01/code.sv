module dff(
    input logic in,
    input logic clk,
    output logic out
);

always @(posedge clk) begin
    out<=in;
    
end
endmodule