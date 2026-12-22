# Mini SRC CPU, Phase 4

A 32-bit single-bus, multi-cycle CPU in Verilog-2001. `CPU.v` is the top level:
`datapath.v`, `Control_Unit.v` and `RAM.v` (512 words, holding the program).

## Simulating

| Tool | Command |
| --- | --- |
| ModelSim | in the console: `cd .../CPU_Phase4/sim`, then `do modelsim.do` |
| Vivado (full edition) | in `sim/`: `vivado -source vivado.tcl` |
| Icarus Verilog | in `CPU_Phase4/`: `iverilog -g2001 -o cpu.vvp tb/CPU_TB.v *.v && vvp cpu.vvp` |

`tb/CPU_TB.v` runs the program in `RAM.v` and then random programs, comparing the
CPU with a reference model after every instruction. `tb/ALU_TB.v` tests the ALU
alone. Each prints PASS or FAIL on its last line.

## Timing rules

- Everything is clocked on the rising edge of `clk`. There are no delays, latches
  or falling-edge registers.
- `reset` and `stop` are active high and must be synchronised to `clk`.
- The RAM is synchronous. It takes its address from the bus in the same cycle MAR
  loads, and its write data in the cycle MDR loads, so memory adds no wait cycles.
- One step can cover the bus and the ALU together (T4 of `add`, for example). That
  path sets the clock speed. Start with 25 MHz on a board.

## Steps

These follow the ELEC 374 handouts. The handouts leave `st`, `jal`, `in`, `mfhi`,
`mflo` and `nop` to the designer; those counts match the original control unit.

| Instruction | Steps | Last step |
| --- | --- | --- |
| ld | 8 | T7 |
| st, brzr, brnz, brpl, brmi | 7 | T6 |
| mul, div | 7 | T6 |
| add, sub, and, or, shifts, rotates, addi, andi, ori, ldi | 6 | T5 |
| neg, not, jal, in | 5 | T4 |
| jr, out, mfhi, mflo, halt | 4 | T3 |
| nop | 3 | T2 |

Each step is one clock cycle, except that `mul` and `div` hold T4 until the result
is ready: one extra cycle for `mul` and 33 for `div`. PC + 1 uses its own
incrementer in T0, which the Phase 1 handout allows.

`mul` and `div` are signed. Division truncates toward zero, and dividing by zero
gives 0 in both HI and LO.
