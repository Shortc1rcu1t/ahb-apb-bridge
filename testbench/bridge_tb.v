`timescale 1ns/1ps

module bridge_tb;

    // ── Testbench drives these ────────────────────────────────
    reg        Hclk, Hresetn;
    reg        Hwrite, Hreadyin;
    reg [31:0] Haddr, Hwdata, Prdata;
    reg [1:0]  Htrans;

    // ── DUT drives these ──────────────────────────────────────
    wire        Hreadyout;
    wire [1:0]  Hresp;
    wire [31:0] Hrdata;
    wire        Penable, Pwrite;
    wire [2:0]  Pselx;
    wire [31:0] Paddr, Pwdata;

    // ── Instantiate your top module ───────────────────────────
    ahb_apb_bridge_top DUT (
        .Hclk      (Hclk),
        .Hresetn   (Hresetn),
        .Hwrite    (Hwrite),
        .Hreadyin  (Hreadyin),
        .Haddr     (Haddr),
        .Hwdata    (Hwdata),
        .Htrans    (Htrans),
        .Prdata    (Prdata),
        .Hreadyout (Hreadyout),
        .Hresp     (Hresp),
        .Hrdata    (Hrdata),
        .Penable   (Penable),
        .Pwrite    (Pwrite),
        .Pselx     (Pselx),
        .Paddr     (Paddr),
        .Pwdata    (Pwdata)
    );

    // ── Clock: 20ns period ────────────────────────────────────
    initial Hclk = 0;
    always #10 Hclk = ~Hclk;

    // ── VCD dump ─────────────────────────────────────────────
    initial begin
        $dumpfile("sim/bridge.vcd");
        $dumpvars(0, bridge_tb);
    end

    // ─────────────────────────────────────────────────────────
    // TASK 1 — Single Write
    // AHB address phase then data phase, APB runs SETUP→ACCESS
    // ─────────────────────────────────────────────────────────
    task single_write;
        input [31:0] addr;
        input [31:0] data;
        begin
            @(posedge Hclk); #1;
            Hwrite   = 1'b1;
            Htrans   = 2'b10;       // NONSEQ
            Hreadyin = 1'b1;
            Haddr    = addr;

            @(posedge Hclk); #1;
            Hwdata = data;
            Htrans = 2'b00;         // IDLE

            // Wait for APB SETUP + ACCESS cycles to finish
            repeat(5) @(posedge Hclk); #1;
            Hwrite = 1'b0;
        end
    endtask

    // ─────────────────────────────────────────────────────────
    // TASK 2 — Single Read
    // Prdata simulates what the peripheral sends back
    // ─────────────────────────────────────────────────────────
    task single_read;
        input [31:0] addr;
        begin
            @(posedge Hclk); #1;
            Hwrite   = 1'b0;
            Htrans   = 2'b10;           // NONSEQ
            Hreadyin = 1'b1;
            Haddr    = addr;
            Prdata   = 32'hDEAD_BEEF;  // peripheral response

            @(posedge Hclk); #1;
            Htrans = 2'b00;             // IDLE

            repeat(5) @(posedge Hclk); #1;
            Prdata = 32'h0;
        end
    endtask

    // ─────────────────────────────────────────────────────────
    // TASK 3 — Burst Write (4 beats)
    // First beat NONSEQ, remaining beats SEQ
    // ─────────────────────────────────────────────────────────
    task burst_write;
        input [31:0] start_addr;
        integer i;
        begin
            // Beat 0: NONSEQ
            @(posedge Hclk); #1;
            Hwrite   = 1'b1;
            Htrans   = 2'b10;           // NONSEQ
            Hreadyin = 1'b1;
            Haddr    = start_addr;
            Hwdata   = 32'hBB00_0001;

            // Beats 1-3: SEQ
            for (i = 1; i < 4; i = i + 1) begin
                @(posedge Hclk); #1;
                Htrans = 2'b11;                     // SEQ
                Haddr  = start_addr + (i * 4);
                Hwdata = 32'hBB00_0000 + i;
            end

            // End burst
            @(posedge Hclk); #1;
            Htrans = 2'b00;             // IDLE
            repeat(5) @(posedge Hclk); #1;
            Hwrite = 1'b0;
        end
    endtask

    // ─────────────────────────────────────────────────────────
    // MAIN STIMULUS
    // ─────────────────────────────────────────────────────────
    initial begin
        // Safe initial values
        Hresetn  = 1'b0;
        Hwrite   = 1'b0;
        Htrans   = 2'b00;
        Hreadyin = 1'b0;
        Haddr    = 32'h0;
        Hwdata   = 32'h0;
        Prdata   = 32'h0;

        // Hold reset for 3 cycles
        repeat(3) @(posedge Hclk); #1;
        Hresetn  = 1'b1;
        Hreadyin = 1'b1;
        repeat(2) @(posedge Hclk);

        // ── TEST 1 ────────────────────────────────────────────
        $display("[%0t ns] ===== Single Write =====", $time);
        single_write(32'h8000_0000, 32'hA5A5_A5A5);
        repeat(3) @(posedge Hclk);

        // ── TEST 2 ────────────────────────────────────────────
        $display("[%0t ns] ===== Single Read  =====", $time);
        single_read(32'h8000_0004);
        repeat(3) @(posedge Hclk);

        // ── TEST 3 ────────────────────────────────────────────
        $display("[%0t ns] ===== Burst Write  =====", $time);
        burst_write(32'h8000_0010);
        repeat(5) @(posedge Hclk);

        $display("[%0t ns] Simulation complete.", $time);
        $finish;
    end

endmodule