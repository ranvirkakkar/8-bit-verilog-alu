# 8-bit ALU Design and Verification using Verilog

An 8-bit combinational Arithmetic Logic Unit (ALU) designed in Verilog HDL and verified using a self-checking testbench.

The project supports arithmetic, logical, shift, increment, and decrement operations together with four status flags:

- Zero
- Negative
- Carry
- Overflow

Functional verification was performed using Icarus Verilog, with waveform analysis in GTKWave.

## Features

- 8-bit operands `A` and `B`
- 4-bit opcode selector
- 10 supported ALU operations
- Zero flag
- Negative flag
- Carry flag
- Signed overflow flag
- Self-checking Verilog testbench
- Automatic PASS/FAIL reporting
- 27 directed verification tests
- Boundary and edge-case testing
- VCD waveform generation
- GTKWave waveform analysis
- Invalid opcode handling

## ALU Interface

### Inputs

| Signal | Width | Description |
|---|---:|---|
| `A` | 8 bits | First operand |
| `B` | 8 bits | Second operand |
| `opcode` | 4 bits | Operation selector |

### Outputs

| Signal | Width | Description |
|---|---:|---|
| `result` | 8 bits | ALU result |
| `zero` | 1 bit | Asserted when result is zero |
| `negative` | 1 bit | Mirrors the result MSB |
| `carry` | 1 bit | Carry-out, no-borrow indicator, or shifted-out bit depending on operation |
| `overflow` | 1 bit | Signed two's-complement overflow |

## Supported Operations

| Opcode | Operation | Expression |
|---|---|---|
| `0000` | Addition | `A + B` |
| `0001` | Subtraction | `A - B` |
| `0010` | Bitwise AND | `A & B` |
| `0011` | Bitwise OR | `A \| B` |
| `0100` | Bitwise XOR | `A ^ B` |
| `0101` | Bitwise NOT | `~A` |
| `0110` | Shift Left | `A << 1` |
| `0111` | Shift Right | `A >> 1` |
| `1000` | Increment | `A + 1` |
| `1001` | Decrement | `A - 1` |

Unsupported opcodes produce a zero result with carry and overflow cleared.

## Status Flags

### Zero Flag

The zero flag is asserted when:

```text
result == 00000000
```

### Negative Flag

The negative flag is driven by the most significant bit:

```text
negative = result[7]
```

When the result is interpreted as signed two's-complement data, this acts as the sign-bit flag.

### Carry Flag

Carry behavior depends on the selected operation:

- ADD: unsigned carry-out
- SUB: `1` means no borrow, `0` means borrow occurred
- SHL: original MSB shifted out
- SHR: original LSB shifted out
- INC: unsigned carry-out
- DEC: `1` means no borrow, `0` means borrow occurred
- Logical operations: cleared

### Overflow Flag

The overflow flag detects signed two's-complement arithmetic overflow.

Examples:

```text
127 + 1
```

produces:

```text
10000000
```

which cannot represent positive 128 in signed 8-bit two's-complement form, so overflow is asserted.

Another example:

```text
-128 - 1
```

is outside the signed 8-bit range of -128 to +127, so overflow is asserted.

## Project Structure

```text
alu_8bit/
├── rtl/
│   └── alu_8bit.v
├── tb/
│   └── alu_8bit_tb.v
├── screenshots/
│   └── alu_waveform.png
├── waves/
├── .gitignore
└── README.md
```

## Verification Methodology

The ALU is verified using a self-checking Verilog testbench.

For each directed test:

1. Inputs `A` and `B` are applied.
2. An opcode is selected.
3. The testbench waits for combinational propagation.
4. DUT outputs are compared against expected values.
5. The testbench reports PASS or FAIL.
6. Pass and failure counters are updated automatically.

The testbench verifies:

- Normal arithmetic behavior
- Unsigned carry-out
- Subtraction borrow behavior
- Signed positive overflow
- Signed negative overflow
- Zero results
- Negative results
- Logical operations
- Shifted-out carry bits
- Increment boundary cases
- Decrement boundary cases
- Invalid opcode behavior

## Verification Results

The complete directed test suite contains 27 tests.

```text
========================================
FINAL ALU VERIFICATION SUMMARY
========================================
PASSED: 27
FAILED: 0
TOTAL : 27
========================================
ALL TESTS PASSED
========================================
```

## Important Edge Cases Tested

| Test | Expected Behavior |
|---|---|
| `255 + 1` | Result `0`, Carry `1`, Zero `1` |
| `127 + 1` | Signed overflow |
| `-128 + -128` | Signed overflow and carry |
| `5 - 10` | Borrow occurs |
| `5 - 5` | Zero flag asserted |
| `-128 - 1` | Signed overflow |
| `127 - (-1)` | Signed overflow |
| Shift left with MSB `1` | Carry asserted |
| Shift right with LSB `1` | Carry asserted |
| Increment `255` | Result `0`, Carry `1` |
| Increment `127` | Signed overflow |
| Decrement `0` | Borrow occurs |
| Decrement `-128` | Signed overflow |
| Invalid opcode | Default zero output |

## Waveform Analysis

The simulation waveform was generated as a VCD file and analyzed using GTKWave.

![ALU GTKWave Simulation](screenshots/alu_waveform.png)

Signals analyzed include:

- `A[7:0]`
- `B[7:0]`
- `opcode[3:0]`
- `result[7:0]`
- `zero`
- `negative`
- `carry`
- `overflow`

## Tools Used

- Verilog HDL
- Icarus Verilog
- GTKWave
- Visual Studio Code
- Git
- GitHub

## Running the Simulation

### Compile

From the project root:

```bash
iverilog -Wall -o alu_sim rtl/alu_8bit.v tb/alu_8bit_tb.v
```

### Run

```bash
vvp alu_sim
```

The testbench automatically generates:

```text
waves/alu_8bit.vcd
```

### Open the Waveform

```bash
gtkwave waves/alu_8bit.vcd
```

## Design Notes

The ALU is implemented as combinational RTL using an `always @(*)` block.

Default assignments are provided at the beginning of the combinational block to avoid unintended latch inference.

A 9-bit temporary signal is used for arithmetic operations requiring explicit carry-out detection.

For subtraction and decrement operations, the carry flag follows a no-borrow convention:

```text
carry = 1 -> no borrow
carry = 0 -> borrow occurred
```

This convention is documented explicitly because carry/borrow semantics vary across processor architectures.

## Future Improvements

Possible extensions include:

- Parameterized ALU width
- Arithmetic right shift
- Rotate-left and rotate-right operations
- Comparison operations
- Constrained-random verification
- Functional coverage
- SystemVerilog assertions
- RTL synthesis using Yosys
- FPGA implementation

## Author

Developed as an RTL design and verification portfolio project.