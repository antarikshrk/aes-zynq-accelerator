# Verification Environment

## How it fits together

```
tb_top
 ├── key_schedule + aes_core (DUT)
 ├── aes_if (virtual interface)
 └── aes_test
      └── aes_env
           ├── aes_agent
           │    ├── aes_sequencer   hands items to the driver
           │    ├── aes_driver      loads key, drives plaintext, toggles out_ready
           │    └── aes_monitor     watches pins, sends in/out items
           ├── aes_scoreboard       DPI golden model vs DUT output, in order
           └── aes_coverage         key/plaintext patterns, back-to-back, key change
```

## Files

| Path | What it is |
| --- | --- |
| `verification/golden_model/aes_ref.py` | Python reference; writes vector files |
| `verification/golden_model/check_vectors.c` | Checks tiny-AES against the vector files |
| `verification/vectors/` | `fips197_kat.txt` (7), `edge_vectors.txt` (36), `random_vectors.txt` (1000). Format: `key plaintext ciphertext` |
| `verification/dpi/aes_dpi.c` | DPI wrapper around tiny-AES, used by the scoreboard |
| `verification/uvm/aes_if.sv` | Interface: key, data and handshake signals |
| `verification/uvm/aes_seq_item.sv` | One block: key, plaintext, gap, ciphertext |
| `verification/uvm/aes_sequences.sv` | `aes_file_seq` (replays a vector file), `aes_rand_seq` (random keys/blocks) |
| `verification/uvm/aes_driver.sv` | Drives the DUT |
| `verification/uvm/aes_monitor.sv` | Samples the DUT |
| `verification/uvm/aes_agent.sv` | Sequencer + driver + monitor |
| `verification/uvm/aes_scoreboard.sv` | Expected vs actual |
| `verification/uvm/aes_coverage.sv` | Functional coverage |
| `verification/uvm/aes_env.sv` | Builds and connects agent, scoreboard, coverage |
| `verification/uvm/aes_tests.sv` | Tests below |
| `verification/uvm/aes_tb_pkg.sv` | Package that includes all classes + DPI import |
| `verification/uvm/tb_top.sv` | Clock, reset, DUT, starts UVM |

## Tests

| Test | Stimulus | Requirement |
| --- | --- | --- |
| `aes_kat_test` | `fips197_kat.txt` | VR-01 |
| `aes_edge_test` | `edge_vectors.txt` | VR-02 |
| `aes_rand_test` | 5 keys × 50 random blocks, random gaps | VR-03, VR-04, VR-06 |
| `aes_stall_test` | `aes_rand_test` + 30% output stalls | VR-05 |

Any vector file can be replayed with `+VEC_FILE=<path>` on `aes_kat_test`.

## Run (Vivado xsim, from `verification/uvm/`)

| Step | Command |
| --- | --- |
| Regenerate vectors | `python ../golden_model/aes_ref.py` |
| Check C model | `gcc -I../dpi ../golden_model/check_vectors.c ../dpi/aes.c -o check && ./check ../vectors/*.txt` |
| Compile DPI | `xsc ../dpi/aes_dpi.c ../dpi/aes.c` |
| Compile SV | `xvlog -sv -L uvm ../../rtl/aes_pkg.sv ../../rtl/key_scheduler.sv ../../rtl/aes_core.sv aes_if.sv aes_tb_pkg.sv tb_top.sv` |
| Elaborate | `xelab tb_top -L uvm -sv_lib dpi -timescale 1ns/1ps -debug typical -s aes_uvm_sim` |
| Run a test | `xsim aes_uvm_sim -R -testplusarg UVM_TESTNAME=aes_kat_test` |
| All at once | `./run.sh aes_rand_test` |

## Expected result today

All tests fail with "N blocks went in but never came out" until RTL issue #1 is fixed: the driver waits for `key_ready`, which drops one cycle later, so the core drops every block. `aes_stall_test` will keep failing until #2 and #3 are fixed.
