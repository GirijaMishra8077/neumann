# Compressed Decoder Verification Report

## 1. Overview

| Parameter | Description |
|---|---|
| DUT | `rv32i_compressed_decoder` |
| RTL File | `RTL/rv32i_compressed_decoder.v` |
| Testbench Top | `Cdec_tb_top` |
| Simulator | QuestaSim |
| Verification Language | SystemVerilog |
| Verification Approach | Directed exhaustive testing and constrained-random testing |
| Functional Checking | Independent reference-model scoreboard |
| Assertion-Based Verification | SystemVerilog Assertions (SVA) |
| Functional Coverage | SystemVerilog covergroup |
| Code Coverage | Branch, condition, expression, statement and toggle coverage |

### Objective

The objective of this verification is to validate the functionality of the RISC-V compressed instruction decoder.

The DUT identifies compressed instructions, expands supported 16-bit compressed encodings into their corresponding 32-bit base RISC-V instruction encodings, passes through standard 32-bit instructions, and identifies illegal or unsupported compressed encodings.

The verification environment uses an exhaustive sweep of all possible compressed 16-bit encodings, additional constrained-random transactions, an independent reference model, assertions, and functional coverage.

## 2. Verification Architecture

The testbench follows a SystemVerilog class-based verification architecture.

| Component | Responsibility |
|---|---|
| `Cdec_Transaction.sv` | Defines the transaction object containing instruction input and expected/observed output fields. |
| `Cdec_Generator.sv` | Generates exhaustive compressed instruction encodings and additional randomized transactions. |
| `Cdec_Driver.sv` | Drives instruction transactions into the DUT through the virtual interface. |
| `Cdec_Monitor.sv` | Samples DUT inputs and outputs and forwards observed transactions to the scoreboard and coverage collector. |
| `Cdec_Scoreboard.sv` | Implements an independent reference model and compares expected results against DUT outputs. |
| `Cdec_Assertions.sv` | Contains assertion properties for decoder functionality and output validity. |
| `Cdec_Coverage.sv` | Collects functional coverage for instruction quadrants, funct3 fields, register fields, and legality. |
| `Cdec_Env.sv` | Instantiates and coordinates the verification components. |
| `Cdec_interface.sv` | Provides signal connectivity and clocking blocks for the driver and monitor. |
| `Cdec_tb_top.sv` | Instantiates the DUT and verification environment and controls simulation execution. |

## 3. Test Stimulus

The verification uses two stimulus approaches.

### 3.1 Exhaustive Directed Testing

The generator iterates through all 65,536 possible 16-bit values and skips encodings whose lowest two bits are `2'b11`, since those represent standard 32-bit instruction encodings.

Consequently, all 49,152 possible compressed 16-bit encodings are exercised.

The upper 16 bits are randomized for each generated compressed encoding.

### 3.2 Constrained-Random Testing

An additional 1,000 randomized 32-bit instruction transactions are generated after the exhaustive sweep.

The regression was executed with a fixed seed:

```bash
python3 scripts/run_sim.py --seed 42 --cov
```

### 3.3 Total Stimulus

| Stimulus Category | Transactions |
|---|---:|
| Exhaustive compressed instruction sweep | 49,152 |
| Additional randomized transactions | 1,000 |
| **Total** | **50,152** |

## 4. Functional Checking

The scoreboard implements an independent instruction expansion reference model.

It checks:

- Correct identification of compressed and standard 32-bit instructions.
- Correct expansion of supported compressed instructions.
- Correct identification of illegal or unsupported encodings.
- Correct pass-through behavior for standard 32-bit instructions.
- Correct correspondence between the DUT output and the reference model.

### Scoreboard Results

| Metric | Result |
|---|---:|
| Total transactions checked | 50,152 |
| Passed transactions | 50,152 |
| Failed transactions | 0 |
| Illegal encodings detected | 20,965 |
| Overall scoreboard status | PASS |

All generated transactions were received and checked by the scoreboard.

The generator, driver, monitor, and scoreboard transaction counts were identical:

```text
[ENV] gen=50152 drv=50152 mon=50152 scb=50152
[SCB] total=50152 pass=50152 fail=0 illegal=20965
[SCB] TEST PASSED
```

## 5. Assertion-Based Verification

Six assertion properties were implemented to check important decoder behaviors.

