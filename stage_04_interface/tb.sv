// 1. Interface definition: its own block, outside tb
interface dff_if (input logic clk);
    logic rst;
    logic din;
    logic dout;
endinterface

// 2. Testbench
module tb();
    logic clk = 1'b0;
    logic exp_q;
    bit   check_en = 0;
    int   pass_count = 0, fail_count = 0;

    always #5 clk = ~clk;

    dff_if vif (clk);                       // create the bundle

    dff dut (.clk(clk),                     // connect the DUT once
             .rst(vif.rst),
             .din(vif.din),
             .dout(vif.dout));

    // reference model
    always @(posedge clk or negedge vif.rst) begin
        if (!vif.rst) exp_q <= 1'b0;
        else          exp_q <= vif.din;
    end

    // checker
    task check(string tag);
        if (vif.dout === exp_q) pass_count++;
        else begin
            fail_count++;
            $display("FAIL [%0t] %s: dout=%b expected=%b", $time, tag, vif.dout, exp_q);
        end
    endtask

    always @(negedge clk) if (check_en) check("clk edge");

    // stimulus
    initial begin
        vif.rst = 1'b0;
        vif.din = 1'b1;
        #12 vif.rst = 1'b1;
        check_en = 1;

        repeat (10) begin
            @(negedge clk);
            vif.din = $urandom_range(0, 1);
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