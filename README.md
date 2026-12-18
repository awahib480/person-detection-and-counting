# FPGA-Based IR Person Detection and Occupancy Monitoring System

An FSM-based **Person Detection and Direction-Aware Occupancy Monitoring System** implemented on the **Digilent Nexys A7 FPGA** using Verilog HDL.

The system uses two infrared (IR) beam sensors positioned sequentially at an entrance to detect movement and determine whether a person is entering or exiting. A Finite State Machine (FSM) processes sensor activation sequences to identify movement direction, update the occupancy count and handle ambiguous movement patterns.

The current occupancy is displayed in real time on the Nexys A7's onboard seven-segment display.

## Key Features
- Direction-aware entry and exit detection using two IR sensors.
- FSM-based movement tracking and sequence validation.
- Real-time occupancy counting with underflow protection.
- Timeout-based handling of incomplete or ambiguous movement sequences.
- Multiplexed seven-segment display for occupancy visualization.

## Design Modules

| Module | Description |
|---|---|
| `top_module.v` | Top-level module integrating all system components. |
| `sensor_sync.v` | Synchronizes asynchronous IR sensor signals with the FPGA clock. |
| `sensor_filter.v` | Filters sensor inputs to reduce noise and unwanted signal transitions. |
| `movement_fsm.v` | Implements the FSM for movement sequence detection and entry/exit direction identification. |
| `timeout_timer.v` | Provides timeout functionality for handling incomplete movement sequences. |
| `occupancy_counter.v` | Maintains and updates the occupancy count based on validated entry and exit events. |
| `seven_segment.v` | Converts the occupancy count into display signals and handles seven-segment digit multiplexing. |

## Hardware & Technologies
- **FPGA Board:** Digilent Nexys A7
- **HDL:** Verilog
- **Sensors:** Two IR beam sensors with external breadboard circuitry
- **Display:** Onboard seven-segment display and LEDs
- **Design Concepts:** Finite State Machines, signal synchronization, digital filtering, timers and counters.

## System Overview

IR sensors detect interruptions in the entrance beams. Their activation order determines the direction of movement, while the FSM validates the sequence before updating the occupancy counter. Timeout handling helps manage incomplete movement sequences. The resulting occupancy count is continuously displayed on the FPGA board.

## Objective

To develop a reliable, hardware-based occupancy monitoring system using digital logic and FPGA technology, without relying on cameras or software-based person detection.
