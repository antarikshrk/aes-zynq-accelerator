#!/bin/bash
set -e
cd "$(dirname "$0")"

TEST=${1:-aes_kat_test}
RTL=../../rtl

xsc ../dpi/aes_dpi.c ../dpi/aes.c
xvlog -sv -L uvm $RTL/aes_pkg.sv $RTL/key_scheduler.sv $RTL/aes_core.sv aes_if.sv aes_tb_pkg.sv tb_top.sv
xelab tb_top -L uvm -sv_lib dpi -timescale 1ns/1ps -debug typical -s aes_uvm_sim
xsim aes_uvm_sim -R -testplusarg UVM_TESTNAME=$TEST "${@:2}"
