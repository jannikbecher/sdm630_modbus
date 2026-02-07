defmodule Sdm630Modbus.Registers.Input do
  @moduledoc """
  Input register definitions for the Eastron SDM630 three-phase energy meter.

  All input registers are read via Modbus function code 0x04.
  Each parameter occupies 2 consecutive registers (IEEE 754 float32).
  Addresses shown are the Modbus start addresses (hex values from protocol).

  Maximum 40 parameters (80 registers) per request.

  ## Register Map Structure

  | Address Range | Content |
  |---------------|---------|
  | 0x0000-0x0028 | Per-phase voltage, current, power, VA, VAr, PF, angle |
  | 0x002A-0x0046 | System totals and averages |
  | 0x0048-0x0052 | Energy accumulators (import/export Wh, VArh, VAh, Ah) |
  | 0x0054-0x006A | System demand values |
  | 0x00C8-0x00CE | Line-to-line voltages |
  | 0x00E0        | Neutral current |
  | 0x00EA-0x00FE | THD values |
  | 0x0102-0x010C | Per-phase current demand |
  | 0x014E-0x017C | Line-to-line THD and per-phase energy |
  """

  # ── Per-Phase Voltage (L-N) ──

  @doc "Phase 1 line to neutral volts (Volts)"
  def phase_1_voltage, do: 0x0000

  @doc "Phase 2 line to neutral volts (Volts)"
  def phase_2_voltage, do: 0x0002

  @doc "Phase 3 line to neutral volts (Volts)"
  def phase_3_voltage, do: 0x0004

  # ── Per-Phase Current ──

  @doc "Phase 1 current (Amps)"
  def phase_1_current, do: 0x0006

  @doc "Phase 2 current (Amps)"
  def phase_2_current, do: 0x0008

  @doc "Phase 3 current (Amps)"
  def phase_3_current, do: 0x000A

  # ── Per-Phase Active Power ──

  @doc "Phase 1 active power (Watts)"
  def phase_1_power, do: 0x000C

  @doc "Phase 2 active power (Watts)"
  def phase_2_power, do: 0x000E

  @doc "Phase 3 active power (Watts)"
  def phase_3_power, do: 0x0010

  # ── Per-Phase Apparent Power ──

  @doc "Phase 1 volt amps (VA)"
  def phase_1_volt_amps, do: 0x0012

  @doc "Phase 2 volt amps (VA)"
  def phase_2_volt_amps, do: 0x0014

  @doc "Phase 3 volt amps (VA)"
  def phase_3_volt_amps, do: 0x0016

  # ── Per-Phase Reactive Power ──

  @doc "Phase 1 volt amps reactive (VAr)"
  def phase_1_var, do: 0x0018

  @doc "Phase 2 volt amps reactive (VAr)"
  def phase_2_var, do: 0x001A

  @doc "Phase 3 volt amps reactive (VAr)"
  def phase_3_var, do: 0x001C

  # ── Per-Phase Power Factor ──

  @doc "Phase 1 power factor"
  def phase_1_power_factor, do: 0x001E

  @doc "Phase 2 power factor"
  def phase_2_power_factor, do: 0x0020

  @doc "Phase 3 power factor"
  def phase_3_power_factor, do: 0x0022

  # ── Per-Phase Angle ──

  @doc "Phase 1 phase angle (Degrees)"
  def phase_1_phase_angle, do: 0x0024

  @doc "Phase 2 phase angle (Degrees)"
  def phase_2_phase_angle, do: 0x0026

  @doc "Phase 3 phase angle (Degrees)"
  def phase_3_phase_angle, do: 0x0028

  # ── System Averages ──

  @doc "Average line to neutral volts (Volts)"
  def average_ln_voltage, do: 0x002A

  @doc "Average line current (Amps)"
  def average_current, do: 0x002E

  @doc "Sum of line currents (Amps)"
  def sum_currents, do: 0x0030

  # ── System Totals ──

  @doc "Total system power (Watts)"
  def total_power, do: 0x0034

  @doc "Total system volt amps (VA)"
  def total_volt_amps, do: 0x0038

  @doc "Total system VAr (VAr)"
  def total_var, do: 0x003C

  @doc "Total system power factor"
  def total_power_factor, do: 0x003E

  @doc "Total system phase angle (Degrees)"
  def total_phase_angle, do: 0x0042

  @doc "Frequency of supply voltages (Hz)"
  def frequency, do: 0x0046

  # ── Energy Accumulators ──

  @doc "Import Wh since last reset (kWh/MWh)"
  def import_energy, do: 0x0048

  @doc "Export Wh since last reset (kWh/MWh)"
  def export_energy, do: 0x004A

  @doc "Import VArh since last reset (kVArh/MVArh)"
  def import_reactive_energy, do: 0x004C

  @doc "Export VArh since last reset (kVArh/MVArh)"
  def export_reactive_energy, do: 0x004E

  @doc "VAh since last reset (kVAh/MVAh)"
  def apparent_energy, do: 0x0050

  @doc "Ah since last reset (Ah/kAh)"
  def ah_since_reset, do: 0x0052

  # ── Demand Values ──

  @doc "Total system power demand (Watts)"
  def total_power_demand, do: 0x0054

  @doc "Maximum total system power demand (Watts)"
  def max_total_power_demand, do: 0x0056

  @doc "Total system VA demand (VA)"
  def total_va_demand, do: 0x0064

  @doc "Maximum total system VA demand (VA)"
  def max_total_va_demand, do: 0x0066

  @doc "Neutral current demand (Amps)"
  def neutral_current_demand, do: 0x0068

  @doc "Maximum neutral current demand (Amps)"
  def max_neutral_current_demand, do: 0x006A

  # ── Line-to-Line Voltages ──

  @doc "Line 1 to Line 2 volts (Volts)"
  def l1_l2_voltage, do: 0x00C8

  @doc "Line 2 to Line 3 volts (Volts)"
  def l2_l3_voltage, do: 0x00CA

  @doc "Line 3 to Line 1 volts (Volts)"
  def l3_l1_voltage, do: 0x00CC

  @doc "Average line to line volts (Volts)"
  def average_ll_voltage, do: 0x00CE

  # ── Neutral Current ──

  @doc "Neutral current (Amps)"
  def neutral_current, do: 0x00E0

  # ── THD - Voltage ──

  @doc "Phase 1 L/N volts THD (%)"
  def phase_1_voltage_thd, do: 0x00EA

  @doc "Phase 2 L/N volts THD (%)"
  def phase_2_voltage_thd, do: 0x00EC

  @doc "Phase 3 L/N volts THD (%)"
  def phase_3_voltage_thd, do: 0x00EE

  # ── THD - Current ──

  @doc "Phase 1 current THD (%)"
  def phase_1_current_thd, do: 0x00F0

  @doc "Phase 2 current THD (%)"
  def phase_2_current_thd, do: 0x00F2

  @doc "Phase 3 current THD (%)"
  def phase_3_current_thd, do: 0x00F4

  # ── THD - Averages ──

  @doc "Average line to neutral volts THD (%)"
  def average_voltage_thd, do: 0x00F8

  @doc "Average line current THD (%)"
  def average_current_thd, do: 0x00FA

  @doc "Total system power factor (Degrees) — import/export combined"
  def total_pf_degrees, do: 0x00FE

  # ── Per-Phase Current Demand ──

  @doc "Phase 1 current demand (Amps)"
  def phase_1_current_demand, do: 0x0102

  @doc "Phase 2 current demand (Amps)"
  def phase_2_current_demand, do: 0x0104

  @doc "Phase 3 current demand (Amps)"
  def phase_3_current_demand, do: 0x0106

  @doc "Maximum phase 1 current demand (Amps)"
  def max_phase_1_current_demand, do: 0x0108

  @doc "Maximum phase 2 current demand (Amps)"
  def max_phase_2_current_demand, do: 0x010A

  @doc "Maximum phase 3 current demand (Amps)"
  def max_phase_3_current_demand, do: 0x010C

  # ── THD - Line-to-Line ──

  @doc "Line 1 to Line 2 volts THD (%)"
  def l1_l2_voltage_thd, do: 0x014E

  @doc "Line 2 to Line 3 volts THD (%)"
  def l2_l3_voltage_thd, do: 0x0150

  @doc "Line 3 to Line 1 volts THD (%)"
  def l3_l1_voltage_thd, do: 0x0152

  @doc "Average line to line volts THD (%)"
  def average_ll_voltage_thd, do: 0x0154

  # ── Per-Phase Energy ──

  @doc "Total kWh (kWh)"
  def total_kwh, do: 0x0156

  @doc "Total kVArh (kVArh)"
  def total_kvarh, do: 0x0158

  @doc "L1 import kWh (kWh)"
  def l1_import_kwh, do: 0x015A

  @doc "L2 import kWh (kWh)"
  def l2_import_kwh, do: 0x015C

  @doc "L3 import kWh (kWh)"
  def l3_import_kwh, do: 0x015E

  @doc "L1 export kWh (kWh)"
  def l1_export_kwh, do: 0x0160

  @doc "L2 export kWh (kWh)"
  def l2_export_kwh, do: 0x0162

  @doc "L3 export kWh (kWh)"
  def l3_export_kwh, do: 0x0164

  @doc "L1 total kWh (kWh)"
  def l1_total_kwh, do: 0x0166

  @doc "L2 total kWh (kWh)"
  def l2_total_kwh, do: 0x0168

  @doc "L3 total kWh (kWh)"
  def l3_total_kwh, do: 0x016A

  @doc "L1 import kVArh (kVArh)"
  def l1_import_kvarh, do: 0x016C

  @doc "L2 import kVArh (kVArh)"
  def l2_import_kvarh, do: 0x016E

  @doc "L3 import kVArh (kVArh)"
  def l3_import_kvarh, do: 0x0170

  @doc "L1 export kVArh (kVArh)"
  def l1_export_kvarh, do: 0x0172

  @doc "L2 export kVArh (kVArh)"
  def l2_export_kvarh, do: 0x0174

  @doc "L3 export kVArh (kVArh)"
  def l3_export_kvarh, do: 0x0176

  @doc "L1 total kVArh (kVArh)"
  def l1_total_kvarh, do: 0x0178

  @doc "L2 total kVArh (kVArh)"
  def l2_total_kvarh, do: 0x017A

  @doc "L3 total kVArh (kVArh)"
  def l3_total_kvarh, do: 0x017C

  # ── Convenience: batch address lists for common read groups ──

  @doc """
  Returns address list for per-phase basic readings (V, I, W, VA, VAr, PF, angle).
  21 parameters × 2 registers = 42 registers starting at 0x0000.
  """
  def phase_basics_range, do: {0x0000, 42}

  @doc """
  Returns address/count for system totals and averages.
  Registers 0x002A to 0x0046 (15 params = 30 registers, but with gaps).
  Read 0x002A, count 30 to get averages + totals + frequency.
  """
  def system_totals_range, do: {0x002A, 30}

  @doc """
  Returns address/count for energy accumulators.
  6 parameters from 0x0048 to 0x0052 = 12 registers.
  """
  def energy_range, do: {0x0048, 12}

  @doc """
  Returns address/count for line-to-line voltages.
  4 parameters from 0x00C8 to 0x00CE = 8 registers.
  """
  def ll_voltage_range, do: {0x00C8, 8}

  @doc """
  Returns address/count for per-phase energy totals.
  24 parameters from 0x0156 to 0x017C = 48 registers.
  """
  def per_phase_energy_range, do: {0x0156, 40}
end
