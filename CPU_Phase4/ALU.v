module ALU #(
    parameter WIDTH = 32
)(
    input wire [WIDTH-1:0] registerA,
    input wire [WIDTH-1:0] registerB,
    input wire [12:0] ALU_instruc,
    output reg [WIDTH-1:0] result,
    output reg [WIDTH-1:0] result_hi, 
    output wire carryOut
);

    // ALU operation encodings
    localparam AND               = 13'b0000000000001;
    localparam OR                = 13'b0000000000010;
    localparam ADD               = 13'b0000000000100;
    localparam SUB               = 13'b0000000001000;
    localparam MUL               = 13'b0000000010000;
    localparam DIV               = 13'b0000000100000;
    localparam SHIFTRIGHTLOGIC   = 13'b0000001000000;
    localparam SHIFTRIGHTARITH   = 13'b0000010000000;
    localparam SHIFTLEFTLOGIC    = 13'b0000100000000;
    localparam ROTATERIGHT       = 13'b0001000000000;
    localparam ROTATELEFT        = 13'b0010000000000;
    localparam NEG               = 13'b0100000000000;
    localparam NOT               = 13'b1000000000000;

    // Intermediate results
    wire [WIDTH-1:0] add_result;
    wire [WIDTH-1:0] and_result;
    wire [WIDTH-1:0] or_result;
    wire [WIDTH-1:0] not_result;
    wire [WIDTH-1:0] neg_result;
    wire [WIDTH-1:0] shift_right_result;
    wire [WIDTH-1:0] shift_left_result;
    wire [2*WIDTH-1:0] mul_result;
    wire [WIDTH-1:0] div_result;
    wire [WIDTH-1:0] div_remainder;

    // Bitwise operations
    assign and_result = registerA & registerB;
    assign or_result = registerA | registerB;
    assign not_result = ~registerB;

    // Adder for ADD/SUB
    CLA #(.WIDTH(WIDTH)) adder_module(
        .registerA(registerA),
        .registerB(ALU_instruc[2] ? registerB : ~registerB),
        .carryIn(ALU_instruc[3]),
        .result(add_result),
        .carry_out(carryOut)
    );

    // Shifting modules
    right_shift #(.WIDTH(WIDTH), .SHIFT(6)) r_shift(
        .in(registerA),
        .shift_amount(registerB[6:0]),
        .mode(ALU_instruc[9:6]),
        .out(shift_right_result)
    );

    left_shift #(.WIDTH(WIDTH), .SHIFT(6)) l_shift(
        .in(registerA),
        .shift_amount(registerB[6:0]),
        .mode(ALU_instruc[8]),
        .out(shift_left_result)
    );

    // Multiplier
    booth_multiplier #(.WIDTH(WIDTH)) mul(
        .multiplicand(registerA),
        .multiplier(registerB),
        .product(mul_result)
    );

    // Negation (two’s complement)
    CLA #(.WIDTH(WIDTH)) neg_module(
        .registerA(32'b00000001),
        .registerB(~registerB),
        .carryIn(1'b0),
        .result(neg_result),
        .carry_out(carryOut)
    );

    // Divider
    divider div_module(
        .dividend(registerA),
        .divisor(registerB),
        .quotient(div_result),
        .remainder(div_remainder)
    );

    // Combinational ALU logic
    always @(*) begin
        result = {WIDTH{1'b0}};
        result_hi = {WIDTH{1'b0}};

        case (ALU_instruc)
            AND: result = and_result;
            OR:  result = or_result;
            ADD: result = add_result;
            SUB: result = add_result;
            MUL: begin
                result    = mul_result[31:0];
                result_hi = mul_result[63:32];
            end
            DIV: begin
                result    = div_result;
                result_hi = div_remainder;
            end
            SHIFTRIGHTLOGIC,
            SHIFTRIGHTARITH,
            ROTATERIGHT: result = shift_right_result;

            SHIFTLEFTLOGIC,
            ROTATELEFT: result = shift_left_result;

            NEG: result = neg_result;
            NOT: result = not_result;
				default: begin
					result = {WIDTH{1'b0}};
					result_hi = {WIDTH{1'b0}};
				end
        endcase
    end

endmodule
