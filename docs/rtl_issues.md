# RTL Issues

Found by code review on Nov 2. Issues 1–4 block verification.

| # | File | Problem | Fix | Status |
| --- | --- | --- | --- | --- |
| 1 | `key_scheduler.sv` | `key_ready` high for only one cycle; `aes_core` zeros keys when it's low | Make `key_ready` sticky until reset or next `key_load` | Open |
| 2 | `aes_core.sv` | Stages drop `valid` when `sync_out_fifo_ready` is low | Hold data and valid in every stage on stall | Open |
| 3 | `aes_core.sv` | Stage 1 isn't gated by the stall | Gate stage 1 with the same enable | Open |
| 4 | `key_gpio.sv` | GO requires `key_ready`, which needs a load first: deadlock | GO on `!is_computing` only | Open |
| 5 | `key_gpio.sv` | Compile errors (`\|\| )`, `8*b`, `ADDR_CONTROL`, `sys_clk`) | Fix syntax and names | Open |
| 6 | `key_gpio.sv` | `status_reg` has two drivers | Keep one | Open |
| 7 | `key_gpio.sv` | `bvalid` never cleared | Clear on `bvalid && bready` | Open |
| 8 | `key_gpio.sv` | 6-bit address params vs 8-bit compare; `wstrb_fifo` 32-bit | Fix widths | Open |
| 9 | `key_gpio.sv` | No read channel or STATUS register | Add AR/R and STATUS at `0x14` | Open |
| 10 | `aes_core.sv` | `assign` inside `always_comb` | Remove `assign` | Open |
| 11 | `aes_core.sv` | Clear loop `j < 3` leaves a latch on row 3 | `j < 4` | Open |
| 12 | `aes_core.sv` | New key mid-stream mixes keys in flight | Only allow loads when pipeline empty | Open |
| 13 | `aes_core.sv` | `valid_r5` listed twice in `aes_invalid` | Remove duplicate | Open |
| 14 | `aes_core.sv` | Ports don't match spec (`key_rounds` vs `key_in`, no `aes_start`) | Update spec or RTL | Open |
| 15 | `key_scheduler.sv` | `key_rounds` has no reset | Optional reset to 0 | Open |
| 16 | Repo root | Stale duplicates of RTL files | Delete; keep `rtl/` only | Open |
