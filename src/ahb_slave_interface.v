module ahb_slave_interface (
    input  wire        Hclk,
    input  wire        Hresetn,

    input  wire        Hwrite,
    input  wire        Hreadyin,
    input  wire [31:0] Haddr,
    input  wire [31:0] Hwdata,
    input  wire [1:0]  Htrans,

    input  wire [31:0] Prdata,
    input  wire        apb_done,

    output reg  [31:0] Paddr,
    output reg  [31:0] Pwdata,
    output reg         Pwrite,
    output reg         valid,

    output reg  [31:0] Hrdata,
    output wire        Hreadyout,
    output wire [1:0]  Hresp
);

    assign Hresp = 2'b00;          // OKAY response
    assign Hreadyout = apb_done;   // AHB waits until APB transfer completes

    always @(posedge Hclk or negedge Hresetn) begin
        if (!Hresetn) begin
            Paddr  <= 32'b0;
            Pwdata <= 32'b0;
            Pwrite <= 1'b0;
            valid  <= 1'b0;
            Hrdata <= 32'b0;
        end else begin
            if (Hreadyin && Htrans[1]) begin
                Paddr  <= Haddr;
                Pwdata <= Hwdata;
                Pwrite <= Hwrite;
                valid  <= 1'b1;
            end else if (apb_done) begin
                valid <= 1'b0;
            end

            if (apb_done && !Pwrite) begin
                Hrdata <= Prdata;
            end
        end
    end

endmodule