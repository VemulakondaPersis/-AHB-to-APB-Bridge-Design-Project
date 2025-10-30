`timescale 1ns/1ps
module Bridge_top_tb();
    reg Hclk, Hresetn, Hwrite, Hreadyin;
    reg [1:0] Htrans;
    reg [31:0] Haddr, Hwdata, Prdata;
    wire Penable, Pwrite, Hreadyout;
    wire [2:0] Psel;
    wire [31:0] Paddr, Pwdata;
    wire [31:0] Hrdata;
    wire [1:0] Hresp;

    Bridge_top DUT(
        .Hclk(Hclk), .Hresetn(Hresetn), .Hwrite(Hwrite), .Hreadyin(Hreadyin),
        .Htrans(Htrans), .Haddr(Haddr), .Hwdata(Hwdata), .Prdata(Prdata),
        .Penable(Penable), .Pwrite(Pwrite), .Psel(Psel), .Paddr(Paddr), .Pwdata(Pwdata),
        .Hrdata(Hrdata), .Hresp(Hresp), .Hreadyout(Hreadyout)
    );

    initial begin Hclk = 0; forever #10 Hclk = ~Hclk; end

    task reset_task;
    begin
        @(posedge Hclk) Hresetn = 1'b1;
        @(posedge Hclk) Hresetn = 1'b0;
    end
    endtask

    task in1(input a,b);
    begin
        Hwrite = a; Hreadyin = b;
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
        in2(2'b10, 32'h82000000, 32'h557, 32'h928);
        #40 reset_task();
        in1(1'b0, 1'b1);
        in2(2'b11, 32'h86000000, 32'h995, 32'h386);
        #90 $finish;
    end

    initial begin
        $monitor("Hclk=%b Hresetn=%b Hwrite=%b Hreadyin=%b Htrans=%b Haddr=%h Hwdata=%h Prdata=%h Penable=%b Pwrite=%b Psel=%b Paddr=%h Pwdata=%h Hrdata=%h Hresp=%b Hreadyout=%b",
            Hclk,Hresetn,Hwrite,Hreadyin,Htrans,Haddr,Hwdata,Prdata,Penable,Pwrite,Psel,Paddr,Pwdata,Hrdata,Hresp,Hreadyout);
    end
endmodule
