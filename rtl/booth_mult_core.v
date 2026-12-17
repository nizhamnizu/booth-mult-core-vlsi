// =============================================================================
// Module      : booth_mult_core.v
// Description : Parameterized Signed Radix-4 Booth Multiplier Core
//               Fully synthesizable Verilog-2001 (FPGA & Sky130 ASIC ready)
// Author      : Nizham Faris Hasbillah
// NIM         : 101032400142
// Lecturer    : [HBQ]
// Institution : S1 Teknik Komputer, Telkom University
// =============================================================================

`timescale 1ns/1ps

module booth_mult_core #(
    parameter integer WIDTH = 8  // Must be even and >= 4
) (
    input  wire                     clk,
    input  wire                     rst_n,    // Active-low synchronous reset
    input  wire                     start,    // 1-cycle start pulse when !busy
    input  wire signed [WIDTH-1:0]  a,        // Signed multiplicand (M)
    input  wire signed [WIDTH-1:0]  b,        // Signed multiplier (Q)
    output reg  signed [2*WIDTH-1:0] product, // Signed 2*WIDTH-bit product
    output reg                      valid,    // 1-cycle pulse when product ready
    output wire                     busy      // High during iterative computation
);

    // -------------------------------------------------------------------------
    // Local Parameters & Constant Log2 Function (Verilog-2001 compatible)
    // -------------------------------------------------------------------------
    localparam integer STEPS = WIDTH / 2;
    localparam integer ACC_W = WIDTH + 2;

    function integer clog2;
        input integer value;
        integer i;
        begin
            clog2 = 0;
            for (i = value - 1; i > 0; i = i >> 1) begin
                clog2 = clog2 + 1;
            end
        end
    endfunction

    localparam integer CNT_W = (STEPS <= 1) ? 1 : clog2(STEPS);

    // FSM State Encoding
    localparam [1:0] ST_IDLE = 2'b00;
    localparam [1:0] ST_CALC = 2'b01;
    localparam [1:0] ST_DONE = 2'b10;

    // -------------------------------------------------------------------------
    // Internal Registers & Signals
    // -------------------------------------------------------------------------
    reg [1:0]               state;
    reg [CNT_W-1:0]         step_cnt;
    reg signed [WIDTH-1:0]  m_reg;
    reg signed [ACC_W-1:0]  acc;
    reg [WIDTH-1:0]         q_reg;
    reg                     q_prev;

    wire signed [ACC_W-1:0] m_ext;
    wire signed [ACC_W-1:0] m_2x;
    reg  signed [ACC_W-1:0] acc_next;

    // Sign-extended multiplicand and 2*M to prevent overflow on -2^(WIDTH-1)
    assign m_ext = {{2{m_reg[WIDTH-1]}}, m_reg};
    assign m_2x  = m_ext <<< 1;

    assign busy  = (state == ST_CALC);

    // -------------------------------------------------------------------------
    // Combinational Radix-4 Booth Recoding & Partial Product Addition
    // -------------------------------------------------------------------------
    always @(*) begin
        case ({q_reg[1:0], q_prev})
            3'b000,
            3'b111:  acc_next = acc;           //  0 * M
            3'b001,
            3'b010:  acc_next = acc + m_ext;   // +1 * M
            3'b011:  acc_next = acc + m_2x;    // +2 * M
            3'b100:  acc_next = acc - m_2x;    // -2 * M
            3'b101,
            3'b110:  acc_next = acc - m_ext;   // -1 * M
            default: acc_next = acc;
        endcase
    end

    // -------------------------------------------------------------------------
    // Sequential Control & Datapath (Synchronous Active-Low Reset)
    // -------------------------------------------------------------------------
    always @(posedge clk) begin
        if (!rst_n) begin
            state    <= ST_IDLE;
            step_cnt <= {CNT_W{1'b0}};
            m_reg    <= {WIDTH{1'b0}};
            acc      <= {ACC_W{1'b0}};
            q_reg    <= {WIDTH{1'b0}};
            q_prev   <= 1'b0;
            product  <= {(2*WIDTH){1'b0}};
            valid    <= 1'b0;
        end else begin
            // Default: valid is a single-cycle pulse
            valid <= 1'b0;

            case (state)
                ST_IDLE: begin
                    if (start) begin
                        m_reg    <= a;
                        q_reg    <= b;
                        acc      <= {ACC_W{1'b0}};
                        q_prev   <= 1'b0;
                        step_cnt <= {CNT_W{1'b0}};
                        state    <= ST_CALC;
                    end
                end

                ST_CALC: begin
                    // Arithmetic right shift {acc_next, q_reg} by 2 bits
                    acc    <= {acc_next[ACC_W-1], acc_next[ACC_W-1], acc_next[ACC_W-1:2]};
                    q_reg  <= {acc_next[1:0], q_reg[WIDTH-1:2]};
                    q_prev <= q_reg[1];

                    if (step_cnt == (STEPS - 1)) begin
                        state <= ST_DONE;
                    end else begin
                        step_cnt <= step_cnt + {{(CNT_W-1){1'b0}}, 1'b1};
                    end
                end

                ST_DONE: begin
                    // Output registered product cleanly after final shift
                    product <= {acc[WIDTH-1:0], q_reg};
                    valid   <= 1'b1;
                    state   <= ST_IDLE;
                end

                default: begin
                    state <= ST_IDLE;
                end
            endcase
        end
    end

endmodule
