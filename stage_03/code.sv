module dff(
    input logic din,
    input logic clk,
    input logic rst,
    output logic dout
);

    always @(posedge clk or rst)begin
        if(!rst)dout<=0;
        else dout<=din;
    end
endmodule