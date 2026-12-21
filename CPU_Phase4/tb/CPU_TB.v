`timescale 1ns/10ps
// Self-checking CPU test. A reference model of the instruction set runs in step
// with the CPU; after every instruction all registers, HI, LO, PC, the output
// port and memory are compared, and the number of steps is checked.
//   Part 1 runs the Phase 4 program in RAM.v and checks the values it displays.
//   Part 2 runs random programs starting from random register values.
module CPU_TB;
    reg clk = 0, reset = 1, stop = 0;
    reg [31:0] IO_data_in = 32'h000000C0;
    wire [31:0] IO_data_out;
    wire Run;

    CPU uut (.clk(clk), .reset(reset), .stop(stop), .IO_data_in(IO_data_in), .IO_data_out(IO_data_out), .Run(Run));

    always #10 clk = ~clk; // 50 MHz clock

    integer errors = 0, instructions = 0, i, p;

    // ---- Reference model ----
    reg [31:0] r [0:15];
    reg [31:0] m [0:511];
    reg [31:0] pc, hi, lo, out, ir, c, ra, rb, rc, base, n;
    reg signed [63:0] product;
    reg halted, wrote;
    reg [8:0] waddr;

    task model_step;
        begin
            ir = m[pc[8:0]];
            pc = pc + 1;
            c = {{13{ir[18]}}, ir[18:0]};
            ra = r[ir[26:23]]; rb = r[ir[22:19]]; rc = r[ir[18:15]];
            base = (ir[22:19] == 0) ? 0 : rb;
            n = rc % 32;
            wrote = 0;
            case (ir[31:27])
                0: r[ir[26:23]] = m[(base + c) & 511];
                1: r[ir[26:23]] = base + c;
                2: begin waddr = base + c; m[waddr] = ra; wrote = 1; end
                3: r[ir[26:23]] = rb + rc;
                4: r[ir[26:23]] = rb - rc;
                5: r[ir[26:23]] = rb & rc;
                6: r[ir[26:23]] = rb | rc;
                7: r[ir[26:23]] = (n == 0) ? rb : (rb >> n) | (rb << (32 - n));
                8: r[ir[26:23]] = (n == 0) ? rb : (rb << n) | (rb >> (32 - n));
                9: r[ir[26:23]] = (rc > 31) ? 0 : rb >> rc;
                10: r[ir[26:23]] = $signed(rb) >>> ((rc > 31) ? 31 : rc);
                11: r[ir[26:23]] = (rc > 31) ? 0 : rb << rc;
                12: r[ir[26:23]] = rb + c;
                13: r[ir[26:23]] = rb & c;
                14: r[ir[26:23]] = rb | c;
                15: if (rb == 0) begin lo = 0; hi = 0; end
                    else if (ra == 32'h80000000 && rb == 32'hFFFFFFFF) begin lo = ra; hi = 0; end
                    else begin lo = $signed(ra) / $signed(rb); hi = $signed(ra) % $signed(rb); end
                16: begin product = $signed(ra) * $signed(rb); {hi, lo} = product; end
                17: r[ir[26:23]] = 0 - rb;
                18: r[ir[26:23]] = ~rb;
                19: case (ir[20:19])
                        0: if (ra == 0) pc = pc + c;
                        1: if (ra != 0) pc = pc + c;
                        2: if (!ra[31]) pc = pc + c;
                        3: if (ra[31]) pc = pc + c;
                    endcase
                20: begin // the link is written before Ra is read
                        r[ir[22:19]] = pc;
                        pc = r[ir[26:23]];
                    end
                21: pc = ra;
                22: r[ir[26:23]] = IO_data_in;
                23: out = ra;
                24: r[ir[26:23]] = lo;
                25: r[ir[26:23]] = hi;
                27: halted = 1;
                default: ;
            endcase
        end
    endtask

    // ---- Comparison ----
    wire [511:0] uut_regs = {
        uut.datapath.R15_bus, uut.datapath.R14_bus, uut.datapath.R13_bus, uut.datapath.R12_bus,
        uut.datapath.R11_bus, uut.datapath.R10_bus, uut.datapath.R9_bus, uut.datapath.R8_bus,
        uut.datapath.R7_bus, uut.datapath.R6_bus, uut.datapath.R5_bus, uut.datapath.R4_bus,
        uut.datapath.R3_bus, uut.datapath.R2_bus, uut.datapath.R1_bus, uut.datapath.R0_bus};

    task fail(input [8*4-1:0] what, input [31:0] got, input [31:0] want);
        begin
            errors = errors + 1;
            if (errors <= 20) $display("FAIL %0s after instruction %h, next PC %h: got %h want %h", what, ir, pc, got, want);
        end
    endtask

    task compare;
        begin
            for (i = 0; i < 16; i = i + 1)
                if (uut_regs[32*i +: 32] !== r[i]) begin
                    $display("R%0d differs", i);
                    fail("reg", uut_regs[32*i +: 32], r[i]);
                end
            if (uut.datapath.PC_bus !== pc) fail("PC", uut.datapath.PC_bus, pc);
            if (uut.datapath.HI_bus !== hi) fail("HI", uut.datapath.HI_bus, hi);
            if (uut.datapath.LO_bus !== lo) fail("LO", uut.datapath.LO_bus, lo);
            if (IO_data_out !== out) fail("OUT", IO_data_out, out);
            if (wrote && uut.RAM.ram_block[waddr] !== m[waddr]) fail("MEM", uut.RAM.ram_block[waddr], m[waddr]);
            if (Run === halted) fail("Run", Run, !halted);
        end
    endtask

    // Run one instruction on both sides. An instruction ends when the control
    // unit is back in T0 (state 0) or halted.
    // Clock cycles per instruction: the steps in the ELEC 374 handouts, where given,
    // plus the cycles mul and div hold T4.
    integer cycles;
    function integer steps(input [4:0] op);
        case (op)
            0: steps = 8;                      // ld
            16: steps = 7 + 1;                 // mul
            15: steps = 7 + 33;                // div
            2, 19: steps = 7;                  // st, br
            17, 18, 20, 22: steps = 5;         // neg, not, jal, in
            21, 23, 24, 25, 27: steps = 4;     // jr, out, mflo, mfhi, halt
            26, 28, 29, 30, 31: steps = 3;     // nop, undefined
            default: steps = 6;                // ldi, add ... ori
        endcase
    endfunction
    task step;
        begin
            model_step;
            cycles = 0;
            @(negedge clk);
            while (uut.Control_Unit.present_state != 0 && Run && cycles < 100) begin
                @(negedge clk);
                cycles = cycles + 1;
            end
            if (cycles == 100) fail("HANG", cycles, 0);
            instructions = instructions + 1;
            if (cycles + 1 != steps(ir[31:27])) fail("STEP", cycles + 1, steps(ir[31:27]));
            compare;
        end
    endtask

    task compare_memory;
        for (i = 0; i < 512; i = i + 1)
            if (uut.RAM.ram_block[i] !== m[i]) fail("MEM", uut.RAM.ram_block[i], m[i]);
    endtask

    task start_reset;
        begin
            reset = 1;
            repeat (3) @(negedge clk);
            for (i = 0; i < 16; i = i + 1) r[i] = 0;
            pc = 0; hi = 0; lo = 0; out = 0; halted = 0; wrote = 0;
        end
    endtask

    // ---- Values the Phase 4 program should show ----
    integer shown = 0;
    reg [31:0] last_out;
    reg watching = 0;
    always @(IO_data_out) if (watching && IO_data_out !== last_out) begin
        last_out = IO_data_out;
        shown = shown + 1;
    end

    reg [4:0] opcode;
    function [31:0] random_value(input integer unused);
        case ($random & 7)
            0: random_value = 0;
            1: random_value = 32'h80000000;
            2: random_value = 32'hFFFFFFFF;
            3: random_value = $random & 63;
            default: random_value = $random;
        endcase
    endfunction

    initial begin
        // Part 1: the Phase 4 program. Inputs C0 -> displays C0, 60, 30 ... 1, 0 and repeats, then AA.
        start_reset;
        for (i = 0; i < 512; i = i + 1) m[i] = uut.RAM.ram_block[i];
        last_out = 0; watching = 1;
        reset = 0;
        while (!halted && instructions < 100000 && errors == 0) begin
            step;
            if (pc == 41 && ir == 32'hAC000000) begin // back from subA: values worked out by hand
                if (uut.datapath.R15_bus !== 32'hB2) fail("R15", uut.datapath.R15_bus, 32'hB2);
                if (uut.datapath.R14_bus !== 32'h10) fail("R14", uut.datapath.R14_bus, 32'h10);
                if (uut.datapath.LO_bus !== 32'h2 || uut.datapath.HI_bus !== 32'h7) fail("DIV", uut.datapath.LO_bus, 32'h2);
            end
        end
        watching = 0;
        compare_memory;
        if (!halted) fail("HALT", 0, 1);
        if (IO_data_out !== 32'hAA) fail("AA", IO_data_out, 32'hAA);
        $display("Phase 4 program: %0d instructions, %0d output changes, final output %h", instructions, shown, IO_data_out);

        // Stop button: halts between instructions and stays halted
        start_reset; stop = 1; reset = 0;
        repeat (5) @(negedge clk);
        if (Run !== 0 || uut.datapath.PC_bus !== 0) fail("STOP", Run, 0);
        stop = 0;
        repeat (5) @(negedge clk);
        if (Run !== 0) fail("STOP", Run, 0);

        // Part 2: random programs
        for (p = 0; p < 60; p = p + 1) begin
            start_reset;
            for (i = 0; i < 512; i = i + 1) begin
                opcode = $random;
                if (opcode == 27) opcode = 3; // no halt
                if (opcode == 20 || opcode == 21) opcode = ($random & 3) ? 16 : opcode; // fewer jumps
                m[i] = {opcode, 27'b0} | ($random & 32'h07FFFFFF);
                uut.RAM.ram_block[i] = m[i];
            end
            for (i = 0; i < 16; i = i + 1) r[i] = random_value(0);
            reset = 0;
            // Set the registers during the first fetch cycle, before any is read
            uut.datapath.register_file.R0.q = r[0];   uut.datapath.register_file.R1.q = r[1];
            uut.datapath.register_file.R2.q = r[2];   uut.datapath.register_file.R3.q = r[3];
            uut.datapath.register_file.R4.q = r[4];   uut.datapath.register_file.R5.q = r[5];
            uut.datapath.register_file.R6.q = r[6];   uut.datapath.register_file.R7.q = r[7];
            uut.datapath.register_file.R8.q = r[8];   uut.datapath.register_file.R9.q = r[9];
            uut.datapath.register_file.R10.q = r[10]; uut.datapath.register_file.R11.q = r[11];
            uut.datapath.register_file.R12.q = r[12]; uut.datapath.register_file.R13.q = r[13];
            uut.datapath.register_file.R14.q = r[14]; uut.datapath.register_file.R15.q = r[15];
            repeat (300) if (errors == 0) begin
                IO_data_in = $random;
                step;
            end
            compare_memory;
        end

        if (errors == 0) $display("CPU_TB PASS: %0d instructions checked", instructions);
        else $display("CPU_TB FAIL: %0d errors", errors);
        $finish;
    end
endmodule
