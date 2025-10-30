// Bridge top connecting AHB slave interface and APB controller
module Bridge_top(
    input  wire        Hclk,
    input  wire        Hresetn,
    input  wire        Hwrite,
    input  wire        Hreadyin,
    input  wire [1:0]  Htrans,
    input  wire [31:0] Haddr,
    input  wire [31:0] Hwdata,
    input  wire [31:0] Prdata,
    output wire        Penable,
    output wire        Pwrite,
    output wire [2:0]  Psel,
    output wire [31:0] Paddr,
    output wire [31:0] Pwdata,
    output wire [31:0] Hrdata,
    output wire [1:0]  Hresp,
    output wire        Hreadyout
);

    wire valid, Hwritereg;
    wire [31:0] Haddr1, Haddr2, Hwdata1, Hwdata2;
    wire [2:0] tempselx;

    AHB_slave_interface AHB_S (
        .Hclk(Hclk),
        .Hresetn(Hresetn),
        .Hwrite(Hwrite),
        .Hreadyin(Hreadyin),
        .Htrans(Htrans),
        .Haddr(Haddr),
        .Hwdata(Hwdata),
        .Prdata(Prdata),
        .valid(valid),
        .Haddr1(Haddr1),
        .Haddr2(Haddr2),
        .Hwdata1(Hwdata1),
        .Hwdata2(Hwdata2),
        .Hrdata(Hrdata),
        .Hwritereg(Hwritereg),
        .tempselx(tempselx),
        .Hresp(Hresp)
    );

    APB_controller APB_C (
        .Hclk(Hclk),
        .Hresetn(Hresetn),
        .Hwrite(Hwrite),
        .Haddr(Haddr),
        .Hwdata(Hwdata),
        .Prdata(Prdata),
        .valid(valid),
        .Haddr1(Haddr1),
        .Haddr2(Haddr2),
        .Hwdata1(Hwdata1),
        .Hwdata2(Hwdata2),
        .tempselx(tempselx),
        .Hwritereg(Hwritereg),
        .Penable(Penable),
        .Pwrite(Pwrite),
        .Psel(Psel),
        .Paddr(Paddr),
        .Pwdata(Pwdata),
        .Hreadyout(Hreadyout)
    );

endmodule
