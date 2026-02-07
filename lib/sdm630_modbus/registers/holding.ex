defmodule Sdm630Modbus.Registers.Holding do
  @moduledoc """
  Holding register definitions for the Eastron SDM630 configuration.

  Holding registers are read via FC 0x03 and written via FC 0x10 (write multiple).
  Each parameter is IEEE 754 float32 (2 registers).
  Write only one parameter per message.

  These registers control the meter's RS485/Modbus settings, demand period,
  display configuration, and energy reset functions.
  """

  @doc """
  Relay demand period (minutes, R/W).
  Valid: 0, 1, 2, 5, 10, 15, 20, 30, 60. Default: 60.
  Address: 0x0000
  """
  def demand_period, do: 0x0000

  @doc """
  Demand interval (seconds, R/W).
  Address: 0x0002
  """
  def demand_interval, do: 0x0002

  @doc """
  System type (R/W).
  0 = 1p2w, 1 = 3p3w, 2 = 3p4w. Default: 2.
  Address: 0x0004
  """
  def system_type, do: 0x0004

  @doc """
  System voltage (Volts, R/W).
  Address: 0x0006
  """
  def system_voltage, do: 0x0006

  @doc """
  Pulse 1 output parameter (R/W).
  0x0004 = Import active, 0x0008 = Total active (Import + Export),
  Address: 0x0008
  """
  def pulse_1_output, do: 0x0008

  @doc """
  Pulse 1 energy (kWh per pulse, R/W).
  Address: 0x000A
  """
  def pulse_1_energy, do: 0x000A

  @doc """
  Modbus baud rate (R/W).
  0 = 2400, 1 = 4800, 2 = 9600 (default), 3 = 19200, 4 = 38400, 5 = 115200.
  Address: 0x001C
  """
  def baud_rate, do: 0x001C

  @doc """
  Modbus unit ID / slave address (R/W, 1-247, default 1).
  Address: 0x0014
  """
  def slave_address, do: 0x0014

  @doc """
  Parity / stop bits (R/W).
  0 = None/1 stop, 1 = Even/1 stop, 2 = Odd/1 stop, 3 = None/2 stop.
  Address: 0x0012
  """
  def parity_stop, do: 0x0012

  @doc """
  Register order (R/W).
  Controls byte order for float32 values.
  0x0000 = MSR first (default/normal), 0xFFFF = LSR first (reversed).
  Address: 0x000E (offset 14)
  """
  def register_order, do: 0x000E

  @doc """
  Password for setting changes (R/W).
  Default: 0x0000. Must be written before changing other holding registers.
  Address: 0x0018
  """
  def password, do: 0x0018

  @doc """
  Pulse 1 output width (ms, R/W).
  60, 100, or 200. Default: 100.
  Address: 0x000C
  """
  def pulse_1_width, do: 0x000C

  # ── Baud rate encoding helpers ──

  @baud_rates %{
    2400 => 0,
    4800 => 1,
    9600 => 2,
    19200 => 3,
    38400 => 4,
    115_200 => 5
  }

  @doc "Encode a baud rate to the holding register value."
  def encode_baud_rate(baud) when is_map_key(@baud_rates, baud), do: {:ok, Map.fetch!(@baud_rates, baud)}
  def encode_baud_rate(_), do: {:error, :invalid_baud_rate}

  @doc "Decode a holding register value to baud rate."
  def decode_baud_rate(value) do
    @baud_rates
    |> Enum.find(fn {_k, v} -> v == trunc(value) end)
    |> case do
      {baud, _} -> {:ok, baud}
      nil -> {:error, :unknown_baud}
    end
  end

  @system_types %{
    0 => :single_phase_2_wire,
    1 => :three_phase_3_wire,
    2 => :three_phase_4_wire
  }

  @doc "Decode system type register value."
  def decode_system_type(value) do
    Map.get(@system_types, trunc(value), :unknown)
  end

  @doc "Encode system type atom to register value."
  def encode_system_type(:single_phase_2_wire), do: {:ok, 0}
  def encode_system_type(:three_phase_3_wire), do: {:ok, 1}
  def encode_system_type(:three_phase_4_wire), do: {:ok, 2}
  def encode_system_type(_), do: {:error, :invalid_system_type}
end
