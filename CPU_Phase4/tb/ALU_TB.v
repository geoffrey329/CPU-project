`timescale 1ns/10ps
// Self-checking ALU test: every operation on corner cases and random operands,
// compared with Verilog's own operators.
module ALU_TB;
    reg clk = 0, clr = 1, start = 0;
    reg [31:0] a = 0, b = 0;
    reg [12:0] op = 0;
    wire [31:0] result, result_hi;
    wire done;
    integer errors = 0, checks = 0, i, j, k, wait_count;
    reg [31:0] corner [0:11];

    ALU uut (.clk(clk), .clr(clr), .start(start), .registerA(a), .registerB(b), .ALU_instruc(op),
             .result(result), .result_hi(result_hi), .carryOut(), .done(done));

    always #10 clk = ~clk;

    reg [31:0] want, want_hi;
    reg signed [63:0] product;
    reg [31:0] n;

    task expected;
        begin
            want_hi = 0;
            n = b % 32;
            case (k)
                0: want = a & b;
                1: want = a | b;
                2: want = a + b;
                3: want = a - b;
                4: begin product = $signed(a) * $signed(b); {want_hi, want} = product; end
                5: if (b == 0) want = 0;
                   else if (a == 32'h80000000 && b == 32'hFFFFFFFF) want = a; // overflow wraps
                   else begin want = $signed(a) / $signed(b); want_hi = $signed(a) % $signed(b); end
                6: want = (b > 31) ? 0 : a >> b;
                7: want = $signed(a) >>> ((b > 31) ? 31 : b);
                8: want = (b > 31) ? 0 : a << b;
                9: want = (n == 0) ? a : (a >> n) | (a << (32 - n));
                10: want = (n == 0) ? a : (a << n) | (a >> (32 - n));
                11: want = 0 - b;
                12: want = ~b;
            endcase
        end
    endtask

    task check(input [31:0] x, input [31:0] y);
        begin
            for (k = 0; k < 13; k = k + 1) begin
                @(negedge clk);
                a = x; b = y; op = 13'b1 << k; start = 1;
                expected;
                @(negedge clk);
                start = 0;
                if (k == 4 || k == 5) begin
                    b = ~y; // the operands must have been captured by start
                    wait_count = 0;
                    while (!done && wait_count < 100) begin @(negedge clk); wait_count = wait_count + 1; end
                end
                checks = checks + 1;
                if (result !== want || result_hi !== want_hi) begin
                    errors = errors + 1;
                    if (errors <= 20)
                        $display("FAIL op %0d a=%h b=%h got %h_%h want %h_%h", k, x, y, result_hi, result, want_hi, want);
                end
            end
        end
    endtask

    initial begin
        corner[0] = 0; corner[1] = 1; corner[2] = 2; corner[3] = 31; corner[4] = 32; corner[5] = 128;
        corner[6] = 32'h7FFFFFFF; corner[7] = 32'h80000000; corner[8] = 32'hFFFFFFFF;
        corner[9] = 32'h40000000; corner[10] = 32'hC0000000; corner[11] = 32'h55555555;
        repeat (3) @(negedge clk);
        clr = 0;
        for (i = 0; i < 12; i = i + 1)
            for (j = 0; j < 12; j = j + 1) check(corner[i], corner[j]);
        for (i = 0; i < 1000; i = i + 1) check($random, $random);
        for (i = 0; i < 500; i = i + 1) check($random, $random >>> ($random & 31));
        if (errors == 0) $display("ALU_TB PASS: %0d checks", checks);
        else $display("ALU_TB FAIL: %0d of %0d checks", errors, checks);
        $finish;
    end
endmodule
