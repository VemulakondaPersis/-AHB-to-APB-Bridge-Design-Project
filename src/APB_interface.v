// Simple APB interface/peripheral model returning random read data
module APB_interface(
    input  wire        Penable,
    input  wire        Pwrite,
    input  wire [2:0]  Psel,
    input  wire [31:0] Paddr,
    input  wire [31:0] Pwdata,
    output wire        Penable_out,
    output wire        Pwrite_out,
    output wire [2:0]  Psel_out,
    output wire [31:0] Paddr_out,
    output wire [31:0] Pwdata_out,
    output reg  [31:0] Prdata
);
    assign Penable_out  = Penable;
    assign Pwrite_out   = Pwrite;
    assign Psel_out     = Psel;
    assign Paddr_out    = Paddr;
    assign Pwdata_out   = Pwdata;

    always @(*) begin
        if (Penable && ~Pwrite) Prdata = {$random} % 256;
        else                    Prdata = 32'b0;
    end

endmodule
