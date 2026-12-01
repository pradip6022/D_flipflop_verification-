interface dff_if(input logic clk);
logic din;
logic rst;
logic dout;
endinterface

//*******************transaction**********************
class transaction ;
    rand bit din;
    function void display(string tag);
    $display("[%0t]%s: din:%b ",$time ,tag,din);
    endfunction
endclass

//******************generator*********************88
class generator;
    mailbox #(transaction)gen2driv;
    int count;

    function new(mailbox #(transaction)gen2driv,int count);
         this.gen2driv=gen2driv;
         this.count=count;
    endfunction

    task run();
        repeat(count)begin
            transaction t=new();
            if(!t.randomize()) $error("randomize failed");
            t.display("gen");
            gen2driv.put(t);
        end
    endtask
    
endclass

//*****************driver****************8
class driver;
    virtual dff_if vif;
    mailbox #(transaction) gen2driv;
    int driven=0;

    function new(virtual dff_if vif,mailbox #(transaction)gen2driv);
        this.vif=vif;
        this.gen2driv=gen2driv;
    endfunction

    task run();
        transction t;
        forever begin
            gen2driv.get(t);
            @(negedge vif.clk);
            vif.din=t.din;
            driven++;
        end
    endtask
endclass 

module tb();
    logic clk=1'b0;
    logic exp_q;
    bit check_en=0;
    int pass_count=0;
    int fail_count=0;

    always #5 clk=~clk;
    dff_if vif(clk);
    dff dut (.clk(clk),.rst(vif.rst),.din(vif.din),.dout(vif.dout));

    always @(posedge clk or negedge vif.rst) begin
        if(!vif.rst) exp_q<=1'b0;
        else exp_q<=vif.din;

    end

    task check(string tag);
        if(vif.dout===exp_q)pass_count++;
        else begin
            fail_count++;
            $display("fail [%0t]%s: dout=%b expected=%b",$time,tag,vif.dout,exp_q);
        end
    endtask

    always @(negedge clk) if(check_en) check("clk edge");

    mailbox #(transction) gen2driv=new();
    generator gen;
    driver drv;

    initial begin
        gen=new(gen2driv,10);
        driv=new(vif,gen2driv);

        vif.rst=1'b0;
        vif.din=1'b1;
        #12 vif.rst=1'b1;
        check_en=1;

        fork
            driv.run();
        join_none

        gen.run();
        wait(driv.driven==10);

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

