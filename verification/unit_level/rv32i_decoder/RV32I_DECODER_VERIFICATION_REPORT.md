# RV32I Decoder Verification Report

## 1. Overview

| Parameter | Description |
|---|---|
| DUT | `rv32i_decoder` |
| RTL File | `RTL/rv32i_decoder.v` |
| Testbench Top | `Decoder_tb_top` |
| Simulator | QuestaSim 2023.4_5 |
| Verification Language | SystemVerilog |
| Verification Approach | Constrained-random, transaction-based verification |
| Functional Checking | Independent reference-model scoreboard |
| Additional Verification | SystemVerilog Assertions and functional coverage |

### Objective

The objective of this verification is to validate the instruction decoding functionality of the RV32I decoder. The testbench exercises supported instruction classes, control-flow instructions, memory operations, arithmetic and logical operations, SYSTEM/CSR instructions, illegal instructions, and control conditions.

The verification checks the DUT outputs against an independently implemented reference model and monitors functional coverage and assertion properties.

## 2. Verification Architecture

The testbench follows a transaction-based architecture consisting of the following components:

| Component | Responsibility |
|---|---|
| `Decoder_Transaction.sv` | Defines randomized input transactions and stores DUT outputs. |
| `Decoder_Generator.sv` | Generates constrained-random instruction and control transactions. |
| `Decoder_Driver.sv` | Drives generated transactions into the DUT through the virtual interface. |
| `Decoder_Monitor.sv` | Samples DUT inputs and outputs and forwards transactions to the scoreboard and coverage collector. |
| `Decoder_Scoreboard.sv` | Implements an independent reference model and compares expected outputs against actual DUT outputs. |
| `Decoder_Coverage.sv` | Collects functional coverage for instruction classes, control conditions, output selections, and selected crosses. |
| `Decoder_Assertions.sv` | Contains assertion properties and cover properties for decoder behavior. |
| `Decoder_interface.sv` | Provides clocking blocks and signal connectivity between the testbench and DUT. |
| `Decoder_Env.sv` | Constructs and coordinates the generator, driver, monitor, scoreboard, and coverage collector. |
| `Decoder_tb_top.sv` | Instantiates the DUT and interface and starts the verification environment. |

### Transaction Flow

1. The generator creates randomized instruction transactions.
2. The driver applies the transactions to the DUT.
3. The monitor samples inputs and outputs at the negative clock edge.
4. The monitor sends transaction copies to the scoreboard and coverage collector.
5. The scoreboard independently predicts expected outputs and checks the DUT.
6. The coverage collector samples the monitored transactions.
7. The environment waits for all transactions to be processed before generating the final report.

## 3. Test Stimulus

The testbench uses constrained-random stimulus with a default transaction count of 1,000.

### Instruction Classes

The randomized opcode distribution includes:

- LUI
- AUIPC
- JAL
- JALR
- BRANCH
- LOAD
- STORE
- OPIMM
- OP
- SYSTEM
- FENCE
- Other and unsupported opcode values

### Additional Randomized Fields

The testbench also randomizes:

- `deassert_we_i`
- `data_misaligned_i`
- `branch_mux_i`
- `jump_mux_i`
- `illegal_c_insn_i`
- Instruction function fields and SYSTEM instruction encodings

The constraints bias stimulus toward important instruction classes and selected legal and illegal encodings while retaining randomized variation.

## 4. Functional Checking

The scoreboard implements an independent reference model to predict the expected decoder outputs.

It compares 23 output fields using case inequality (`!==`), allowing unknown values to be detected as mismatches.

The checked outputs include:

- Illegal instruction indication
- ECALL, EBREAK, and MRET indications
- Pipeline flush
- ALU operation and operand mux selections
- Immediate mux selections
- Register-file write enable
- CSR access, operation, and status
- Data request and write enable
- Data type and sign extension
- Data register offset
- Data load event
- Jump and branch indications

The scoreboard maintains transaction, pass, and failure counters.

## 5. Assertion-Based Verification

The testbench contains SystemVerilog assertion properties in `Decoder_Assertions.sv`.

The assertion set checks conditions including:

- Output validity and absence of unknown values
- Mutually exclusive system instruction outputs
- Register offset behavior
- Write-enable and request suppression
- Illegal compressed instruction handling
- Misaligned data handling
- Illegal opcode detection
- SYSTEM and CSR output restrictions
- Memory access behavior
- Load-event behavior
- Jump and branch control
- JAL and branch target selection

