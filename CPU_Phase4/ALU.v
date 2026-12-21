// ALU_instruc is one-hot, in the order of the parameters below.
// MUL and DIV take several clocks: pulse start for one cycle, keep the select
// high, and take the result in the cycle done is high. Everything else is
// combinational. NEG and NOT operate on registerB.
module ALU (
    input wire clk, clr, start,
    input wire [31:0] registerA,
    input wire [31:0] registerB,
    input wire [12:0] ALU_instruc,
    output reg [31:0] result,
    output reg [31:0] result_hi,
    output wire carryOut,
    output wire done
);
    localparam AND = 13'b0000000000001;
    localparam OR = 13'b0000000000010;
    localparam ADD = 13'b0000000000100;
    localparam SUB  = 13'b0000000001000;
    localparam MUL = 13'b0000000010000;
    localparam DIV = 13'b0000000100000;
    localparam SHIFTRIGHTLOGIC = 13'b0000001000000;
    localparam SHIFTRIGHTARITH = 13'b0000010000000;
    localparam SHIFTLEFTLOGIC = 13'b0000100000000;
    localparam ROTATERIGHT = 13'b0001000000000;
    localparam ROTATELEFT = 13'b0010000000000;
    localparam NEG = 13'b0100000000000;
    localparam NOT = 13'b1000000000000;

    wire is_sub = ALU_instruc[3];
    wire is_neg = ALU_instruc[11];

    wire [31:0] add_result, shift_right_result, shift_left_result;
    wire [31:0] div_result, div_remainder;
    wire [63:0] mul_result;
    wire mul_done, div_done;

    // One adder for A + B, A - B and 0 - B
    CLA #(.WIDTH(32)) adder_module(
        .registerA(is_neg ? 32'b0 : registerA),
        .registerB((is_sub | is_neg) ? ~registerB : registerB),
        .carryIn(is_sub | is_neg),
        .result(add_result),
        .carry_out(carryOut)
    );
    right_shift r_shift(
        .in(registerA), .shift_amount(registerB),
        .mode(ALU_instruc[9:6]), .out(shift_right_result)
    );
    left_shift l_shift(
        .in(registerA), .shift_amount(registerB),
        .mode(ALU_instruc[8]), .out(shift_left_result)
    );
    booth_multiplier mul(
        .clk(clk), .clr(clr), .start(start & ALU_instruc[4]),
        .multiplicand(registerA), .multiplier(registerB),
        .product(mul_result), .done(mul_done)
    );
    divider div_module(
        .clk(clk), .clr(clr), .start(start & ALU_instruc[5]),
        .dividend(registerA), .divisor(registerB),
        .quotient(div_result), .remainder(div_remainder), .done(div_done)
    );
    assign done = mul_done | div_done;

    always @(*) begin
        result = 32'b0;
        result_hi = 32'b0;
        case (ALU_instruc)
            AND: result = registerA & registerB;
            OR:  result = registerA | registerB;
            ADD, SUB, NEG: result = add_result;
            NOT: result = ~registerB;
            MUL: {result_hi, result} = mul_result;
            DIV: begin
                result = div_result;
                result_hi = div_remainder;
            end
            SHIFTRIGHTLOGIC, SHIFTRIGHTARITH, ROTATERIGHT: result = shift_right_result;
            SHIFTLEFTLOGIC, ROTATELEFT: result = shift_left_result;
            default: ;
        endcase
    end
endmodule
