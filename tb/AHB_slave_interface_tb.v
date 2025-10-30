`timescale 1ns/1ps
module AHB_slave_interface_tb();
    reg Hclk, Hresetn;
    reg Hwrite, Hreadyin;
    reg [1:0] Htrans;
    reg [31:0] Haddr, Hwdata, Prdata;
    wire valid;
    wire [31:0] Haddr1, Haddr2, Hwdata1, Hwdata2;
    wire [31:0] Hrdata;
    wire Hwritereg;
    wire [2:0] tempselx;
    wire [1:0] Hresp;

    AHB_slave_interface DUT(
        .Hclk(Hclk), .Hresetn(Hresetn), .Hwrite(Hwrite),
        .Hreadyin(Hreadyin), .Htrans(Htrans), .Haddr(Haddr),
        .Hwdata(Hwdata), .Prdata(Prdata), .valid(valid),
        .Haddr1(Haddr1), .Haddr2(Haddr2), .Hwdata1(Hwdata1),
        .Hwdata2(Hwdata2), .Hrdata(Hrdata),
        .Hwritereg(Hwritereg), .tempselx(tempselx), .Hresp(Hresp)
    );

    initial begin Hclk = 0; forever #10 Hclk = ~Hclk; end

    task reset_task;
    begin
        @(negedge Hclk) Hresetn = 1'b0;
        @(negedge Hclk) Hresetn = 1'b1;
    end
    endtask

    task in1(input a,b);
    begin
        @(negedge Hclk) Hwrite = a; Hreadyin = b;
    end
    endtask

    task in2(input [1:0] c, input [31:0] d, e, f);
    begin
        Htrans = c; Haddr = d; Hwdata = e; Prdata = f;
    end
    endtask

    initial begin
        reset_task();
        in1(1'b1, 1'b1);
        in2(2'b10, 32'h80001000, 32'h526, 32'h624);
        #100 reset_task();
        in1(1'b0, 1'b0);
        in2(2'b11, 32'h82000000, 32'h664, 32'h522);
        #600 $finish;
    end

    initial begin
        $monitor("Hclk=%b Hresetn=%b Hwrite=%b Hreadyin=%b Htrans=%b Haddr=%h Hwdata=%h Prdata=%h valid=%b Haddr1=%h Haddr2=%h Hwdata1=%h Hwdata2=%h Hrdata=%h Hwritereg=%b tempselx=%b Hresp=%b",
            Hclk,Hresetn,Hwrite,Hreadyin,Htrans,Haddr,Hwdata,Prdata,valid,Haddr1,Haddr2,Hwdata1,Hwdata2,Hrdata,Hwritereg,tempselx,Hresp);
    end
endmodule