| Assertion | Verification Objective | Result |
|---|---|---|
| `a_comp_flag` | Checks correct compressed-instruction identification. | PASS |
| `a_passthrough` | Checks that standard 32-bit instructions pass through unchanged and are not marked illegal. | PASS |
| `a_out_32bit` | Checks that legal compressed instructions expand into valid 32-bit instruction encodings. | PASS |
| `a_out_opcode` | Checks that legal expanded instructions use an allowed opcode. | PASS |
| `a_reserved_q0` | Checks illegal detection for reserved quadrant-0 funct3 encodings. | PASS |
| `a_no_x_out` | Checks that outputs are not unknown when the input is known. | PASS |

All six assertions reported zero failures.

### Assertion Coverage Properties

Three cover properties were also included:

| Cover Property | Purpose | Hits |
|---|---|---:|
| `c_ebreak` | Exercises the compressed EBREAK encoding. | 1 |
| `c_jr` | Exercises the compressed JR encoding. | 35 |
| `c_ill_q1` | Exercises an illegal quadrant-1 encoding. | 962 |

All three cover properties were exercised.

## 6. Functional Coverage

The functional coverage model checks instruction encoding characteristics and their combinations.

### 6.1 Coverage Features

- Instruction quadrant identification.
- Instruction funct3 field values.
- Destination register categories.
- Source register field categories.
- Legal and illegal instruction classification.
- Cross coverage between quadrant and funct3.
- Cross coverage of quadrant-2 funct3, destination register, and source register fields.

### 6.2 Detailed Functional Coverage

| Coverage Point | Bins Covered | Total Bins | Coverage |
|---|---:|---:|---:|
| Quadrant | 4 | 4 | 100% |
| Funct3 | 8 | 8 | 100% |
| Destination register | 3 | 3 | 100% |
| Source register field | 2 | 2 | 100% |
| Instruction legality | 2 | 2 | 100% |
| Quadrant × funct3 | 24 | 24 | 100% |
| Quadrant-2 funct3 × rd × rs2 | 48 | 48 | 100% |
| **Total** | **91** | **91** | **100%** |

### 6.3 Functional Coverage Result

```text
[COV] coverage = 100.00 %
```

All configured functional coverage bins were hit during the regression.

## 7. Simulation Results

### 7.1 Regression Execution

Command:

```bash
python3 scripts/run_sim.py --seed 42 --cov
```

### 7.2 DUT Code Coverage

The following results were obtained from the QuestaSim coverage report for the DUT instance `/Cdec_tb_top/dut`.

| Coverage Type | Covered | Total | Coverage |
|---|---:|---:|---:|
| Branch | 65 | 67 | 97.01% |
| Condition | 16 | 16 | 100.00% |
| Expression | 1 | 1 | 100.00% |
| Statement | 45 | 46 | 97.82% |
| Toggle | 68 | 68 | 100.00% |

### 7.3 Uncovered Coverage Items

Two branch bins and one statement remain uncovered.

- **RTL line 158:** This is the default branch of the quadrant-1 funct3 decoder. All eight possible funct3 values are explicitly covered by the case items, so this default branch is unreachable for a known two-state input.
- **RTL line 100:** This is the `2'b11` branch in the nested quadrant-1 decoder. Its branch coverage bin remained uncovered in the report despite the exhaustive compressed-encoding sweep. This is retained as an unexplained coverage gap; it has not produced a scoreboard mismatch or assertion failure.

The uncovered statement is associated with the default branch at line 158.

These gaps are documented rather than artificially eliminated by changing the RTL or weakening the coverage model.

### 7.4 Compilation Diagnostics

The compilation completed successfully with:

- 0 errors.
- 1 warning.

The warning concerns the `bind` construct being found in compilation-unit scope and recommends using `-mfcu -cuname`. The runner already uses `-mfcu`, and the bound assertions were included in the simulation coverage report.

### 7.5 Simulation Status

| Check | Result |
|---|---|
| Compilation | PASS |
| Exhaustive sweep | PASS |
| Randomized testing | PASS |
| Transaction accounting | PASS |
| Scoreboard | PASS |
| Assertions | PASS |
| Functional coverage | 100% |
| Simulation errors | None reported |

## 8. Conclusion

The `rv32i_compressed_decoder` successfully passed its unit-level verification regression.

The testbench exercised all 49,152 compressed 16-bit instruction encodings and an additional 1,000 randomized transactions, resulting in 50,152 checked transactions.

The scoreboard reported zero mismatches, all six assertions passed without reported failures, and all 91 functional coverage bins were hit.

The DUT achieved 97.01% branch coverage, 100% condition coverage, 100% expression coverage, 97.82% statement coverage, and 100% toggle coverage.

The two uncovered branch bins and the associated statement coverage limitation have been documented. Since the regression demonstrated no functional mismatches or assertion failures, no RTL or testbench modifications were made.

**Final Status: PASS — Baseline verification completed.**
