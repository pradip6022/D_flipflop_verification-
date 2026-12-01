module tb();
    logic clk;
    logic in;
    logic out;

    dff dut(.clk(clk),.in(in),.out(out));
    initial begin
        clk=0;
    end
    always #5 clk=~clk;

    initial begin
        $monitor("time: %0t clk: %b in: %b out: %b",$time,clk,in,out);
    

    in=0;  
    @(posedge clk)in=0;
    @(posedge clk)in=1;
    @(posedge clk)in=1;
    @(posedge clk)in=0;
    @(posedge clk)in=1;    
    @(posedge clk)in=0; 

    #10 $finish;
    end   
endmodule