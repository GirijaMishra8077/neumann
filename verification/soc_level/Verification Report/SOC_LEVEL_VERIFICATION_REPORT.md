# Neumann SoC-Level Verification Report

## 1. Overview

This report documents the SoC-level functional verification and coverage analysis performed on the Neumann RISC-V processor system.

The verification evaluates the integrated SoC using architectural programs, boot-program tests, peripheral and interrupt tests, bus-interface tests, random instruction tests, and SDC boot tests.

The objectives are to:

- Verify integrated SoC functionality using the available regression suites.
- Check architectural execution against expected reference results.
- Verify peripheral, interrupt, boot, and bus-interface behaviour.
- Execute regression tests with clock gating enabled and disabled wherever supported.
- Collect and analyse Questa functional coverage.
- Review assertion, directive, and procedural checking mechanisms.
- Identify potential verification gaps for future improvement.

**Verification environment**

| Parameter | Configuration |
|---|---|
| DUT | Neumann RISC-V SoC |
| Verification level | SoC-level |
| Simulator | QuestaSim 2023.4_5 |
| Verification language | SystemVerilog / Verilog |
| Regression framework | Python-based test runners |
| Functional coverage | Questa coverage |
| Clock-gating configurations | CLK_GATING=1 and CLK_GATING=0, where supported |

## 2. Verification Architecture

The SoC-level verification environment is organised into six major test suites.

| Test suite | Verification objective |
|---|---|
| Test_via_sdc | Verify SDC-based boot and related control behaviour |
| Test_boot_programs | Verify boot-program execution and boot-time interactions |
| Test_arch | Verify RISC-V architectural instruction execution |
| Test_periph_irq | Verify peripheral and interrupt functionality |
| Test_bus | Verify bus-interface and debug-link transactions |
| Test_random | Verify processor behaviour using random instruction programs |

The regression is executed through the Python-based `run_all.py` script. The test runners invoke the selected simulator, execute the testbenches, collect results, and report PASS/FAIL status.

The coverage flow is executed separately through `run_coverage.py`. It enables coverage instrumentation, runs the supported test suites, merges the resulting UCDB databases, and generates summary, module-level, uncovered-point, and HTML reports.

## 3. Baseline Functional Regression

### 3.1 Regression Configuration

The complete baseline regression was executed using:

```bash
python3 run_all.py --sim questa --cg both
```

This configuration executes the supported suites with clock gating enabled and disabled.

### 3.2 Regression Results

| Test suite | CLK_GATING=1 | CLK_GATING=0 |
|---|---:|---:|
| Test_via_sdc | PASS 4/4 | SKIPPED |
| Test_boot_programs | PASS 12/12 | SKIPPED |
| Test_arch | PASS 65/65 | PASS 65/65 |
| Test_periph_irq | PASS 7/7 | PASS 7/7 |
| Test_bus | PASS 1/1 | PASS 1/1 |
| Test_random | PASS 100/100 | PASS 100/100 |
| **Total** | **189/189** | **173/173** |

### 3.3 Consolidated Results

| Metric | Result |
|---|---:|
| Total executed tests | 362 |
| Passed tests | 362 |
| Failed tests | 0 |
| Overall regression status | PASS |

All 362 executed tests passed.

`Test_via_sdc` and `Test_boot_programs` do not support the `CLK_GATING=0` configuration and were therefore skipped in that configuration. These skipped tests are not counted as failures.

The `C-cebreak-01` architectural test was intentionally skipped because its EBREAK behaviour enters debug mode and the required trap-handler flow using `mscratch/mtval` is unsupported by the current test environment. This is a documented test limitation rather than a regression failure.

### 3.4 Baseline Conclusion

The baseline regression completed successfully with zero reported test failures. The results demonstrate successful execution of the available SoC-level test suites under the supported clock-gating configurations.

## 4. Functional Coverage Analysis

### 4.1 Coverage Execution

Functional coverage was collected using:

```bash
python3 run_coverage.py --sim questa
```

The coverage flow completed successfully for all six supported suites.

| Metric | Result |
|---|---:|
| Test suites passed | 6/6 |
| Test executions merged | 189 |
| UCDB database | `coverage/questa/merged.ucdb` |
| Coverage configuration | CLK_GATING=1 |

Coverage collection was performed with clock gating enabled. The coverage results do not include a separate `CLK_GATING=0` coverage run.

### 4.2 Merged Coverage Summary

The merged Questa coverage database reported the following results:

