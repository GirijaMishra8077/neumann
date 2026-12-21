# RV32I Execution Block Verification Report

## 1. Overview

| Item | Description |
|---|---|
| DUT | `rv32i_ex_block` |
| Testbench Top | `Ex_tb_top` |
| Simulator | QuestaSim |
| Verification Language | SystemVerilog |
| Verification Approach | Transaction-based, directed and constrained-random verification |
| Functional Checking | Independent reference model and scoreboard |
| Additional Verification | SystemVerilog Assertions and functional coverage |

### Objective

Verify the execution block's ALU operation handling, arithmetic and comparison outputs, jump-target generation, and LSU readiness behavior.

The execution block is a combinational wrapper around `rv32i_Alu`. The verification checks the relationship between the ALU outputs and the execution-stage outputs, including the LSU handshake behavior.

## 2. Verification Architecture

| Component | Responsibility |
|---|---|
| `Ex_Transaction.sv` | Defines transaction fields and constrained-random stimulus |
| `Ex_Generator.sv` | Generates directed and random transactions |
| `Ex_Driver.sv` | Drives transactions into the DUT |
| `Ex_Monitor.sv` | Samples DUT inputs and outputs |
| `Ex_Scoreboard.sv` | Independently calculates expected results and checks DUT outputs |
| `Ex_Coverage.sv` | Collects functional coverage |
| `Ex_Assertions.sv` | Contains assertions and cover properties |
| `Ex_Env.sv` | Builds and coordinates the verification environment |
| `Ex_interface.sv` | Provides clocking blocks and signal connectivity |
| `Ex_tb_top.sv` | Instantiates the DUT and testbench environment |

## 3. Test Stimulus

The generator supports 22 ALU operations:

- Arithmetic: ADD, SUB
- Logical: AND, OR, XOR
- Shifts: SLL, SRL, SRA
- Comparisons: EQ, NE, GTU, GEU, LTU, LEU, GTS, GES, LTS, LES
- Set-less-than operations: SLTS, SLTU, SLETS, SLETU

Directed stimulus includes:

- Corner operand values: zero, all ones, maximum positive, and minimum negative.
- Operand equality and adjacent-value relationships.
- Sign-different operand combinations.
- Shift amounts from 0 through 63 for SLL, SRL, and SRA.
- All four combinations of LSU enable and LSU ready.
- Additional constrained-random transactions.

The baseline and coverage-enabled regressions each used seed 42 and 1,000 random transactions.

## 4. Functional Checking

The scoreboard uses independent reference calculations for:

- ALU main result.
- Adder result.
- Jump target.
- Branch decision.
- Execution-stage readiness.

It compares the expected and observed values using case inequality (`!==`), allowing detection of X and Z mismatches.

The scoreboard checks all five output categories, with branch checking applied to comparison operations.

## 5. Assertion-Based Verification

The assertion suite contains eight assertions covering:

- Jump target equality with the ALU adder result.
- Execution readiness when LSU is disabled.
- Execution readiness following LSU readiness when LSU is enabled.
- ADD result correctness.
- SUB result correctness.
- EQ branch behavior.
- NE branch behavior.
- Absence of unknown values on selected DUT outputs.

All eight assertions were covered, with zero failures.

Three cover properties were also exercised:

| Cover Property | Hits |
|---|---:|
| LSU stall | 159 |
| LSU done | 141 |
| LTS taken | 128 |

All three cover properties were hit.

## 6. Functional Coverage

The functional covergroup achieved **100% coverage (191/191 bins)**.

| Coverage Item | Covered Bins | Total Bins |
|---|---:|---:|
| ALU operation | 22 | 22 |
| Operand A categories | 6 | 6 |
| Operand B categories | 5 | 5 |
| Branch outcome | 2 | 2 |
| LSU enable/ready combinations | 4 | 4 |
| Operation × branch cross | 20 | 20 |
| Operation × operand A cross | 132 | 132 |
| **Total** | **191** | **191** |

The functional coverage result represents the testbench covergroup, not DUT code coverage.

## 7. Simulation Results

### Baseline Regression

Command:

```bash
python3 scripts/run_sim.py --clean --seed 42
```

| Metric | Result |
|---|---:|
| Directed transactions | 5,674 |
| Random transactions | 1,000 |
| Total generated transactions | 6,674 |
| Driver transactions | 6,674 |
| Monitor samples | 6,674 |
| Scoreboard checks | 6,674 |
| Scoreboard passes | 6,674 |
| Scoreboard failures | 0 |
| Functional coverage | 100% |
| Simulation result | PASS |

### Coverage-Enabled Regression

Command:

```bash
python3 scripts/run_sim.py --cov --seed 42
```

The coverage-enabled regression also passed.

### DUT Code Coverage

Coverage was evaluated separately for the execution block and its instantiated ALU.

| DUT Instance | Metric | Coverage |
|---|---|---:|
| `rv32i_ex_block` | Statement | 100% |
| `rv32i_ex_block` | Branch | 100% |
| `rv32i_ex_block` | Toggle | 100% |
| Instantiated `rv32i_Alu` | Statement | 100% |
| Instantiated `rv32i_Alu` | Branch | 100% |
| Instantiated `rv32i_Alu` | Condition | 100% |
| Instantiated `rv32i_Alu` | Expression | 100% |
| Instantiated `rv32i_Alu` | Toggle | 99.74% |

### Toggle Coverage Limitation

One ALU toggle bin remains uncovered: `adder_in_a[0]`.

The RTL assigns:

```verilog
assign adder_in_a = {operand_a_i, 1'b1};
```

Consequently, `adder_in_a[0]` is structurally constant at logic 1 and cannot transition. This is an expected limitation of toggle coverage, not a functional verification failure.

No RTL or testbench modification is required to address this structurally unreachable toggle bin.

The QuestaSim filtered aggregate coverage figure is not used as DUT-only coverage because it includes additional testbench/interface instances.

## 8. Conclusion

The `rv32i_ex_block` verification completed successfully.

- Baseline regression passed with 6,674 transactions.
- All 6,674 scoreboard checks passed with zero mismatches.
- Functional coverage reached 100% (191/191 bins).
- All eight assertions passed with zero failures.
- All three assertion cover properties were exercised.
- The execution block achieved 100% statement, branch, and toggle coverage.
- The instantiated ALU achieved 100% statement, branch, condition, and expression coverage, with 99.74% toggle coverage.
- The remaining ALU toggle-coverage gap is due to a structurally constant bit.

**Final Status: PASS**

No RTL or testbench changes were necessary.