Additional cover properties are provided for important instruction classes and control conditions.

### Assertion Elaboration

The assertion module was compiled and its bound instance was confirmed in the elaborated QuestaSim hierarchy:

`/Decoder_tb_top/dut/u_assert (Decoder_Assertions)`

Assertion-specific pass/fail statistics were not printed in the current simulation logs. Therefore, successful binding is confirmed, but a numerical assertion pass rate is not reported.

## 6. Functional Coverage

The functional coverage model uses a SystemVerilog covergroup with `option.per_instance = 1`.

### Coverage Features

The coverage model includes:

- Instruction opcode classes
- Write-enable deassertion
- Data misalignment
- Branch and jump mux controls
- Illegal compressed instruction input
- Legal and illegal instruction outputs
- Branch function fields
- Load and store function fields
- OPIMM and OP function fields
- SYSTEM instruction encodings
- CSR function fields
- ALU operation selections
- Immediate mux selections
- CSR operation and status
- Load-event indication
- Data type and sign-extension behavior

### Cross Coverage

The model includes selected crosses between:

- Opcode and write-enable deassertion
- Opcode and data misalignment
- Opcode and illegal compressed instruction
- Opcode and jump mux selection
- Opcode and branch mux selection

### Coverage Reporting

The coverage collector reports aggregate coverage using `cg.get_coverage()`.

Individual coverpoint and cross-bin coverage values are not printed by the current reporting implementation. Therefore, the exact bins responsible for any remaining coverage gap cannot be identified from the existing logs alone.

### Measured Functional Coverage

| Random Seed | Functional Coverage |
|---:|---:|
| 42 | 99.83% |
| 1 | 99.58% |
| 7 | 100.00% |
| 123 | 100.00% |
| 2026 | 100.00% |

The results demonstrate consistently high functional coverage across the tested random seeds.

## 7. Simulation Results

### Regression Command

```bash
python3 scripts/run_sim.py --seed 42
```

The same regression was repeated with five different seeds.

### Transaction Accounting

Each run generated and processed 1,000 transactions.

| Metric | Per-Run Result |
|---|---:|
| Generated Transactions | 1,000 |
| Driven Transactions | 1,000 |
| Monitored Transactions | 1,000 |
| Scoreboard Transactions | 1,000 |
| Scoreboard Passed | 1,000 |
| Scoreboard Failed | 0 |

### Multi-Seed Regression Summary

| Seed | Total Transactions | Passed | Failed | Result |
|---:|---:|---:|---:|---|
| 42 | 1,000 | 1,000 | 0 | PASS |
| 1 | 1,000 | 1,000 | 0 | PASS |
| 7 | 1,000 | 1,000 | 0 | PASS |
| 123 | 1,000 | 1,000 | 0 | PASS |
| 2026 | 1,000 | 1,000 | 0 | PASS |
| **Total** | **5,000** | **5,000** | **0** | **PASS** |

### Compilation and Simulation Diagnostics

| Diagnostic | Result |
|---|---|
| Compilation Errors | 0 |
| Compilation Warnings | 1 |
| Simulation Errors | 0 |
| Simulation Warnings | 1 |
| Assertion Module | Compiled and bound |
| Assertion Instance | Confirmed in elaborated hierarchy |

The compilation warning concerns the `bind` directive being found in compilation-unit scope. QuestaSim recommends using `-mfcu -cuname` to ensure bind elaboration. The bound instance was subsequently confirmed through hierarchy inspection.

The simulation warning indicates that some optimizations are disabled because the `+acc` option is enabled. This is a performance-related warning rather than a functional failure.

No UCDB coverage database or WLF waveform file was generated by the current runner.

## 8. Conclusion

The `rv32i_decoder` module successfully passed the baseline regression and four additional random-seed regressions.

A total of 5,000 transactions were generated and checked, with all transactions passing the independent scoreboard comparison and no transaction-accounting discrepancies.

Functional coverage ranged from 99.58% to 100.00% across the five runs. The assertion module was successfully compiled and its bound instance was confirmed in the elaborated simulation hierarchy.

No RTL or testbench modifications were required during this baseline verification audit.

### Future Improvements

- Add detailed per-coverpoint and per-bin coverage reporting.
- Provide assertion-specific pass/fail statistics.
- Preserve UCDB coverage databases for subsequent analysis.
- Preserve waveform files when detailed debugging is required.
- Review the remaining coverage gap using detailed bin-level reports.

**Final Status: PASS — Baseline verification completed successfully.**
