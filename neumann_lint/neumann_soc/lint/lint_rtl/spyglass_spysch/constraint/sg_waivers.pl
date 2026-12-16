################################################################################
#This is an internally genertaed by spyglass to populate Waiver Info for Reports
#Note:Spyglass does not support any perl routine like "spyDecompileWaiverInfo"
#     The routine is purely for internal usage of spyglass
################################################################################


use SpyGlass;

spyClearWaiverHashInPerl(0);

spyComputeWaivedViolCount("totalWaivedViolationCount"=>'133',
                          "totalGeneratedCount"=>'0',
                          "totalReportCount"=>'0'
                         );

spyDecompileWaiverInfo("waive_cmd_id"=>'1',
                       "waiverCmd"=>'q%waive  -file "rtl/peripherals/src/uncore/plic_apb.sv" -rule "W398" -comment "Intentional casez priority: PLIC_INTPRIORITY0 (0x000000) is listed before 24\'h0000?? so priority 0 reads 0; first match wins."%',
                       "-file"=>'"rtl/peripherals/src/uncore/plic_apb.sv"',
                       "-rule"=>'"W398"',
                       "-comment"=>'"Intentional casez priority: PLIC_INTPRIORITY0 (0x000000) is listed before 24\'h0000?? so priority 0 reads 0; first match wins."',
                       "violations_waived"=>'113',
                       "partial_violations_waived"=>'',
                       "cmd_status"=>'1',
                       "waiverfile"=>'"neumann_lint.awl"',
                       "waiverline"=>'8'
                      );

spyDecompileWaiverInfo("waive_cmd_id"=>'2',
                       "waiverCmd"=>'q%waive  -file "rtl/peripherals/src/generic/mem/ram1p1rwbe.sv" -rule "W123" -comment "Tool limit: \'RAM(addrd) size too big, not processed\'. RAM array is written in the same file; use set_parameter handle_large_bus yes to analyse."%',
                       "-file"=>'"rtl/peripherals/src/generic/mem/ram1p1rwbe.sv"',
                       "-rule"=>'"W123"',
                       "-comment"=>'"Tool limit: \'RAM(addrd) size too big, not processed\'. RAM array is written in the same file; use set_parameter handle_large_bus yes to analyse."',
                       "violations_waived"=>'',
                       "partial_violations_waived"=>'',
                       "cmd_status"=>'1',
                       "waiverfile"=>'"neumann_lint.awl"',
                       "waiverline"=>'9'
                      );

spyDecompileWaiverInfo("waive_cmd_id"=>'3',
                       "waiverCmd"=>'q%waive  -file "rtl/peripherals/src/generic/mem/ram1p1rwbe.sv" -rule "SYNTH_5143" -comment "initial block = simulation preload only; ignored for synthesis by design."%',
                       "-file"=>'"rtl/peripherals/src/generic/mem/ram1p1rwbe.sv"',
                       "-rule"=>'"SYNTH_5143"',
                       "-comment"=>'"initial block = simulation preload only; ignored for synthesis by design."',
                       "violations_waived"=>'129 131',
                       "partial_violations_waived"=>'',
                       "cmd_status"=>'1',
                       "waiverfile"=>'"neumann_lint.awl"',
                       "waiverline"=>'12'
                      );

spyDecompileWaiverInfo("waive_cmd_id"=>'4',
                       "waiverCmd"=>'q%waive  -file "rtl/peripherals/src/uncore/uartPC16550D.sv" -rule "SYNTH_5166" -comment "write = simulation-only print in the UART model; ignored for synthesis by design."%',
                       "-file"=>'"rtl/peripherals/src/uncore/uartPC16550D.sv"',
                       "-rule"=>'"SYNTH_5166"',
                       "-comment"=>'"write = simulation-only print in the UART model; ignored for synthesis by design."',
                       "violations_waived"=>'130',
                       "partial_violations_waived"=>'',
                       "cmd_status"=>'1',
                       "waiverfile"=>'"neumann_lint.awl"',
                       "waiverline"=>'13'
                      );

spyDecompileWaiverInfo("waive_cmd_id"=>'5',
                       "waiverCmd"=>'q%waive  -rule "W415a" -comment "Default-then-override assignment style in always blocks (assign default, then override in case/if). Intended, no latch, no race."%',
                       "-rule"=>'"W415a"',
                       "-comment"=>'"Default-then-override assignment style in always blocks (assign default, then override in case/if). Intended, no latch, no race."',
                       "violations_waived"=>'16 17 18 19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 35 36 37 38 39 40 41 42 43 44 45 46 47 51 52 53 54 55 56 57 58 59 60 61 62 63 64 65 66 67 68 69 98 99 107 108 109 110 111 120 121 122 123',
                       "partial_violations_waived"=>'',
                       "cmd_status"=>'1',
                       "waiverfile"=>'"neumann_lint.awl"',
                       "waiverline"=>'16'
                      );

