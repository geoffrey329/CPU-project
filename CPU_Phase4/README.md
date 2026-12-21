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
- The RAM has a registered read, so a fetch or load includes one wait state.
- The bus and the ALU never share a cycle: operands are held in Y and RB.

| Instruction | Cycles |
| --- | --- |
| add, sub, logic, shifts, addi, andi, ori, ldi | 8 |
| neg, not | 7 |
| ld | 11 |
| st | 10 |
| mul | 13 |
| div | 42 |
| br, jal, in | 6 |
| jr, out, mfhi, mflo, nop, halt | 5 |

`mul` and `div` are signed. Division truncates toward zero, and dividing by zero
gives 0 in both HI and LO.
