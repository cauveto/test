#!/bin/bash

# APB4 Asynchronous Bridge Simulation Script
# Uses Cadence xrun tool

echo "=========================================="
echo "APB4 Asynchronous Bridge Simulation"
echo "=========================================="

# Set up working directory
WORK_DIR="./xsim_work"
mkdir -p $WORK_DIR

# Run xrun simulation
echo "Launching xrun simulation..."
xrun \
    -elaborate \
    -compile \
    -simulate \
    -access +rwc \
    -input simulation.do \
    -define XSIM \
    APB4AsynchronousBridge.v \
    APB4AsynchronousBridge_tb.sv \
    -top APB4AsynchronousBridge_tb \
    -timescale 1ns/1ps \
    -gui

echo ""
echo "=========================================="
echo "Simulation Complete!"
echo "=========================================="