spyDecompileWaiverInfo("waive_cmd_id"=>'6',
                       "waiverCmd"=>'q%waive  -rule "STARC05-2.11.3.1" -comment "FSM next-state and state register written in one block (zero-riscy / Wally style). Synthesis-safe, verified."%',
                       "-rule"=>'q%STARC05-2.11.3.1%',
                       "-comment"=>'"FSM next-state and state register written in one block (zero-riscy / Wally style). Synthesis-safe, verified."',
                       "violations_waived"=>'48 70 71 72 73 74 75',
                       "partial_violations_waived"=>'',
                       "cmd_status"=>'1',
                       "waiverfile"=>'"neumann_lint.awl"',
                       "waiverline"=>'17'
                      );

spyDecompileWaiverInfo("waive_cmd_id"=>'7',
                       "waiverCmd"=>'q%waive  -rule "STARC05-2.2.3.3" -comment "Same signal assigned more than once in a sequential block (reset value, then update). Intended."%',
                       "-rule"=>'q%STARC05-2.2.3.3%',
                       "-comment"=>'"Same signal assigned more than once in a sequential block (reset value, then update). Intended."',
                       "violations_waived"=>'104 105 116 117 118 119',
                       "partial_violations_waived"=>'',
                       "cmd_status"=>'1',
                       "waiverfile"=>'"neumann_lint.awl"',
                       "waiverline"=>'18'
                      );

spyDecompileWaiverInfo("waive_cmd_id"=>'8',
                       "waiverCmd"=>'q%waive  -file "rtl/core/rv32i_cs_registers.v" -rule "W216" -comment "Range select on integer loop variable (rdi(4:0), pi(4:0)) for counter indexing; value range fits, synthesizes correctly."%',
                       "-file"=>'"rtl/core/rv32i_cs_registers.v"',
                       "-rule"=>'"W216"',
                       "-comment"=>'"Range select on integer loop variable (rdi(4:0), pi(4:0)) for counter indexing; value range fits, synthesizes correctly."',
                       "violations_waived"=>'49 50',
                       "partial_violations_waived"=>'',
                       "cmd_status"=>'1',
                       "waiverfile"=>'"neumann_lint.awl"',
                       "waiverline"=>'19'
                      );

spyDecompileWaiverInfo("waive_cmd_id"=>'9',
                       "waiverCmd"=>'q%waive  -file "rtl/peripherals/src/uncore/plic_apb.sv" -rule "W216" -comment "Range select on integer loop variable k(5:0) for source indexing; value range fits."%',
                       "-file"=>'"rtl/peripherals/src/uncore/plic_apb.sv"',
                       "-rule"=>'"W216"',
                       "-comment"=>'"Range select on integer loop variable k(5:0) for source indexing; value range fits."',
                       "violations_waived"=>'106',
                       "partial_violations_waived"=>'',
                       "cmd_status"=>'1',
                       "waiverfile"=>'"neumann_lint.awl"',
                       "waiverline"=>'20'
                      );

spyDecompileWaiverInfo("waive_cmd_id"=>'10',
                       "waiverCmd"=>'q%waive  -file "rtl/peripherals/src/uncore/uncore.sv" -rule "W240" -comment "HBURST/HPROT/HMASTLOCK not used: SoC uses AHB-Lite SINGLE, no protection, no locked transfers."%',
                       "-file"=>'"rtl/peripherals/src/uncore/uncore.sv"',
                       "-rule"=>'"W240"',
                       "-comment"=>'"HBURST/HPROT/HMASTLOCK not used: SoC uses AHB-Lite SINGLE, no protection, no locked transfers."',
                       "violations_waived"=>'78 79 80',
                       "partial_violations_waived"=>'',
                       "cmd_status"=>'1',
                       "waiverfile"=>'"neumann_lint.awl"',
                       "waiverline"=>'23'
                      );

spyDecompileWaiverInfo("waive_cmd_id"=>'11',
                       "waiverCmd"=>'q%waive  -file "rtl/peripherals/src/uncore/rom_ahb.sv" -rule "W240" -comment "ROM read is unconditional each cycle; HRESETn/HSELRom/HREADY/HTRANS not needed (Wally rom_ahb)."%',
                       "-file"=>'"rtl/peripherals/src/uncore/rom_ahb.sv"',
                       "-rule"=>'"W240"',
                       "-comment"=>'"ROM read is unconditional each cycle; HRESETn/HSELRom/HREADY/HTRANS not needed (Wally rom_ahb)."',
                       "violations_waived"=>'100 101 102 103',
                       "partial_violations_waived"=>'',
                       "cmd_status"=>'1',
                       "waiverfile"=>'"neumann_lint.awl"',
                       "waiverline"=>'24'
                      );

