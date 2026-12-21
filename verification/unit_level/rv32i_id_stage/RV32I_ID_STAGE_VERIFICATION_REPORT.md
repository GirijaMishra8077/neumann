# RV32I ID Stage Unit-Level Verification Report

## 1. Overview

This report documents the unit-level verification of the Neumann RISC-V Instruction Decode (ID) Stage.

| Property | Description |
|---|---|
| DUT | `rv32i_id_stage.v` |
| Testbench top | `Id_tb_top.sv` |
| Simulator | QuestaSim |
| Verification language | SystemVerilog |
| Verification approach | Directed and constrained-random stimulus |
| Checking | Self-checking scoreboard |
| Additional verification | Assertions and functional coverage |

The objective is to verify instruction decoding, register-file interactions, operand selection, control sequencing, branch handling, multicycle operations, interrupt handling, debug interactions, and selected exception paths.

## 2. Verification Architecture

The testbench uses a transaction-based architecture.

| Component | Responsibility |
|---|---|
| `Id_Transaction.sv` | Defines transaction fields and transaction initialization |
| `Id_Generator.sv` | Generates directed and constrained-random stimulus |
| `Id_Driver.sv` | Drives transactions and updates fetch-side inputs |
| `Id_Monitor.sv` | Samples DUT inputs and outputs |
| `Id_Scoreboard.sv` | Checks selected DUT outputs against expected results |
| `Id_Coverage.sv` | Collects functional coverage |
| `Id_Environment.sv` | Connects and coordinates testbench components |
| `Id_Test.sv` | Configures and starts the test |
| `Id_interface.sv` | Provides the DUT-testbench interface |
| `Id_Assertions.sv` | Contains assertions and cover properties |
| `Id_tb_top.sv` | Instantiates and connects the DUT and testbench |

The DUT integrates the decoder, main controller, interrupt controller, register file, and ID-stage writeback/control logic.

## 3. Test Stimulus

The generator exercises instruction classes and control scenarios using directed and random stimulus.

The instruction classes include:

- LUI and AUIPC
- JAL and JALR
- Conditional branches
- Loads and stores
- OP and OPIMM instructions
- System and CSR instructions
- Selected system and exception-related cases

Additional directed scenarios exercise:

- Register initialization and register-file accesses
- Taken and not-taken branches
- Multicycle execution and wait conditions
- Debug register reads and writes
- Interrupt requests and interrupt control
- Sleep and fetch-enable behavior
- Exception-related instruction cases
- Load and store error inputs
- Misaligned memory accesses

The generator also applies randomized transactions using the configured transaction count.

The regression was executed with seed 42 and `NUMTXN=2000`.

## 4. Functional Checking

The scoreboard checks selected ID-stage outputs against its expected model.

The checked behavior includes:

- ID ready and valid handshaking
- Instruction-valid clearing
- Branch performance indication
- Debug register read data
- Execute-stage write data
- ALU operation and operand selection
- CSR access and operation controls
- Load/store request, write-enable, access type and sign extension
- Load event and branch-in-execute behavior
- PC redirection for selected branch and jump cases
- Register-file model updates for normal and debug writes

The scoreboard also records transaction totals, pass/fail counts, decoded instructions, register writes, debug reads, and stall cycles.

**Scoreboard limitation:** The scoreboard does not independently check every interrupt acknowledgement, exception cause, CSR save/restore, debug acknowledgement, debug trap, or controller-state output. Its writeback-state reference also uses a hierarchical DUT state signal. Therefore, the passing scoreboard result should be interpreted within the scope of the checks implemented in the testbench.

## 5. Assertion-Based Verification

The assertion file contains eight assertions covering selected ID-stage protocol and control conditions.

The assertions cover:

- Valid/ready and halt behavior
- Instruction-valid clearing
- Load-related stalls
- Jump-related stalls
- Multicycle completion
- Taken-branch handling
- Branch redirect behavior
- Register-file write-address validity

### Assertion Results

| Metric | Result |
|---|---:|
| Total assertions | 8 |
| Passed | 8 |
| Failed | 0 |
| Assertion coverage | 100% |

All four cover directives were also exercised.

| Cover property | Hits |
|---|---:|
| `c_load` | 279 |
| `c_ex_wait` | 183 |
| `c_taken` | 73 |
| `c_dbg_wr` | 111 |
| **Total cover properties** | **4/4** |

## 6. Functional Coverage

The functional coverage model includes:

- Instruction opcode classes
- Writeback FSM states
- Stall conditions
- Taken and not-taken branches
- Ready behavior
- PC redirection
- Misalignment conditions
- Debug access combinations
- Destination register zero/nonzero cases
- Multicycle instruction classes

### Coverage Results

| Coverage item | Covered |
|---|---:|
| Opcode bins | 10/10 |
| Writeback state bins | 2/2 |
| Stall bins | 3/3 |
| Branch outcome bins | 2/2 |
| Ready bins | 2/2 |
| PC-set bins | 2/2 |
| Misalignment bins | 2/2 |
| Debug access bins | 4/4 |
| Destination-register bins | 2/2 |
| Multicycle instruction bins | 5/5 |
| **Total functional coverage bins** | **34/34** |

**Functional coverage: 100%**

This represents complete coverage of the bins defined in the testbench coverage model. It does not mean that all RTL branches, conditions, or FSM transitions have been exercised.

## 7. Code Coverage Analysis

Coverage was collected using QuestaSim code coverage with branch, condition, expression, statement, and toggle metrics.

### Instance-Level Coverage

| DUT instance | Branch | Condition | Expression | Statement | Toggle |
|---|---:|---:|---:|---:|---:|
| Register file | 100%
