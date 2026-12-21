# RV32I Controller Verification Report

## 1. Overview

| Parameter | Description |
|---|---|
| DUT | `rv32i_controller` |
| Testbench Top | `Ctrl_tb_top` |
| Simulator | QuestaSim |
| Verification Language | SystemVerilog |
| Verification Approach | Directed and constrained-random verification |
| Functional Checking | Independent cycle-accurate FSM reference model |
| Assertion-Based Verification | SystemVerilog Assertions with bind |
| Coverage | Functional coverage and RTL code coverage |

### Objective

The objective is to verify the functional correctness of the RV32I controller, including FSM transitions, instruction control, exception handling, interrupt handling, debug operation, sleep/wakeup behavior, and associated control outputs.

The verification environment uses directed scenarios followed by constrained-random stimulus. An independent reference-model scoreboard checks the DUT outputs, while assertions and functional coverage provide additional verification evidence.

## 2. Verification Architecture

| Component | Responsibility |
|---|---|
| `Ctrl_interface` | Connects the DUT and testbench through clocking blocks and shared signals. |
| `Ctrl_Transaction` | Defines randomized input transactions and stores sampled DUT responses. |
| `Ctrl_Generator` | Produces directed and constrained-random transactions. |
| `Ctrl_Driver` | Drives generated transactions into the DUT. |
| `Ctrl_Monitor` | Samples DUT inputs and outputs and forwards transaction information. |
| `Ctrl_Scoreboard` | Implements an independent FSM reference model and checks DUT outputs. |
| `Ctrl_Coverage` | Collects functional coverage for FSM states, transitions, PC selection, exception causes, and important control signals. |
| `Ctrl_Assertions` | Checks protocol and functional properties using SystemVerilog Assertions. |
| `Ctrl_Env` | Instantiates and coordinates the verification components. |

### Sampling Architecture

The driver uses a positive-edge clocking block with a drive skew, while the monitor samples using a negative-edge clocking block. This separates stimulus application from response observation and allows combinational outputs to settle before sampling.

## 3. Test Stimulus

The verification run uses a fixed random seed of 42.

| Stimulus Type | Count |
|---|---:|
| Directed stimulus | 377 |
| Constrained-random transactions | 2,000 |
| Total generated transactions | 2,377 |

The directed scenarios exercise:

- Reset and boot sequence.
- Branch and jump control.
- Instruction stalls and readiness conditions.
- Misaligned data handling.
- Illegal instruction handling.
- ECALL, MRET, EBREAK, CSR, and WFI scenarios.
- Interrupt handling with enabled and disabled conditions.
- Multicycle instruction behavior.
- Debug request, acknowledgement, and wait behavior.
- Sleep entry and wakeup through fetch, interrupt, and debug activity.

The constrained-random phase supplements these scenarios using weighted distributions for instruction, interrupt, debug, and controller input conditions.

## 4. Functional Checking

The scoreboard implements an independent cycle-accurate FSM model and checks 25 DUT outputs.

| Result | Count |
|---|---:|
| Monitor samples | 2,383 |
| Scoreboard samples | 2,383 |
| Passed comparisons | 2,383 |
| Failed comparisons | 0 |

**Scoreboard result: TEST PASSED**

The generator and driver each processed 2,377 transactions. The monitor and scoreboard recorded six additional samples. These additional observations are retained in the reported sample count; their precise origin was not conclusively established during this audit.

The scoreboard reported zero mismatches.

## 5. Assertion-Based Verification

The assertion module is bound to the DUT using:

`bind rv32i_controller Ctrl_Assertions u_assert(...)`

Ten assertion properties are present and were exercised during the coverage-enabled regression.

| Assertion | Purpose | Result |
|---|---|---|
| `a_legal_state` | Checks that the FSM state is legal. | Passed |
| `a_reset_state` | Checks reset-state behavior. | Passed |
| `a_boot` | Checks boot address selection. | Passed |
| `a_irq_ack` | Checks interrupt acknowledgement and associated exception controls. | Passed |
| `a_irq_to_decode` | Checks the IRQ_TAKEN transition to DECODE. | Passed |
| `a_save_onehot` | Checks mutually exclusive CSR save controls. | Passed |
| `a_mret_eret` | Checks MRET exception-return behavior. | Passed |
| `a_dbg_ack` | Checks debug acknowledgement conditions. | Passed |
| `a_sleep_quiet` | Checks quiet controller behavior in SLEEP. | Passed |
| `a_deassert_we` | Checks write-enable deassertion conditions. | Passed |