spyDecompileWaiverInfo("waive_cmd_id"=>'12',
                       "waiverCmd"=>'q%waive  -file "rtl/peripherals/src/uncore/gpio_apb.sv" -rule "W240" -comment "PSTRB unused: APB peripheral registers are word-written."%',
                       "-file"=>'"rtl/peripherals/src/uncore/gpio_apb.sv"',
                       "-rule"=>'"W240"',
                       "-comment"=>'"PSTRB unused: APB peripheral registers are word-written."',
                       "violations_waived"=>'114',
                       "partial_violations_waived"=>'',
                       "cmd_status"=>'1',
                       "waiverfile"=>'"neumann_lint.awl"',
                       "waiverline"=>'25'
                      );

spyDecompileWaiverInfo("waive_cmd_id"=>'13',
                       "waiverCmd"=>'q%waive  -file "rtl/peripherals/src/uncore/plic_apb.sv" -rule "W240" -comment "PSTRB unused: APB peripheral registers are word-written."%',
                       "-file"=>'"rtl/peripherals/src/uncore/plic_apb.sv"',
                       "-rule"=>'"W240"',
                       "-comment"=>'"PSTRB unused: APB peripheral registers are word-written."',
                       "violations_waived"=>'112',
                       "partial_violations_waived"=>'',
                       "cmd_status"=>'1',
                       "waiverfile"=>'"neumann_lint.awl"',
                       "waiverline"=>'26'
                      );

spyDecompileWaiverInfo("waive_cmd_id"=>'14',
                       "waiverCmd"=>'q%waive  -file "rtl/peripherals/src/uncore/spi_apb.sv" -rule "W240" -comment "PSTRB unused: APB peripheral registers are word-written."%',
                       "-file"=>'"rtl/peripherals/src/uncore/spi_apb.sv"',
                       "-rule"=>'"W240"',
                       "-comment"=>'"PSTRB unused: APB peripheral registers are word-written."',
                       "violations_waived"=>'124',
                       "partial_violations_waived"=>'',
                       "cmd_status"=>'1',
                       "waiverfile"=>'"neumann_lint.awl"',
                       "waiverline"=>'27'
                      );

spyDecompileWaiverInfo("waive_cmd_id"=>'15',
                       "waiverCmd"=>'q%waive  -file "rtl/peripherals/src/uncore/uart_apb.sv" -rule "W240" -comment "PSTRB unused: UART registers are byte-wide."%',
                       "-file"=>'"rtl/peripherals/src/uncore/uart_apb.sv"',
                       "-rule"=>'"W240"',
                       "-comment"=>'"PSTRB unused: UART registers are byte-wide."',
                       "violations_waived"=>'115',
                       "partial_violations_waived"=>'',
                       "cmd_status"=>'1',
                       "waiverfile"=>'"neumann_lint.awl"',
                       "waiverline"=>'28'
                      );

spyDecompileWaiverInfo("waive_cmd_id"=>'16',
                       "waiverCmd"=>'q%waive  -file "rtl/bus/ebu3.sv" -rule "W240" -comment "IFUHBUSREQ not read: IFU is lowest priority and is granted whenever DBG and LSU do not request."%',
                       "-file"=>'"rtl/bus/ebu3.sv"',
                       "-rule"=>'"W240"',
                       "-comment"=>'"IFUHBUSREQ not read: IFU is lowest priority and is granted whenever DBG and LSU do not request."',
                       "violations_waived"=>'76',
                       "partial_violations_waived"=>'',
                       "cmd_status"=>'1',
                       "waiverfile"=>'"neumann_lint.awl"',
                       "waiverline"=>'29'
                      );

spyDecompileWaiverInfo("waive_cmd_id"=>'17',
                       "waiverCmd"=>'q%waive  -file "rtl/peripherals/src/uncore/uncore.sv" -rule "W287b" -comment "UART modem outputs (RTSb, DTRb, OUT1b, OUT2b, TXRDYb, RXRDYb) unused: 2-wire UART (TX/RX only)."%',
                       "-file"=>'"rtl/peripherals/src/uncore/uncore.sv"',
                       "-rule"=>'"W287b"',
                       "-comment"=>'"UART modem outputs (RTSb, DTRb, OUT1b, OUT2b, TXRDYb, RXRDYb) unused: 2-wire UART (TX/RX only)."',
                       "violations_waived"=>'81 82 83 84 85 86',
                       "partial_violations_waived"=>'',
                       "cmd_status"=>'1',
                       "waiverfile"=>'"neumann_lint.awl"',
                       "waiverline"=>'30'
                      );

