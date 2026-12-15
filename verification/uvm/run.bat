@echo off
REM setlocal puts the window back in the starting folder when the script ends
setlocal
REM ECE 8903: Compile and run the AES UVM testbench with Vivado xsim
REM Usage:  run.bat                  -> all_aes_test
REM         run.bat kat_aes_test     -> any test from tests/aes_test_lib.sv
REM All output (logs, waveforms, compiled files) goes in sim/

set TEST=all_aes_test
if not "%1"=="" set TEST=%1

cd /d "%~dp0"
if not exist sim mkdir sim
cd sim

REM 1. C golden model (DPI)
call xsc ../../dpi/aes_dpi.c ../../dpi/aes.c || exit /b 1

REM 2. RTL + UVM (packages in order: seq -> agent -> env -> test -> tb)
call xvlog -sv -L uvm -i ../sequences -i ../agent -i ../env -i ../tests ^
    ../../../rtl/aes_pkg.sv ../../../rtl/key_scheduler.sv ../../../rtl/aes_core.sv ^
    ../tb/aes_if.sv ^
    ../sequences/aes_seq_pkg.sv ../agent/aes_agent_pkg.sv ../env/aes_env_pkg.sv ../tests/aes_test_pkg.sv ^
    ../tb/aes_tb_top.sv || exit /b 1

REM 3. Elaborate (-cc_type sbct turns on statement/branch/condition/toggle code coverage)
call xelab aes_tb_top -L uvm -sv_lib dpi -timescale 1ns/1ps -debug typical -cc_type sbct -s aes_uvm_sim || exit /b 1

REM 4. Run: record every signal to %TEST%.wdb, text output to %TEST%.log
echo log_wave -recursive * > waves.tcl
echo run all >> waves.tcl
echo quit >> waves.tcl
call xsim aes_uvm_sim -tclbatch waves.tcl -wdb %TEST%.wdb -log %TEST%.log -cov_db_name %TEST% -testplusarg "UVM_TESTNAME=%TEST%"

REM 5. Coverage report (functional + code): open sim\cov_%TEST%\ in a browser
call xcrg -cov_db_dir . -cov_db_name %TEST% -report_dir cov_%TEST% -report_format html -nolog
call xcrg -cov_db_dir . -cov_db_name aes_uvm_sim -report_dir cov_%TEST% -report_format html -nolog
