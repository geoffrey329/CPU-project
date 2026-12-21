module divider (
    input [31:0] dividend,   // 32-bit dividend
    input [31:0] divisor,    // 32-bit divisor
    output reg [31:0] quotient,  // 32-bit quotient
    output reg [31:0] remainder  // 32-bit remainder
);

    reg [31:0] dividend_reg;  // Register to store the dividend
    reg [31:0] divisor_reg;   // Register to store the divisor
    integer i;                // Loop counter for the 32 iterations

    always @(*) begin
        // Default assignments to avoid latches
        dividend_reg = 32'b0;
        divisor_reg = 32'b0;
        i = 0;
        quotient = 32'b0;
        remainder = 32'b0;

        if (divisor != 0) begin
            dividend_reg = dividend;  // Load dividend
            divisor_reg = divisor;   // Load divisor

            // Loop for 32 iterations to perform the division
            for (i = 31; i >= 0; i = i - 1) begin
                // Shift the remainder left by 1 (equivalent to multiplying by 2)
                remainder = remainder << 1;
                // Insert the next bit of the dividend into the remainder
                remainder[0] = dividend_reg[31];
                dividend_reg = dividend_reg << 1;  // Shift dividend left by 1

                // Subtract the divisor from the remainder
                if (remainder >= divisor_reg) begin
                    remainder = remainder - divisor_reg; // Restore remainder
                    quotient[i] = 1;  // Set the quotient bit to 1
                end else begin
                    quotient[i] = 0;  // Set the quotient bit to 0
                end
            end
        end
        // If divisor == 0, quotient and remainder remain 0 (already set)
    end

endmodule
