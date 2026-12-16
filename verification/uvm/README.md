# AES UVM Testbench

This is the UVM testbench for our AES-128 core. It drives keys and plaintext into the key scheduler + AES core and checks every ciphertext against a C reference model (tiny-AES).

## Software

- **Vivado 2024.2**: we use its built-in simulator (**xsim**) to compile and run everything
- **UVM 1.2**: comes with Vivado, nothing extra to install
- **tiny-AES (C)**: golden model, called from the scoreboard through DPI-C (`verification/dpi/`)
- **Web browser**: to view the coverage reports

Everything runs on Windows from **Command Prompt** (not PowerShell).

## Folder Structure

```
verification/uvm/
├── agent/       driver, monitor, sequencer, agent
├── env/         environment + scoreboard (golden model check + coverage)
├── sequences/   sequence item, base sequence, sequence library
├── tb/          interface + top-level testbench
├── tests/       base test + test library
├── run.bat      compiles and runs everything
└── sim/         all output goes here (made when you run)
```

## Running a Test

Open Command Prompt and run:

```
call C:\Xilinx\Vivado\2024.2\settings64.bat
cd /d "C:\Users\<your-username>\Repositories\aes-zynq-accelerator\verification\uvm"
run.bat
```

`run.bat` with no name runs `all_aes_test`. To run a specific test:

```
run.bat all_aes_test
run.bat simple_aes_test
run.bat kat_aes_test
run.bat zeros_aes_test
run.bat ones_aes_test
run.bat same_key_aes_test
run.bat random_aes_test
```

| Test | What it does |
| --- | --- |
| `all_aes_test` | Runs every sequence below in order, random last |
| `simple_aes_test` | 1 random block |
| `kat_aes_test` | FIPS-197 known answer (expects `69c4e0d86a7b0430d8cdb78070b4c55a`) |
| `zeros_aes_test` | Key and plaintext all zeros |
| `ones_aes_test` | Key and plaintext all ones |
| `same_key_aes_test` | 10 random plaintexts with one key |
| `random_aes_test` | 50-150 random keys and plaintexts |

A passing run ends with:

```
Num In:   118     Num Correct: 118
Num Incorrect: 0
Functional Coverage: 100.00%
Simulation PASSED
UVM_ERROR :    0
```

The full output is saved to `sim\<test_name>.log`:

```
type sim\all_aes_test.log
```

## Viewing the Waveform

Every run saves every signal to `sim\<test_name>.wdb`. To open it:

```
xsim sim\all_aes_test.wdb -gui
```

Then in the Tcl Console at the bottom, add the interface signals:

```
add_wave /aes_tb_top/if0/*
```

Select `key_i`, `data_i`, and `data_o`, right click, **Radix > Hexadecimal**. Use **Zoom Fit** (Ctrl+0) and then zoom into the start (0-350 ns) to see the first block: key load, `valid_i` pulse, then `valid_o` with the ciphertext about 11 cycles later.

To see the pipeline stages, click `dut` in the Scope panel and add `valid_r1` to `valid_r10` and `data_round_0` to `data_round_10`.

Note: the `.wdb` only has signals. The pass/fail score is in the log file, or you can run the test live in the GUI and see it in the Tcl Console:

```
cd sim
xsim aes_uvm_sim -gui -testplusarg "UVM_TESTNAME=all_aes_test"
```

Then type `run all` in the Tcl Console. Type `cd ..` when you're done to go back.

## Viewing Coverage

Every run also makes an HTML coverage report in `sim\cov_<test_name>\`. Open them in your browser:

```
start sim\cov_all_aes_test\codeCoverageReport\dashboard.html
start sim\cov_all_aes_test\functionalCoverageReport\dashboard.html
```

- **Code coverage**: click **Modules** (the number under Total Modules) to see `aes_core` and `key_schedule` separately. Click a module to see which lines were hit or missed. The dashboard summary also counts the UVM library and testbench code, so use the per-module numbers.
- **Functional coverage**: click **Groups > aes_cg** to see each coverpoint (key type, plaintext type, same key, top nibble of ciphertext) and its hit counts.

## Cleaning Up

All output is in `sim\`, so just delete it:

```
rmdir /s /q sim
```

## Known Limitations

- Blocks go through one at a time (the driver waits for each ciphertext), so back-to-back streaming isn't tested yet
- `out_ready` is always high, so the stall/hold logic in `aes_core` isn't covered yet
- `key_schedule` only pulses `key_ready` for one cycle, so `aes_tb_top.sv` holds it high for the core (RTL issue #1 in `docs/rtl_issues.md`)
- Toggle coverage shows 0%, still looking into it
