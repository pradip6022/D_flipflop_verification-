module tb();
    logic din;

    logic clk;
    logic rst;
    logic dout;

    dff dut(.din(din),.dout(dout),.clk(clk),.rst(rst));

    initial begin
        clk=1'b0;
        rst=1'b1;

    end
    always #5 clk=~clk;

    initial begin
        $monitor("time: %0t din: %b rst: %b dout: %b",$time,din,rst,dout);
        rst=1'b1;
        din=1'b1;
        @(posedge clk) din= 1;
        @(posedge clk) din= 1;
        @(posedge clk) din= 0;
        @(posedge clk) din= 1;
        @(posedge clk) din= 0;  
        @(posedge clk) din= 1;
        @(posedge clk) din= 0;
        @(posedge clk) din= 0;
        @(posedge clk) din= 1;
        @(posedge clk) din= 0; 
        #10 rst=1'b0;
        #15 rst=1'b1; 
        #30 $finish;

    end

endmodule