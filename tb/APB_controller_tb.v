`timescale 1ns/1ps
module APB_controller_tb();
    reg Hclk, Hresetn, Hwrite, valid, Hwritereg;
    reg [2:0] tempselx;
    reg [31:0] Haddr, Hwdata, Prdata, Haddr1, Haddr2, Hwdata1, Hwdata2;
    wire Penable, Pwrite, Hreadyout;
    wire [2:0] Psel;
    wire [31:0] Paddr, Pwdata;

    APB_controller DUT(
        .Hclk(Hclk), .Hresetn(Hresetn), .Hwrite(Hwrite), .valid(valid),
        .Hwritereg(Hwritereg), .tempselx(tempselx), .Haddr(Haddr), .Hwdata(Hwdata),
        .Prdata(Prdata), .Haddr1(Haddr1), .Haddr2(Haddr2), .Hwdata1(Hwdata1),
        .Hwdata2(Hwdata2), .Penable(Penable), .Pwrite(Pwrite), .Hreadyout(Hreadyout),
        .Psel(Psel), .Paddr(Paddr), .Pwdata(Pwdata)
    );

    initial begin Hclk = 0; forever #10 Hclk = ~Hclk; end

    task reset_task;
    begin
        @(negedge Hclk) Hresetn = 1'b0;
        @(negedge Hclk) Hresetn = 1'b1;
    end
    endtask

    task in1(input a,b,c,p,q,r);
    begin
        @(negedge Hclk) Hwrite = a; valid = b; Hwritereg = c;
        // temp signals for monitor
    end
    endtask

    task in2(input [2:0] d, input [2:0] x, input [31:0] e,f,g,h,i,j,k,y,z);
    begin
        tempselx = d; Haddr = e; Hwdata = f; Prdata = g;
        Haddr1 = h; Haddr2 = i; Hwdata1 = j; Hwdata2 = k;
    end
    endtask

    initial begin
        reset_task();
        in1(1'b1, 1'b0, 1'b1, 1'b0, 1'b1, 1'b1);
        in2(3'b001, 3'b100, 32'h82000000, 32'h554, 32'h624, 32'h552, 32'h736, 32'h225, 32'h489, 32'h378, 32'h492);
        #30
        reset_task();
        in1(1'b1, 1'b1, 1'b1, 1'b0, 1'b1, 1'b1);
        in2(3'b100, 3'b010, 32'h86000000, 32'h267, 32'h865, 32'h933, 32'h658, 32'h448, 32'h526, 32'h446, 32'h786);
        #50 $finish;
    end

    initial begin
        $monitor("Hclk=%b Hresetn=%b Hwrite=%b valid=%b Hwritereg=%b tempselx=%b Haddr=%h Hwdata=%h Prdata=%h Haddr1=%h Haddr2=%h Hwdata1=%h Hwdata2=%h Penable=%b Pwrite=%b Hreadyout=%b Psel=%b Paddr=%h Pwdata=%h",
            Hclk,Hresetn,Hwrite,valid,Hwritereg,tempselx,Haddr,Hwdata,Prdata,Haddr1,Haddr2,Hwdata1,Hwdata2,Penable,Pwrite,Hreadyout,Psel,Paddr,Pwdata);
    end
endmodule
