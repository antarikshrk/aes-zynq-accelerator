# ECE 8903 Special Problems - AES-128 Core Development
## RTL, Verification, Integration, and Bring-up
End-to-End Demo: https://youtu.be/rVLYM-FMa40

Prerequisites

Zybo Z7-10 development board

Vivado and Vitis 2024.2

Python 3

PySerial and PyCryptodome

Install the Python dependencies:

pip install pyserial pycryptodome

Hardware Deployment

Generate the FPGA bitstream and build the bare-metal application in Vitis. Open the XSDB console from the repository root and execute:

source scripts/download.tcl
download_aes \
    "integration/vitis/aes_wrapper/hw" \
    "integration/vitis/aes_wrapper_app/build/aes_wrapper_app.elf" \
    "path/to/Diagram_Final_wrapper.bit"

The script programs the FPGA, initializes the Zynq processing system, and downloads the bare-metal application onto the Cortex-A9 processor.

Hardware Verification

From the host directory, execute:

python run_test.py COM6 tests.txt

Replace COM6 with the serial port associated with your development board.

Return to the XSDB console and execute:

con

The Python verification script receives plaintext and ciphertext over UART and compares each encrypted block against the PyCryptodome AES reference model.
| Doc | Contents |
| --- | --- |
| [docs/project_overview.md](docs/project_overview.md) | Architecture, modules, targets |
| [docs/specs.md](docs/specs.md) | Phases, verification requirements, session log |
| [docs/rtl_issues.md](docs/rtl_issues.md) | Open RTL bugs and fixes |
| [docs/verification_env.md](docs/verification_env.md) | UVM structure and how to run it |



