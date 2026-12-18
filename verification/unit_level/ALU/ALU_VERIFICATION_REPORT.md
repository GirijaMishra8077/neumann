# ALU Unit-Level Verification Report

## 1. Overview

This report documents the unit-level verification of the Neumann RISC-V Arithmetic Logic Unit (ALU).

| Property | Description |
|---|---|
| DUT | `rv32i_Alu.v` |
| Testbench top | `alu_top.sv` |
| Simulator | QuestaSim 2023.4_5 |
| Verification language | SystemVerilog |
| Verification approach | Directed and constrained-random stimulus |
| Checking | Self-checking scoreboard |
| Additional verification | Assertions and functional coverage |

The objective is to verify the ALU operations using directed and random stimulus, functional checking, assertions, and functional coverage.

## 2. Verification Architecture

The testbench uses a transaction-based architecture consisting of:

| Component | Responsibility |
|---|---|
| `transaction.sv` | Defines the transaction data structure |
| `generator.sv` | Generates directed and random transactions |
| `driver.sv` | Drives transactions to the DUT |
| `monitor.sv` | Samples DUT inputs and outputs |
| `scoreboard.sv` | Checks DUT outputs against expected results |
| `coverage_inf.sv` | Collects functional coverage |
| `environment.sv` | Connects and coordinates testbench components |
| `test.sv` | Configures and starts the verification |
| `alu_if.sv` | Provides the DUT-testbench interface |
| `alu_assertions.sv` | Contains SystemVerilog assertions |
| `alu_top.sv` | Instantiates and connects the DUT and testbench |

## 3. Test Stimulus

The testbench verifies 22 ALU operations.

For each operation, the generator produces:

- 81 directed operand combinations using 9 corner-case values.
- 200 random transactions.

The directed operand values are:

- 0x00000000
- 0x00000001
- 0x00000002
- 0x0000001E
- 0xFFFFFFFF
- 0x7FFFFFFF
- 0x80000000
- 0xA5A5A5A5
- 0x5A5A5A5A

Total expected transactions:

22 x (81 + 200) = 6,182

## 4. Functional Checking

The scoreboard checks the DUT outputs against the expected results.

The checked outputs include:

- `result_o`
- `adder_result_o`
- `comparison_result_o`
- `is_equal_result_o`

The scoreboard tracks the number of checked transactions, passes, and failures.

## 5. Assertion-Based Verification

The assertion file contains 15 assertions covering selected ALU operations and output conditions.

The assertions include checks for:

- Unknown output detection
- Addition and subtraction
- Equality and comparison operations
- Signed and unsigned comparisons
- Logical operations
- Shift operations

### Assertion Results

| Metric | Result |
|---|---:|
| Total assertions | 15 |
| Passed | 15 |
| Failed | 0 |
| Assertion coverage | 100% |

All four cover directives were also exercised.

## 6. Functional Coverage

The functional coverage model includes:

- All 22 ALU operations
- Operand corner-case values
- Positive and negative operand signs
- Comparison output states
- Equality output states
- Shift amounts
- Shift operation coverage
- Signed and unsigned operand relationships
- Operation/comparison and operand-sign crosses
- Shift operation/shift amount cross

### Coverage Results

| Coverage item | Covered |
|---|---:|
| ALU operation bins | 22/22 |
| Operand A bins | 5/5 |
| Operand B bins | 5/5 |
| Operand sign bins | 4/4 |
| Comparison result bins | 2/2 |
| Equality output bins | 2/2 |
| Shift amount bins | 6/6 |
| Shift operation bins | 1/1 |
| Unsigned relationship bins | 3/3 |
| Signed relationship bins | 3/3 |
| Operation/comparison cross | 44/44 |
| Operand sign cross | 4/4 |
| Shift operation/amount cross | 6/6 |
| **Total covergroup bins** | **107/107** |

**Functional coverage: 100%**

## 7. Simulation Results

The testbench was executed using:

```bash
python3 run.py
```

### Final Simulation Results

| Metric | Result |
|---|---:|
| Expected transactions | 6,182 |
| Generated transactions | 6,182 |
| Driven transactions | 6,182 |
| Monitored transactions | 6,182 |
| Scoreboard transactions | 6,182 |
| Coverage samples | 6,182 |
| Passed transactions | 6,182 |
| Failed transactions | 0 |

**Simulation status: PASS**

Compilation completed with zero errors and zero warnings.

## 8. Conclusion

The ALU testbench successfully completed 6,182 transactions across 22 ALU operations.

All transactions passed the scoreboard checks. All 15 assertions passed, and the defined functional coverage model reached 100%.

These results demonstrate successful verification against the implemented testbench checks and coverage model. They do not constitute exhaustive verification of every possible 32-bit operand combination.
