module ahb_apb_bridge_top (
    input  wire        Hclk,
    input  wire        Hresetn,

    input  wire        Hwrite,
    input  wire        Hreadyin,
    input  wire [31:0] Haddr,
    input  wire [31:0] Hwdata,
    input  wire [1:0]  Htrans,

    input  wire [31:0] Prdata,

    output wire        Hreadyout,
    output wire [1:0]  Hresp,
    output wire [31:0] Hrdata,

    output wire        Penable,
    output wire        Pwrite,
    output wire [2:0]  Pselx,
    output wire [31:0] Paddr,
    output wire [31:0] Pwdata
);

    wire [31:0] Paddr_int;
    wire [31:0] Pwdata_int;
    wire        Pwrite_int;
    wire        valid_int;
    wire        apb_done_int;

    ahb_slave_interface AHB_SLAVE_IF (
        .Hclk       (Hclk),
        .Hresetn    (Hresetn),
        .Hwrite     (Hwrite),
        .Hreadyin   (Hreadyin),
        .Haddr      (Haddr),
        .Hwdata     (Hwdata),
        .Htrans     (Htrans),
        .Prdata     (Prdata),
        .apb_done   (apb_done_int),

        .Paddr      (Paddr_int),
        .Pwdata     (Pwdata_int),
        .Pwrite     (Pwrite_int),
        .valid      (valid_int),

        .Hrdata     (Hrdata),
        .Hreadyout  (Hreadyout),
        .Hresp      (Hresp)
    );

    apb_controller APB_CTRL (
        .Hclk       (Hclk),
        .Hresetn    (Hresetn),
        .valid      (valid_int),
        .Paddr_in   (Paddr_int),
        .Pwdata_in  (Pwdata_int),
        .Pwrite_in  (Pwrite_int),

        .Penable    (Penable),
        .Pwrite     (Pwrite),
        .Pselx      (Pselx),
        .Paddr      (Paddr),
        .Pwdata     (Pwdata),
        .apb_done   (apb_done_int)
    );

endmodule