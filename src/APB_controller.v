// Cleaned APB Controller (from PDF)
module APB_controller(
    input  wire        Hclk,
    input  wire        Hresetn,
    input  wire        Hwrite,
    input  wire [31:0] Haddr,
    input  wire [31:0] Hwdata,
    input  wire [31:0] Prdata,
    input  wire        valid,
    input  wire [31:0] Haddr1,
    input  wire [31:0] Haddr2,
    input  wire [31:0] Hwdata1,
    input  wire [31:0] Hwdata2,
    input  wire [2:0]  tempselx,
    input  wire        Hwritereg,
    output reg         Penable,
    output reg         Pwrite,
    output reg         Hreadyout,
    output reg  [2:0]  Psel,
    output reg  [31:0] Paddr,
    output reg  [31:0] Pwdata
);

    // Internal temps
    reg [31:0] Paddr_temp, Pwdata_temp;
    reg [2:0]  Psel_temp;
    reg        Pwrite_temp, Penable_temp, Hreadyout_temp;

    // State encoding
    parameter ST_IDLE     = 3'b000;
    parameter ST_WWAIT    = 3'b001;
    parameter ST_READ     = 3'b010;
    parameter ST_WRITE    = 3'b011;
    parameter ST_WRITEP   = 3'b100;
    parameter ST_RENABLE  = 3'b101;
    parameter ST_WENABLE  = 3'b110;
    parameter ST_WENABLEP = 3'b111;

    reg [2:0] PS, NS;

    // State register
    always @(posedge Hclk or negedge Hresetn) begin
        if (!Hresetn) PS <= ST_IDLE;
        else          PS <= NS;
    end

    // Next-state logic
    always @(*) begin
        NS = ST_IDLE;
        case (PS)
            ST_IDLE: begin
                if (valid && Hwrite) NS = ST_WWAIT;
                else if (valid && !Hwrite) NS = ST_READ;
                else NS = ST_IDLE;
            end
            ST_WWAIT: NS = (valid) ? ST_WRITEP : ST_WRITE;
            ST_READ:  NS = ST_RENABLE;
            ST_WRITE: NS = (valid) ? ST_WENABLEP : ST_WENABLE;
            ST_WRITEP: NS = ST_WENABLEP;
            ST_RENABLE: begin
                if (valid && !Hwrite) NS = ST_READ;
                else if (valid && Hwrite) NS = ST_WWAIT;
                else NS = ST_IDLE;
            end
            ST_WENABLE: begin
                if (valid && !Hwrite) NS = ST_READ;
                else if (valid && Hwrite) NS = ST_WWAIT;
                else NS = ST_IDLE;
            end
            ST_WENABLEP: begin
                if (!valid && Hwritereg) NS = ST_WRITE;
                else if (valid && Hwritereg) NS = ST_WRITEP;
                else NS = ST_READ;
            end
            default: NS = ST_IDLE;
        endcase
    end

    // Output logic (registered temporaries, then assigned to outputs)
    always @(*) begin
        // Default temps
        Paddr_temp      = 32'b0;
        Pwdata_temp     = 32'b0;
        Psel_temp       = 3'b000;
        Pwrite_temp     = 1'b0;
        Penable_temp    = 1'b0;
        Hreadyout_temp  = 1'b1;

        case (PS)
            ST_IDLE: begin
                if (valid && Hwrite) begin
                    Psel_temp      = 3'b000;
                    Penable_temp   = 1'b0;
                    Hreadyout_temp = 1'b1;
                end else if (valid && !Hwrite) begin
                    Paddr_temp     = Haddr;
                    Pwrite_temp    = Hwrite;
                    Psel_temp      = tempselx;
                    Penable_temp   = 1'b0;
                    Hreadyout_temp = 1'b0;
                end else begin
                    Psel_temp      = 3'b000;
                    Penable_temp   = 1'b0;
                    Hreadyout_temp = 1'b1;
                end
            end
            ST_WWAIT: begin
                Paddr_temp    = Haddr;
                Pwrite_temp   = 1'b1;
                Psel_temp     = tempselx;
                Penable_temp  = 1'b0;
                Pwdata_temp   = Hwdata;
                Hreadyout_temp= 1'b0;
            end
            ST_READ: begin
                Penable_temp   = 1'b1;
                Hreadyout_temp = 1'b1;
            end
            ST_WRITE: begin
                Penable_temp   = 1'b1;
                Hreadyout_temp = 1'b1;
            end
            ST_WRITEP: begin
                Penable_temp   = 1'b1;
                Hreadyout_temp = 1'b1;
            end
            ST_RENABLE: begin
                if (valid && ~Hwrite) begin
                    Paddr_temp     = Haddr;
                    Pwrite_temp    = Hwrite;
                    Psel_temp      = tempselx;
                    Penable_temp   = 1'b0;
                    Hreadyout_temp = 1'b0;
                end else if (valid && Hwrite) begin
                    Psel_temp      = 3'b000;
                    Penable_temp   = 1'b0;
                    Hreadyout_temp = 1'b1;
                end else begin
                    Psel_temp      = 3'b000;
                    Penable_temp   = 1'b0;
                    Hreadyout_temp = 1'b1;
                end
            end
            ST_WENABLEP: begin
                Paddr_temp     = Haddr;
                Pwrite_temp    = Hwrite;
                Psel_temp      = tempselx;
                Pwdata_temp    = Hwdata;
                Penable_temp   = 1'b0;
                Hreadyout_temp = 1'b0;
            end
            ST_WENABLE: begin
                Psel_temp      = 3'b000;
                Penable_temp   = 1'b0;
                Hreadyout_temp = 1'b0;
            end
            default: begin
                Psel_temp      = 3'b000;
                Penable_temp   = 1'b0;
                Hreadyout_temp = 1'b1;
            end
        endcase
    end

    // Register outputs
    always @(posedge Hclk or negedge Hresetn) begin
        if (!Hresetn) begin
            Paddr    <= 32'b0;
            Pwdata   <= 32'b0;
            Pwrite   <= 1'b0;
            Penable  <= 1'b0;
            Psel     <= 3'b000;
            Hreadyout<= 1'b0;
        end else begin
            Paddr    <= Paddr_temp;
            Pwdata   <= Pwdata_temp;
            Pwrite   <= Pwrite_temp;
            Penable  <= Penable_temp;
            Psel     <= Psel_temp;
            Hreadyout<= Hreadyout_temp;
        end
    end

endmodule
