// =============================================================================
// Testbench   : tb_booth_mult_core.v
// Description : Self-Checking Testbench for booth_mult_core (Radix-4 Booth)
//               Covers directed basic ops, signed edge cases, mid-run reset,
//               and pseudo-random verification vectors.
// Author      : Nizham Faris Hasbillah
// NIM         : 101032400142
// Lecturer    : [HBQ]
// Institution : S1 Teknik Komputer, Telkom University
// =============================================================================

`timescale 1ns/1ps

module tb_booth_mult_core;

    localparam integer WIDTH = 8;
    localparam integer CLK_PERIOD = 10; // 100 MHz

    reg                         clk;
    reg                         rst_n;
    reg                         start;
    reg  signed [WIDTH-1:0]     a;
    reg  signed [WIDTH-1:0]     b;
    wire signed [2*WIDTH-1:0]   product;
    wire                        valid;
    wire                        busy;

    integer pass_cnt;
    integer fail_cnt;
    integer i;
    integer seed;

    // Instantiate Device Under Test (DUT)
    booth_mult_core #(
        .WIDTH(WIDTH)
    ) dut (
        .clk     (clk),
        .rst_n   (rst_n),
        .start   (start),
        .a       (a),
        .b       (b),
        .product (product),
        .valid   (valid),
        .busy    (busy)
    );

    // Clock generation (100 MHz)
    initial clk = 1'b0;
    always #(CLK_PERIOD/2) clk = ~clk;

    // Helper task: run one multiplication and self-check against golden result
    task run_case;
        input signed [WIDTH-1:0] in_a;
        input signed [WIDTH-1:0] in_b;
        input [255:0]            label;
        reg signed [2*WIDTH-1:0] expected;
        integer timeout_cnt;
        begin
            expected = in_a * in_b;

            @(negedge clk);
            a     = in_a;
            b     = in_b;
            start = 1'b1;

            @(negedge clk);
            start = 1'b0;

            timeout_cnt = 0;
            while (!valid && timeout_cnt < 20) begin
                @(posedge clk);
                timeout_cnt = timeout_cnt + 1;
            end

            if (!valid) begin
                $display("[FAIL] %-20s | a=%4d b=%4d | TIMEOUT waiting for valid", label, in_a, in_b);
                fail_cnt = fail_cnt + 1;
            end else begin
                #1; // Wait for NBA product register update to settle
                if (product === expected) begin
                    $display("[PASS] %-20s | %4d * %4d = %6d (hex: %04h)", label, in_a, in_b, product, product);
                    pass_cnt = pass_cnt + 1;
                end else begin
                    $display("[FAIL] %-20s | %4d * %4d | expected=%6d got=%6d", label, in_a, in_b, expected, product);
                    fail_cnt = fail_cnt + 1;
                end
            end

            // Return cleanly to IDLE
            @(negedge clk);
        end
    endtask

    initial begin
        // Dump waveforms for GTKWave inspection
        $dumpfile("booth_mult_core.vcd");
        $dumpvars(0, tb_booth_mult_core);

        pass_cnt = 0;
        fail_cnt = 0;
        seed     = 32'h10103240;

        $display("=================================================================");
        $display("  SELF-CHECKING TESTBENCH : booth_mult_core (WIDTH=%0d)", WIDTH);
        $display("  Nama Lengkap            : Nizham Faris Hasbillah");
        $display("  NIM                     : 101032400142");
        $display("  Dosen Pengampu          : [HBQ]");
        $display("=================================================================");

        // Initial Reset
        rst_n = 1'b0;
        start = 1'b0;
        a     = 8'sd0;
        b     = 8'sd0;
        repeat (3) @(posedge clk);
        @(negedge clk);
        rst_n = 1'b1;
        @(posedge clk);

        // 1. Basic Signed Operations
        run_case( 8'sd0,    8'sd0,   "ZERO_X_ZERO");
        run_case( 8'sd7,    8'sd6,   "POS_X_POS");
        run_case(-8'sd7,    8'sd6,   "NEG_X_POS");
        run_case( 8'sd7,   -8'sd6,   "POS_X_NEG");
        run_case(-8'sd7,   -8'sd6,   "NEG_X_NEG");
        run_case( 8'sd1,    8'sd42,  "UNIT_POS");
        run_case(-8'sd1,    8'sd42,  "UNIT_NEG");
        run_case( 8'sd0,   -8'sd128, "ZERO_X_MIN");
        run_case(-8'sd128,  8'sd0,   "MIN_X_ZERO");

        // 2. Critical Signed Edge Cases
        run_case( 8'sd127,  8'sd127, "MAX_X_MAX");
        run_case(-8'sd128, -8'sd128, "MIN_X_MIN");
        run_case(-8'sd128,  8'sd127, "MIN_X_MAX");
        run_case( 8'sd127, -8'sd128, "MAX_X_MIN");
        run_case(-8'sd1,   -8'sd128, "NEG1_X_MIN");
        run_case( 8'sd85,  -8'sd86,  "ALT_BITS_1");
        run_case(-8'sd85,   8'sd85,  "ALT_BITS_2");

        // 3. Mid-Computation Reset Test
        @(negedge clk);
        a     = 8'sd55;
        b     = -8'sd33;
        start = 1'b1;
        @(negedge clk);
        start = 1'b0;
        repeat (2) @(posedge clk);
        // Assert synchronous active-low reset while busy
        @(negedge clk);
        rst_n = 1'b0;
        @(posedge clk);
        #1;
        if (busy === 1'b0 && valid === 1'b0 && product === 16'sd0) begin
            $display("[PASS] %-20s | busy=0 valid=0 product=0 after reset", "MID_RUN_RESET");
            pass_cnt = pass_cnt + 1;
        end else begin
            $display("[FAIL] %-20s | busy=%b valid=%b product=%d", "MID_RUN_RESET", busy, valid, product);
            fail_cnt = fail_cnt + 1;
        end
        @(negedge clk);
        rst_n = 1'b1;
        @(posedge clk);

        // Recovery after reset
        run_case(-8'sd19, 8'sd23, "POST_RESET_CHECK");

        // 4. Randomized Regression (50 vectors)
        for (i = 0; i < 50; i = i + 1) begin
            run_case($random(seed), $random(seed), "RANDOM_VEC");
        end

        $display("=================================================================");
        $display("  SUMMARY : PASS = %0d | FAIL = %0d | TOTAL = %0d",
                 pass_cnt, fail_cnt, pass_cnt + fail_cnt);
        if (fail_cnt == 0) begin
            $display("  RESULT  : ALL TESTS PASSED (Nizham Faris Hasbillah - 101032400142)");
        end else begin
            $display("  RESULT  : TESTBENCH FAILED");
        end
        $display("=================================================================");
        $finish;
    end

endmodule
