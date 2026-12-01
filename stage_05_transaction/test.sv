// Code your testbench here
// or browse Examples
interface dff_if(input logic clk);
    logic rst ;
    logic din;
    logic dout;
endinterface

class transaction;
    rand bit din;

    function void display(string tag );
    $display("[%0t] %s: din=%b ",$time, tag,din);
    endfunction
endclass

module tb();
    logic clk=1'b0;
    logic exp_q;
    bit check_en=0;
    int pass_count=0;
    int fail_count=0;

    always #5clk=~clk;

    dff_if vif(clk);

    dff dut(.clk(clk),.din(vif.din),.rst(vif.rst),.dout(vif.dout));
// **************reference model***********
    always @(posedge clk or negedge vif.rst)begin
        if(!vif.rst)exp_q<=1'b0;
        else exp_q<=vif.din;
    end

// *************checker**************
    task check(string tag);
      if(vif.dout===exp_q)pass_count++;
        else begin
            fail_count++;
            $display("FAIL [%0t] %s: dout: %b expected: %b ",$time,tag,vif.dout,exp_q);

        end
    endtask
    always @(negedge clk)if(check_en)check("clk edge");

    //*****************stimulus***********************
    transaction t;

    initial begin
        vif.rst=1'b0;
        vif.din=1'b1;
        #12 vif.rst=1'b1;
        check_en=1;

        repeat(10)begin
            t=new();
            if(!t.randomize())$error("randomization failed");
            t.display("gen");
            @(negedge clk);
            vif.din=t.din;
        end

    // mid-cycle async reset
        @(negedge clk) vif.din = 1;
        #2 vif.rst = 0;
        #1 check("async reset");
        #7 vif.rst = 1;

        #20;
        $display("RESULT: %0d passed, %0d failed", pass_count, fail_count);
        if (fail_count == 0) $display("TEST PASSED");
        else                 $display("TEST FAILED");
        $finish;
    end
endmodule


/*TOOL:	xrun	25.03-s001: Started on Oct 28, 2026 at 14:27:08 EDT
xrun: 25.03-s001: (c) Copyright 1995-2025 Cadence Design Systems, Inc.
	Top level design units:
		$unit_0x67f934e9
		tb
Loading snapshot worklib.tb:sv .................... Done
SVSEED default: 1
xcelium> source /xcelium25.03/tools/xcelium/files/xmsimrc
xcelium> run
[12] gen: din=0 
[20] gen: din=0 
[30] gen: din=0 
[40] gen: din=0 
[50] gen: din=1 
[60] gen: din=1 
[70] gen: din=1 
[80] gen: din=0 
[90] gen: din=0 
[100] gen: din=0 
RESULT: 14 passed, 0 failed
TEST PASSED
Simulation complete via $finish(1) at time 150 NS + 0
./testbench.sv:73         $finish;
xcelium> exit
TOOL:	xrun	25.03*/