`timescale 1ns/1ps
module top_tb();
    reg Hclk, Hresetn;
    wire [31:0] Haddr, Hwdata, Hrdata, Paddr, Pwdata, Pwdata_out, Paddr_out, Prdata;
    wire [1:0] Hresp, Htrans;
    wire [2:0] temp_selx, Psel, Psel_out;
    wire Hreadyout, Hwrite, Hreadyin, Penable, Pwrite, Penable_out, Pwrite_out;

    // Instantiate AHB master (procedural)
    AHB_Master ahb(
        .Hclk(Hclk), .Hresetn(Hresetn), .Hreadyout(Hreadyout), .Hrdata(Hrdata),
        .Haddr(Haddr), .Hwdata(Hwdata), .Hwrite(Hwrite), .Hreadyin(Hreadyin), .Htrans(Htrans)
    );

    // APB peripheral model
    APB_interface apb(
        .Penable(Penable), .Pwrite(Pwrite), .Psel(Psel), .Paddr(Paddr), .Pwdata(Pwdata),
        .Penable_out(Penable_out), .Pwrite_out(Pwrite_out), .Psel_out(Psel_out),
        .Paddr_out(Paddr_out), .Pwdata_out(Pwdata_out), .Prdata(Prdata)
    );

    // Bridge top instance
    Bridge_top bridge(
        .Hclk(Hclk), .Hresetn(Hresetn), .Hwrite(Hwrite), .Hreadyin(Hreadyin),
        .Htrans(Htrans), .Haddr(Haddr), .Hwdata(Hwdata), .Prdata(Prdata),
        .Penable(Penable), .Pwrite(Pwrite), .Psel(Psel), .Paddr(Paddr), .Pwdata(Pwdata),
        .Hrdata(Hrdata), .Hresp(Hresp), .Hreadyout(Hreadyout)
    );

    initial begin Hclk = 0; forever #10 Hclk = ~Hclk; end

    task reset_task;
    begin
        @(negedge Hclk) Hresetn = 1'b0;
        @(negedge Hclk) Hresetn = 1'b1;
    end
    endtask

    initial begin
        reset_task();
        // Use the AHB_Master tasks to stimulus the bridge
        ahb.single_write();
        #10 ahb.burst_write();
        #10 ahb.single_write();
        #10 $finish;
    end

    initial begin
        $monitor("Hclk=%b Hresetn=%b Haddr=%h Hwdata=%h Hrdata=%h Paddr=%h Pwdata=%h Hresp=%b Hreadyout=%b",
            Hclk,Hresetn,Haddr,Hwdata,Hrdata,Paddr,Pwdata,Hresp,Hreadyout);
    end

endmodule