spyDecompileWaiverInfo("waive_cmd_id"=>'18',
                       "waiverCmd"=>'q%waive  -rule "W528" -comment "Set but not read: unused Wally/uncore outputs and optional status bits (reviewed list in lint_moresimple.rpt); removed by synthesis."%',
                       "-rule"=>'"W528"',
                       "-comment"=>'"Set but not read: unused Wally/uncore outputs and optional status bits (reviewed list in lint_moresimple.rpt); removed by synthesis."',
                       "violations_waived"=>'5 6 7 8 9 10 11 12 13 14 34 87 88 89 90 91 92 93 94 95 96 97 125 126 127 128',
                       "partial_violations_waived"=>'',
                       "cmd_status"=>'1',
                       "waiverfile"=>'"neumann_lint.awl"',
                       "waiverline"=>'31'
                      );

spyDecompileWaiverInfo("waive_cmd_id"=>'19',
                       "waiverCmd"=>'q%waive  -file "rtl/peripherals/src/generic/flop/flopen.sv" -rule "FlopEConst" -comment "RAM address register enable tied high by design (registered address every cycle)."%',
                       "-file"=>'"rtl/peripherals/src/generic/flop/flopen.sv"',
                       "-rule"=>'"FlopEConst"',
                       "-comment"=>'"RAM address register enable tied high by design (registered address every cycle)."',
                       "violations_waived"=>'148 149',
                       "partial_violations_waived"=>'',
                       "cmd_status"=>'1',
                       "waiverfile"=>'"neumann_lint.awl"',
                       "waiverline"=>'32'
                      );

spyDecompileWaiverInfo("waive_cmd_id"=>'20',
                       "waiverCmd"=>'q%waive  -file "rtl/peripherals/src/uncore/spi_fifo.sv" -rule "FlopEConst" -comment "FIFO pointer clock-enable tied high on the side that runs every PCLK (by design)."%',
                       "-file"=>'"rtl/peripherals/src/uncore/spi_fifo.sv"',
                       "-rule"=>'"FlopEConst"',
                       "-comment"=>'"FIFO pointer clock-enable tied high on the side that runs every PCLK (by design)."',
                       "violations_waived"=>'144 145 146 147',
                       "partial_violations_waived"=>'',
                       "cmd_status"=>'1',
                       "waiverfile"=>'"neumann_lint.awl"',
                       "waiverline"=>'33'
                      );

spyDecompileWaiverInfo("waive_cmd_id"=>'21',
                       "waiverCmd"=>'q%waive  -file "synth/rtl_synth/rom1p1r_bootrom.sv" -rule "FlopEConst" -comment "ROM read register enable tied high (ce = 1)."%',
                       "-file"=>'"synth/rtl_synth/rom1p1r_bootrom.sv"',
                       "-rule"=>'"FlopEConst"',
                       "-comment"=>'"ROM read register enable tied high (ce = 1)."',
                       "violations_waived"=>'150',
                       "partial_violations_waived"=>'',
                       "cmd_status"=>'1',
                       "waiverfile"=>'"neumann_lint.awl"',
                       "waiverline"=>'34'
                      );

spyDecompileWaiverInfo("waive_cmd_id"=>'22',
                       "waiverCmd"=>'q%waive  -file "rtl/sys/rst_sync.v" -rule "STARC05-1.3.1.3" -comment "test_mode_i bypass routes rst_ni directly to rst_no for scan (DFT requirement)."%',
                       "-file"=>'"rtl/sys/rst_sync.v"',
                       "-rule"=>'q%STARC05-1.3.1.3%',
                       "-comment"=>'"test_mode_i bypass routes rst_ni directly to rst_no for scan (DFT requirement)."',
                       "violations_waived"=>'143',
                       "partial_violations_waived"=>'',
                       "cmd_status"=>'1',
                       "waiverfile"=>'"neumann_lint.awl"',
                       "waiverline"=>'35'
                      );

spyWaiversDataCount("totalWaivers"=>'22',
"totalWaiversApplied"=>'22',
"totalWaiversWithRegExp"=>'0',
"totalWaiversWithRuleSpecified"=>'22',
"totalWaiversWithIpSpecified"=>'0',
"totalWaiversWithFileLine"=>'18',
                         );

spyProhibitWaiverRules(                         );

spySetWaivedViolationNumberHash("");

1;