| Coverage metric | Covered / Total | Percentage |
|---|---:|---:|
| Branches | 6209 / 10642 | 58.34% |
| Conditions | 407 / 1870 | 21.76% |
| Expressions | 2128 / 8846 | 24.05% |
| FSM states | 202 / 444 | 45.49% |
| FSM transitions | 183 / 954 | 19.18% |
| Statements | 12672 / 16762 | 75.59% |
| Toggles | 68309 / 150504 | 45.38% |
| **Overall filtered coverage** | — | **41.40%** |

The overall filtered coverage reported by the merged summary is **41.40%**.

The coverage database contains 759 instances. The summary also reported zero coverage-analysis errors and zero warnings.

### 4.3 Module-Level Coverage Observations

The module-level coverage analysis identified the following highlights:

| Module | Coverage observation |
|---|---|
| `rv32i_register_file` | 100% expression and statement coverage |
| `rv32i_if_stage` | 97.77% statement coverage |
| `rv32i_id_stage` | 92.92% statement coverage |
| `rv32i_load_store_unit` | 93.04% statement coverage |
| `rv32i_prefetch_buffer` | 100% FSM state and statement coverage |
| `rv32i_controller` | 30.30% FSM transition coverage |
| `rv32i_cs_registers` | 0% condition coverage |
| `plic_apb` | 5.60% expression coverage |

These results show that several processor datapath and control modules have high statement or state coverage, while some control, peripheral, and condition-related coverage categories remain comparatively low.

### 4.4 Uncovered Coverage Points

The uncovered-point report identifies remaining coverage opportunities in multiple SoC interfaces and control signals.

Examples include:

- GPIO input activity (`GPIOIN`).
- Address and transfer-control signals such as `HADDR` and `HBURST`.
- Bus-control signals such as `HMASTLOCK`.
- Boot-ROM ready and response signals.
- AHB response and selection signals.
- Peripheral ready signals such as `PREADY`.

Uncovered toggle points do not automatically indicate functional defects. They identify signal transitions that were not observed during the executed coverage workload.

### 4.5 Coverage Interpretation

The merged coverage summary reports 41.40% overall filtered coverage. The per-design-unit and detailed uncovered-point reports use different filtered scopes and therefore show different aggregate percentages.

These values must be interpreted independently rather than averaged or treated as equivalent measurements.

The coverage results indicate that additional directed tests and corner-case stimulus would be useful, particularly for control-flow transitions, bus handshaking, peripheral conditions, and interrupt-related scenarios.

## 5. Assertion and Directive Audit

### 5.1 Audit Objective

The assertion and directive audit examined the six SoC-level verification suites to identify:

- SystemVerilog Assertions (SVA).
- `assert property` definitions.
- `cover property` definitions.
- Procedural error checks.
- Testbench PASS/FAIL mechanisms.
- Assertion-specific and directive-specific simulation results.

### 5.2 Audit Scope

The following test suites were inspected:

1. `Test_via_sdc`
2. `Test_boot_programs`
3. `Test_arch`
4. `Test_periph_irq`
5. `Test_bus`
6. `Test_random`

The inspection included relevant SystemVerilog, Verilog, Python runner, log, and text-result files within these suites.

### 5.3 Suite-Level Findings

| Test suite | Functional checking observed |
|---|---|
| Test_via_sdc | Procedural error counter and boot-status, trap, timeout, golden-data, result-count, ROM-boundary, and SDC chip-select checks |
| Test_boot_programs | Debug-link response, memory write/read, mailbox, golden-data, result-count, boot-status, and timeout checks |
| Test_arch | Program-image validation, execution completion, timeout handling, and regression PASS/FAIL aggregation |
| Test_periph_irq | Image validation, golden-result comparison, result-count, completion, timeout, and error-counter checks |
| Test_bus | Debug-link transactions, memory write acknowledgement, read-data comparisons, framing-error handling, single-step PC movement, and golden-result checks |
| Test_random | Program-image loading, execution completion, timeout handling, and simulator/reference-result aggregation |

### 5.4 Assertion and Directive Findings

The source inspection identified procedural checking mechanisms in the testbenches and software-side checks in the Python support scripts.

The search also identified:

- A procedural SDC chip-select check in `Test_via_sdc/tb/tb_sdc_boot.sv`.
- A Python program-generation assertion in `Test_boot_programs/programs/gen_golden.py`.

These checks are not equivalent to hardware SVA properties.

Within the inspected six-suite scope, no explicit `assert property` definitions or `cover property` definitions were identified. The inspected simulation logs also did not provide assertion-specific pass/fail counts or cover-property execution results.

### 5.5 Consolidated Audit Summary

| Verification mechanism | Audit result |
|---|---|
| Procedural testbench checking | Present |
| Testbench error counters | Present |
| Test-level PASS/FAIL reporting | Present |
| Python regression result aggregation | Present |
| Explicit SVA property definitions | Not identified in inspected scope |
| Explicit SVA cover-property definitions | Not identified in inspected scope |
| Assertion-specific pass/fail counts | Not available in inspected logs |
| Cover-property execution results | Not available in inspected logs |

