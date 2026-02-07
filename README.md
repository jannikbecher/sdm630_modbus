# Sdm630Modbus

Elixir implementation of the Eastron SDM630 three-phase energy meter Modbus RTU/TCP protocol using the [modbux](https://github.com/valiot/modbux) library.

## SDM630 Overview

The Eastron SDM630 is a MID-certified DIN rail energy meter for single and three-phase systems (1p2w, 3p3w, 3p4w). It provides comprehensive electrical measurements via RS485 Modbus RTU with over 90 parameters including per-phase voltage, current, power, energy, THD, and demand values.

## Protocol Summary

| Property | Value |
|----------|-------|
| Data format | IEEE 754 float32 (2 registers per parameter) |
| Input registers | FC 0x04 (read measured values) |
| Holding registers | FC 0x03 read, FC 0x10 write (configuration) |
| Max per request | 40 parameters (80 registers) |
| Serial | RS485, 2400–115200 baud (default 9600) |
| Default parity | Even, 1 stop bit |
| Slave address | 1–247 (default 1) |
| Register order | MSR first (default, configurable) |

## Installation

```elixir
def deps do
  [{:sdm630_modbus, path: "path/to/sdm630_modbus"}]
end
```

## Quick Start

### RTU Connection

```elixir
{:ok, conn} = Sdm630Modbus.Connection.start_link(
  transport: :rtu,
  tty: "/dev/ttyUSB0",
  slave_id: 1,
  baud: 9600,
  parity: :even
)
```

### TCP Connection (via Modbus gateway)

```elixir
{:ok, conn} = Sdm630Modbus.Connection.start_link(
  transport: :tcp,
  ip: {192, 168, 1, 100},
  port: 502
)
```

### Reading Individual Parameters

```elixir
# Voltages
{:ok, v1} = Sdm630Modbus.Connection.read_phase_1_voltage(conn)
{:ok, v2} = Sdm630Modbus.Connection.read_phase_2_voltage(conn)
{:ok, v3} = Sdm630Modbus.Connection.read_phase_3_voltage(conn)

# Currents
{:ok, i1} = Sdm630Modbus.Connection.read_phase_1_current(conn)

# Power
{:ok, total_w} = Sdm630Modbus.Connection.read_total_power(conn)
{:ok, total_va} = Sdm630Modbus.Connection.read_total_va(conn)
{:ok, total_var} = Sdm630Modbus.Connection.read_total_var(conn)

# Power factor & frequency
{:ok, pf} = Sdm630Modbus.Connection.read_total_power_factor(conn)
{:ok, hz} = Sdm630Modbus.Connection.read_frequency(conn)

# Energy
{:ok, import_kwh} = Sdm630Modbus.Connection.read_import_energy(conn)
{:ok, export_kwh} = Sdm630Modbus.Connection.read_export_energy(conn)
{:ok, total_kwh} = Sdm630Modbus.Connection.read_total_kwh(conn)

# Line-to-line voltages
{:ok, l12} = Sdm630Modbus.Connection.read_l1_l2_voltage(conn)

# Neutral current
{:ok, n_amps} = Sdm630Modbus.Connection.read_neutral_current(conn)

# THD
{:ok, thd} = Sdm630Modbus.Connection.read_phase_1_voltage_thd(conn)

# Demand
{:ok, demand} = Sdm630Modbus.Connection.read_total_power_demand(conn)
{:ok, max_demand} = Sdm630Modbus.Connection.read_max_total_power_demand(conn)
```

### Batch Reads (Efficient)

```elixir
# All per-phase basics in one read (21 params, 42 registers)
{:ok, phases} = Sdm630Modbus.Connection.read_phase_basics(conn)
# => %{phase_1_voltage: 230.1, phase_2_voltage: 229.8, ..., phase_3_pf: 0.98}

# Energy summary (6 params)
{:ok, energy} = Sdm630Modbus.Connection.read_energy_summary(conn)
# => %{import_kwh: 1234.5, export_kwh: 56.7, ...}

# Line-to-line voltages (4 params)
{:ok, ll} = Sdm630Modbus.Connection.read_ll_voltages(conn)
# => %{l1_l2: 398.5, l2_l3: 400.1, l3_l1: 399.2, average: 399.3}

# Full snapshot (phases + totals + frequency + energy)
{:ok, snap} = Sdm630Modbus.Connection.read_snapshot(conn)
```

### Configuration (Holding Registers)

```elixir
# Read current settings
{:ok, baud} = Sdm630Modbus.Connection.read_baud_rate(conn)
{:ok, sys_type} = Sdm630Modbus.Connection.read_system_type(conn)

# Change settings (write one parameter at a time)
:ok = Sdm630Modbus.Connection.write_baud_rate(conn, 19200)
:ok = Sdm630Modbus.Connection.write_system_type(conn, :three_phase_4_wire)
:ok = Sdm630Modbus.Connection.write_demand_period(conn, 15)
:ok = Sdm630Modbus.Connection.write_slave_address(conn, 2)
```

### Raw Register Access

```elixir
# Read any input register as float32
{:ok, value} = Sdm630Modbus.Connection.read_input_float(conn, 0x0034)

# Read multiple consecutive floats
{:ok, values} = Sdm630Modbus.Connection.read_input_floats(conn, 0x0000, 3)
# => [phase_1_v, phase_2_v, phase_3_v]

# Write a holding register
:ok = Sdm630Modbus.Connection.write_holding_float(conn, 0x001C, 2.0)  # baud = 9600
```

## Register Map

### Input Registers (FC 0x04) — Measured Values

| Address | Parameter | Unit |
|---------|-----------|------|
| 0x0000 | Phase 1 L-N voltage | V |
| 0x0002 | Phase 2 L-N voltage | V |
| 0x0004 | Phase 3 L-N voltage | V |
| 0x0006 | Phase 1 current | A |
| 0x0008 | Phase 2 current | A |
| 0x000A | Phase 3 current | A |
| 0x000C | Phase 1 active power | W |
| 0x000E | Phase 2 active power | W |
| 0x0010 | Phase 3 active power | W |
| 0x0012–0x0016 | Phase 1-3 apparent power | VA |
| 0x0018–0x001C | Phase 1-3 reactive power | VAr |
| 0x001E–0x0022 | Phase 1-3 power factor | – |
| 0x0024–0x0028 | Phase 1-3 phase angle | ° |
| 0x002A | Average L-N voltage | V |
| 0x002E | Average line current | A |
| 0x0030 | Sum of line currents | A |
| 0x0034 | Total system power | W |
| 0x0038 | Total system VA | VA |
| 0x003C | Total system VAr | VAr |
| 0x003E | Total system PF | – |
| 0x0042 | Total system phase angle | ° |
| 0x0046 | Frequency | Hz |
| 0x0048 | Import kWh (since reset) | kWh |
| 0x004A | Export kWh (since reset) | kWh |
| 0x004C | Import kVArh | kVArh |
| 0x004E | Export kVArh | kVArh |
| 0x0050 | kVAh | kVAh |
| 0x0052 | Ah | Ah |
| 0x0054 | Total power demand | W |
| 0x0056 | Max total power demand | W |
| 0x00C8–0x00CE | L-L voltages + average | V |
| 0x00E0 | Neutral current | A |
| 0x00EA–0x00F4 | Voltage & current THD | % |
| 0x0156 | Total kWh | kWh |
| 0x0158 | Total kVArh | kVArh |
| 0x015A–0x017C | Per-phase import/export/total kWh & kVArh | kWh/kVArh |

## Module Overview

| Module | Purpose |
|--------|---------|
| `Sdm630Modbus.Connection` | GenServer for RTU/TCP, high-level read/write API |
| `Sdm630Modbus.Registers.Input` | Input register addresses (FC 0x04) |
| `Sdm630Modbus.Registers.Holding` | Holding register addresses + config helpers |
| `Sdm630Modbus.DataTypes` | IEEE 754 float32 encode/decode |

## Key Differences from Solis/Lambda Implementations

| Aspect | Solis S6 | Lambda WP | SDM630 |
|--------|----------|-----------|--------|
| Data format | U16/S16/U32/S32 | INT16/UINT16/INT32 | IEEE 754 float32 |
| Read FC | 0x03, 0x04 | 0x03 only | 0x04 (input), 0x03 (holding) |
| Write FC | 0x06, 0x10 | 0x10 only | 0x10 only |
| Addressing | Raw + offset | 4-digit structured | Direct hex |
| Scaling | Manual (×0.1, ×0.01) | Manual (×0.1, ×0.01) | None (native float) |

## License

MIT
