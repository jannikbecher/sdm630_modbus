defmodule Sdm630Modbus do
  @moduledoc """
  Eastron SDM630 three-phase energy meter Modbus RTU/TCP protocol implementation.

  Uses the [modbux](https://github.com/valiot/modbux) library for Modbus communication.

  ## SDM630 Overview

  The Eastron SDM630 is a MID-certified DIN rail three-phase energy meter supporting
  1p2w, 3p3w, and 3p4w wiring configurations. It provides comprehensive electrical
  measurements via RS485 Modbus RTU.

  ## Data Format

  All parameters are **IEEE 754 single-precision float32** (4 bytes / 2 registers).
  Most significant register first by default (configurable via holding register).

  ## Register Types

  | Type | Function Code | Purpose |
  |------|--------------|---------|
  | Input (3X) | FC 0x04 | Measured values (read-only) |
  | Holding (4X) | FC 0x03 / FC 0x10 | Configuration settings (read/write) |

  ## Measured Parameters

  - Per-phase: voltage (L-N), current, active/apparent/reactive power, PF, phase angle
  - System: total power/VA/VAr, average voltage/current, power factor, frequency
  - Energy: import/export kWh, kVArh, kVAh, Ah (total and per-phase)
  - Power quality: voltage THD, current THD (per-phase and L-L)
  - Demand: power demand, VA demand, current demand (with maximums)
  - Line-to-line voltages, neutral current

  ## Communication

  - RS485: 2-wire, configurable baud (2400–115200, default 9600)
  - Default: Even parity, 1 stop bit
  - Slave address: 1-247 (default 1)
  - Max 40 parameters (80 registers) per request
  - TCP: Port 502 (via Modbus TCP gateway)

  ## Quick Start

      {:ok, conn} = Sdm630Modbus.Connection.start_link(
        transport: :rtu,
        tty: "/dev/ttyUSB0",
        slave_id: 1
      )

      {:ok, power} = Sdm630Modbus.Connection.read_total_power(conn)
      {:ok, snapshot} = Sdm630Modbus.Connection.read_snapshot(conn)

  ## Architecture

  - `Sdm630Modbus.Connection` - GenServer with high-level read API
  - `Sdm630Modbus.Registers.Input` - Input register addresses (FC 0x04)
  - `Sdm630Modbus.Registers.Holding` - Holding register addresses (FC 0x03/0x10)
  - `Sdm630Modbus.DataTypes` - IEEE 754 float32 encode/decode
  """
end
