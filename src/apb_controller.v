module apb_controller (
    input  wire        Hclk,
    input  wire        Hresetn,

    input  wire        valid,
    input  wire [31:0] Paddr_in,
    input  wire [31:0] Pwdata_in,
    input  wire        Pwrite_in,

    output reg         Penable,
    output reg         Pwrite,
    output reg  [2:0]  Pselx,
    output reg  [31:0] Paddr,
    output reg  [31:0] Pwdata,

    output reg         apb_done
);

    parameter IDLE   = 2'b00;
    parameter SETUP  = 2'b01;
    parameter ACCESS = 2'b10;

    reg [1:0] state, next_state;

    always @(posedge Hclk or negedge Hresetn) begin
        if (!Hresetn)
            state <= IDLE;
        else
            state <= next_state;
    end

    always @(*) begin
        case (state)
            IDLE: begin
                if (valid)
                    next_state = SETUP;
                else
                    next_state = IDLE;
            end

            SETUP: begin
                next_state = ACCESS;
            end

            ACCESS: begin
                next_state = IDLE;
            end

            default: begin
                next_state = IDLE;
            end
        endcase
    end

    always @(posedge Hclk or negedge Hresetn) begin
        if (!Hresetn) begin
            Penable  <= 1'b0;
            Pwrite   <= 1'b0;
            Pselx    <= 3'b000;
            Paddr    <= 32'b0;
            Pwdata   <= 32'b0;
            apb_done <= 1'b0;
        end else begin
            case (next_state)
                IDLE: begin
                    Penable  <= 1'b0;
                    Pselx    <= 3'b000;
                    apb_done <= 1'b0;
                end

                SETUP: begin
                    Penable  <= 1'b0;
                    Pselx    <= 3'b001;
                    Paddr    <= Paddr_in;
                    Pwdata   <= Pwdata_in;
                    Pwrite   <= Pwrite_in;
                    apb_done <= 1'b0;
                end

                ACCESS: begin
                    Penable  <= 1'b1;
                    Pselx    <= 3'b001;
                    apb_done <= 1'b1;
                end

                default: begin
                    Penable  <= 1'b0;
                    Pselx    <= 3'b000;
                    apb_done <= 1'b0;
                end
            endcase
        end
    end

endmodule