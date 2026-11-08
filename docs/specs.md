# Specs

Each phase has exit criteria. A phase is done only when its criteria pass. Requirements are tracked by ID.

## Phases

| Phase | Goal | Exit criteria | Owner | Target | Status |
| --- | --- | --- | --- | --- | --- |
| **P0** Spec | Interfaces, block diagram, round structure | Spec doc agreed | Both | Oct | ✅ Done |
| **P1** Core RTL | `aes_core`, `key_schedule`, `key_gpio` | Sanity KAT passes; RTL issues 1–4 fixed | Antariksh | Nov 8 | 🟡 Fixes open |
| **P2** Golden model | Reference model and vectors | Python and C agree on every vector | Ashish | Nov 8 | ✅ Done |
| **P3** UVM: core | UVM env on `key_schedule` + `aes_core` | VR-01 to VR-09 pass | Ashish | Nov 15 | 🟡 Env written, not run |
| **P4** Coverage: core | Close core coverage | VR-10 at 100% | Ashish | Nov 15 | ⬜ |
| **P5** System RTL | Ingress, FIFOs, streamer, egress, top | All blocks in repo and compile | Antariksh | Nov 15 | ⬜ |
| **P6** UVM: system | `key_gpio`, FIFO, full-system TBs | VR-11, VR-12 pass | Ashish | Nov 22 | ⬜ |
| **P7** Integration | Vivado block design, bitstream, timing | Bitstream meets 100 MHz | Antariksh | Nov 22 | ⬜ |
| **P8** Board | Vitis driver, KAT on hardware | VR-13 passes | Both | Nov 29 | ⬜ |
| **P9** Final | Report, demo | Done | Both | Dec 1 | ⬜ |

## Verification requirements

| ID | Requirement | Checked by | Phase | Status |
| --- | --- | --- | --- | --- |
| VR-01 | Ciphertext matches FIPS-197 / SP 800-38A known answers | `aes_kat_test` | P3 | ⛔ Blocked by RTL #1 |
| VR-02 | Correct for all-0, all-1 and one-hot keys and plaintexts | `aes_edge_test` | P3 | ⛔ Blocked by RTL #1 |
| VR-03 | Correct for random keys and plaintexts | `aes_rand_test` | P3 | ⛔ Blocked by RTL #1 |
| VR-04 | Accepts one block per cycle back to back | `aes_rand_test` + `cp_b2b` | P3 | ⛔ Blocked by RTL #1 |
| VR-05 | No block lost or duplicated under output backpressure | `aes_stall_test` | P3 | ⛔ Blocked by RTL #2, #3 |
| VR-06 | Correct after a key change between bursts | `aes_rand_test` + `cp_new_key` | P3 | ⛔ Blocked by RTL #1 |
| VR-07 | `done` exactly 11 cycles after a block is accepted (no stall) | Assertion | P3 | ⬜ To write |
| VR-08 | Reset mid-stream empties the pipeline, no stray output | `aes_reset_test` | P3 | ⬜ To write |
| VR-09 | `key_ready` stays high after expansion until next load | Assertion | P3 | ⬜ To write |
| VR-10 | Functional coverage 100% | `aes_coverage` | P4 | ⬜ |
| VR-11 | AXI-Lite key writes load the right key; no hang on back-to-back writes | `key_gpio` TB | P6 | ⬜ |
| VR-12 | Full system streams 10k vectors with backpressure on both sides | `tb_full_system` | P6 | ⬜ |
| VR-13 | Every KAT passes on the Zybo | `test_kat.c` | P8 | ⬜ |

## Session log

| # | Date | Phase | What was done | Output |
| --- | --- | --- | --- | --- |
| 1 | Nov 2 | P1 | Reviewed repo, proposal and spec. Found RTL bugs. Split ownership. Set Dec 1 target | `rtl_issues.md`, roadmap |
| 2 | Nov 8 | P2, P3 | Python golden model + 1,043 vectors, cross-checked against tiny-AES. Rewrote DPI wrapper. Built UVM env (agent, scoreboard, coverage, 4 tests). Created docs folder | `verification/`, `docs/` |