### 5.6 Audit Conclusion

The inspected SoC-level suites use functional testbench checks and regression-level PASS/FAIL mechanisms to validate expected behaviour.

However, explicit SVA assertion and cover-property definitions were not identified in the inspected six-suite source scope. Consequently, assertion-specific pass/fail counts and cover-property results cannot be reported from the inspected evidence.

This conclusion is limited to the inspected SoC-level suites and does not establish that no assertions exist elsewhere in the repository or in other verification environments.

## 6. Verification Limitations and Future Improvements

Although the baseline regression passed, the coverage results and source audit indicate several opportunities for improving verification completeness.

### 6.1 Functional Coverage Improvements

Additional directed stimulus can target:

- Pipeline hazards, stalls, and flush conditions.
- Bus arbitration and extended wait-state behaviour.
- Interrupt arrival during pipeline stalls and exception handling.
- Debug requests during active bus transactions.
- Reset during active transactions or pending interrupts.
- Clock-gating entry, exit, and wake-up scenarios.
- Memory-boundary and simultaneous-access conditions.
- Boot-memory boundary and interruption scenarios.

These are proposed verification opportunities, not confirmed RTL defects.

### 6.2 Assertion-Based Verification Improvements

Future verification development could introduce suitable SVA checks for:

- Reset behaviour and reset recovery.
- Valid/ready protocol stability.
- Bus request and response sequencing.
- FIFO overflow and underflow prevention.
- Interrupt request and acknowledgement sequencing.
- Pipeline control and stall behaviour.
- FSM legal-state transitions.
- Memory transaction completion.

Corresponding cover properties could be introduced to measure whether important protocol sequences and corner cases are exercised.

### 6.3 Coverage Closure

The uncovered-point report should be used to identify meaningful functional gaps. Unreachable, irrelevant, or intentionally excluded coverage points should be reviewed and documented rather than treated as mandatory stimulus targets.

Future coverage runs should also consider collecting equivalent coverage data with clock gating disabled where the verification infrastructure supports it.

## 7. Final Results

The SoC-level verification completed with the following results:

| Verification activity | Result |
|---|---|
| Baseline regression | PASS |
| Total executed tests | 362 |
| Passed tests | 362 |
| Failed tests | 0 |
| Coverage-mode suites | 6/6 passed |
| Coverage database merge | Successful |
| Overall filtered coverage | 41.40% |
| Coverage-analysis errors | 0 |
| Coverage-analysis warnings | 0 |
| Procedural functional checking | Identified |
| Explicit SVA properties | Not identified in inspected scope |

The baseline regression demonstrates successful execution of all 362 tests supported by the selected regression configurations.

Functional coverage collection completed successfully, producing a merged Questa database and supporting reports. The coverage results identify areas where additional stimulus may improve verification completeness.

The assertion audit confirms the presence of procedural checking and regression-level result reporting. Explicit SVA property definitions and cover-property results were not identified within the inspected six-suite scope.

**Overall conclusion:** The available SoC-level regression passed with zero test failures. Coverage analysis and source inspection provide a basis for future verification improvements, particularly in control-flow, bus-interface, peripheral, and assertion-based verification.

## 8. Evidence and Supporting Files

The following files provide supporting evidence for the verification activities.

### 8.1 Baseline Regression

- `SOC_LEVEL_QUESTA_BASELINE.txt` — baseline regression log, if available and complete.
- `run_all.py` — full regression entry point.
- Individual suite testbenches and runner scripts — test execution and functional checking implementation.

### 8.2 Functional Coverage

- `coverage/questa/merged.ucdb` — merged Questa coverage database.
- `coverage/questa/summary.txt` — merged coverage summary.
- `coverage/questa/by_module.txt` — module-level coverage results.
- `coverage/questa/uncovered.txt` — uncovered coverage points.
- `coverage/questa/html/index.html` — HTML coverage report.

### 8.3 Source and Assertion Audit

- `SOC_LEVEL_SOURCE_REVIEW.txt` — source and regression-flow review.
- `REPORT_EVIDENCE/SOC_LEVEL_ASSERTION_AUDIT.txt` — detailed assertion and directive audit.

### 8.4 Consolidated Evidence

- `REPORT_EVIDENCE/SOC_LEVEL_Verification.txt` — collected coverage evidence and supporting results.

---

**Report status:** Completed  
**Verification scope:** Neumann SoC-level regression and functional coverage  
**Simulator:** QuestaSim 2023.4_5
