# AES-128 Hardware Accelerator on Zynq

**ECE 8903 Special Problems** — RTL design, UVM verification, Vivado/Vitis integration, and hardware bring-up of an AES-128 core on the Zybo Z7-10.

[![Demo Video](https://img.shields.io/badge/Demo-Watch%20on%20YouTube-red?logo=youtube)](https://youtu.be/rVLYM-FMa40)

---

## Prerequisites

- **Hardware:** Zybo Z7-10 development board
- **EDA Tools:** Vivado and Vitis 2024.2
- **Software:** Python 3 with `pyserial` and `pycryptodome`

Install the Python dependencies:

```bash
pip install pyserial pycryptodome
```

---

## Hardware Deployment

1. Generate the FPGA bitstream in Vivado and build the bare-metal application in Vitis.
2. Open the **XSDB console** from the repository root and run:

```tcl
source scripts/download.tcl
download_aes \
  "integration/vitis/aes_wrapper/hw" \
  "integration/vitis/aes_wrapper_app/build/aes_wrapper_app.elf" \
  "path/to/Diagram_Final_wrapper.bit"
```

This programs the FPGA, initializes the Zynq processing system (PS), and downloads the bare-metal application onto the Cortex-A9 processor.

---

## Hardware Verification

1. From the `host/` directory, run the verification script:

```bash
python run_test.py COM6 tests.txt
```

> Replace `COM6` with the serial port associated with your development board.

2. Return to the **XSDB console** and start execution:

```tcl
con
```

The Python script receives plaintext and ciphertext over UART and compares each encrypted block against the PyCryptodome AES reference model.

---

## Documentation

| Doc | Contents |
| :--- | :--- |
| [docs/project_overview.md](docs/project_overview.md) | Architecture, modules, targets |
| [docs/specs.md](docs/specs.md) | Phases, verification requirements, session log |
| [docs/rtl_issues.md](docs/rtl_issues.md) | Open RTL bugs and fixes |
| [docs/verification_env.md](docs/verification_env.md) | UVM structure and how to run it |
