
module tb();

    logic din, clk, rst;
    logic dout, exp_q;

    int pass_count = 0;
    int fail_count = 0;

    // DUT instantiation
    dff dut (
        .din  (din),
        .dout (dout),
        .clk  (clk),
        .rst  (rst)
    );

    // Clock generation
    initial clk = 1'b0;
    always #5 clk = ~clk;

    // Reference model
    always @(posedge clk or negedge rst) begin
        if (!rst)
            exp_q <= 1'b0;
        else
            exp_q <= din;
    end

    // Output checking task
    task check(input string tag);
        if (dout === exp_q) begin
            pass_count++;
        end
        else begin
            fail_count++;
            $display(
                "FAIL [%0t] %s: dout=%b expected=%b",
                $time, tag, dout, exp_q
            );
        end
    endtask

    // Check output at falling clock edge
    always @(negedge clk)
        check("clk edge");

    // Test stimulus
    initial begin

        // Initial conditions
        rst = 1'b0;
        din = 1'b1;

        #12 rst = 1'b1;

        // Apply different input patterns
        @(negedge clk) din = 1'b1;
        @(negedge clk) din = 1'b1;
        @(negedge clk) din = 1'b0;
        @(negedge clk) din = 1'b1;
        @(negedge clk) din = 1'b0;
        @(negedge clk) din = 1'b1;
        @(negedge clk) din = 1'b0;
        @(negedge clk) din = 1'b0;
        @(negedge clk) din = 1'b1;
        @(negedge clk) din = 1'b0;

        // Mid-cycle asynchronous reset test
        @(negedge clk) din = 1'b1;

        #2 rst = 1'b0;
        #1 check("async reset");

        #7 rst = 1'b1;

        // Allow simulation to continue
        #20;

        // Final result
        $display("--------------------------------");
        $display("RESULT: %0d passed, %0d failed",
                 pass_count, fail_count);

        if (fail_count == 0)
            $display("TEST PASSED");
        else
            $display("TEST FAILED");

        $display("--------------------------------");

        $finish;
    end

endmodule
