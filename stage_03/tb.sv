module tb();
    logic din;

    logic clk;
    logic rst;
    logic dout;
    logic exp_q;
    int pass_count=0,fail_count=0;

    dff dut(.din(din),.dout(dout),.clk(clk),.rst(rst));

    initial begin
        clk=1'b0;
        
    end
    always #5 clk=~clk;

    always @(posedge clk or negedge rst)begin
        if(!rst)exp_q<=1'b0;
        else exp_q<=din;
    end

    task check(string tag);
      if(dout==exp_q)begin
            pass_count++;
        end
        else begin
            fail_count++;
            $display("fail [%0t]%s: dout=%b expected=%b", $time ,tag ,dout,exp_q);
        end

    endtask

    always @(negedge clk) check("clk edge ");

    initial begin
        rst=1'b0;
        din=1'b1;
        #12 rst=1'b1;
        @(negedge clk) din= 1;
        @(negedge clk) din= 1;
        @(negedge clk) din= 0;
        @(negedge clk) din= 1;
        @(negedge clk) din= 0;  
        @(negedge clk) din= 1;
        @(negedge clk) din= 0;
        @(negedge clk) din= 0;
        @(negedge clk) din= 1;
        @(negedge clk) din= 0; 
	#2 rst = 0;
    #1 check("async reset");
    #7 rst = 1;

    #20;
    $display("RESULT: %0d passed, %0d failed", pass_count, fail_count);
    if (fail_count == 0) $display("TEST PASSED");
    else               $display("TEST FAILED"); 
        #30 $finish;

    end

endmodule