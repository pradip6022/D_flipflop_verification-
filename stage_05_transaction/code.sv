module dff(
    input logic clk,
    input logic din,
    input logic rst,
    output logic dout

);
    always @(posedge clk or rst )begin
        if(!rst )dout<=1'b0;
        else dout<=din;
    end

endmodule