- Assertions covered: 10/10 (100%).
- Assertion failures: 0.
- Assertion errors in simulation log: 0.

Four cover properties were also exercised:

| Cover Property | Hits |
|---|---:|
| `c_sleep` | 25 |
| `c_dbg_sleep` | 9 |
| `c_irq` | 50 |
| `c_boot` | 1 |

All four cover properties recorded hits.

## 6. Functional Coverage

The functional covergroup reported:

**Functional coverage: 100.00%**

The coverage model includes:

- FSM state coverage.
- Selected FSM transition coverage.
- PC mux selection when `pc_set` is asserted.
- CSR exception-cause categories.
- Exception kill behavior.
- Debug trap behavior.
- Interrupt acknowledgement.
- Debug acknowledgement.

### Coverage Model Limitation

The functional FSM state coverpoint includes 12 states but omits `DBG_WAIT_BRANCH`, which is declared in the RTL and scoreboard state definitions.

Consequently, the reported 100% functional coverage applies to the bins defined in the existing covergroup. It should not be interpreted as complete coverage of every state declared by the RTL.

The coverage model should be reviewed in a future testbench improvement.

## 7. RTL Code Coverage

The following results are taken specifically from the DUT instance `/Ctrl_tb_top/dut`, rather than aggregate testbench-class coverage.

| Coverage Metric | Covered / Total | Percentage |
|---|---:|---:|
| Statement | 141 / 142 | 99.29% |
| Branch | 75 / 76 | 98.68% |
| Condition | 21 / 24 | 87.50% |
| Expression | 20 / 21 | 95.23% |
| Toggle | 102 / 104 | 98.07% |
| FSM States | 12 / 12 | 100.00% |
| FSM Transitions | 20 / 33 | 60.60% |

### 7.1 Branch Coverage

One branch remains uncovered.

The missing branch is associated with line 146:

`ctrl_fsm_ns = DBG_SIGNAL;`

This branch requires a debug request while the controller is in RESET and fetch enable is low.

The directed and random stimulus did not exercise this combination.

### 7.2 Condition Coverage

Three input-term outcomes remain uncovered:

| RTL Line | Condition | Missing Outcome |
|---|---|---|
| 185 | `fetch_enable_i || irq_req_ctrl_i` | `irq_req_ctrl_i` independently asserted |
| 202 | `id_ready_i && ~dbg_stall_i` | `dbg_stall_i` asserted |
| 205 | `irq_req_ctrl_i & irq_enable_int` | `irq_enable_int` deasserted |

These are meaningful stimulus opportunities. Targeted tests can be added to exercise the missing conditions without modifying the DUT.

### 7.3 FSM Coverage

All 12 FSM states detected by the simulator were visited.

However, only 20 of the 33 reported transitions were covered.

The uncovered transitions include:

- RESET to DBG_SIGNAL.
- FIRST_FETCH to IRQ_TAKEN.
- Twelve transitions to RESET associated with the asynchronous reset assignment.

The asynchronous reset transitions are reported at the state-register reset branch. They should be distinguished from ordinary FSM next-state transitions and should not automatically be treated as functional defects.

The missing FIRST_FETCH to IRQ_TAKEN transition is a meaningful stimulus opportunity and can be tested with an interrupt request while the controller is in FIRST_FETCH and interrupt enable is active.

### 7.4 Statement Coverage

One statement remains uncovered at line 146, corresponding to the RESET-to-DBG_SIGNAL path.

### 7.5 Toggle Coverage

The only untoggled DUT node is:

`exc_cause_o[5]`

The controller assigns interrupt causes using a leading zero:

`exc_cause_o = {1'b0, irq_id_ctrl_i};`

The exception constants identified in the RTL are also below `6'h20`.

For the currently implemented cause encodings, bit 5 is structurally constant. Its lack of toggling is therefore documented rather than treated as a functional failure.

## 8. Simulation Results

### Baseline Regression

Command:

`python3 scripts/run_sim.py --seed 42`

Results:

- Compilation successful.
- Generated transactions: 2,377.
- Scoreboard samples: 2,383.
- Passed comparisons: 2,383.
- Failed comparisons
