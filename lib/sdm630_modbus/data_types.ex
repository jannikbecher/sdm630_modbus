defmodule Sdm630Modbus.DataTypes do
  @moduledoc """
  Data type conversions for the Eastron SDM630.

  All SDM630 values are IEEE 754 single-precision floating point (32-bit),
  stored across 2 consecutive 16-bit Modbus registers.

  Default byte order: most significant register first.
  (Can be changed via holding register "Register Order".)
  """

  @doc """
  Decode two consecutive register values into an IEEE 754 float32.

  Register order: [high_word, low_word] (MSR first, SDM630 default).

      iex> Sdm630Modbus.DataTypes.decode_float32(0x4366, 0x6666)
      230.39999389648438
  """
  @spec decode_float32(non_neg_integer(), non_neg_integer()) :: float() | :nan | :infinity | :neg_infinity
  def decode_float32(high_word, low_word) do
    <<result::float-32>> = <<
      Bitwise.band(high_word, 0xFFFF)::unsigned-16,
      Bitwise.band(low_word, 0xFFFF)::unsigned-16
    >>
    result
  rescue
    _ -> :nan
  end

  @doc """
  Decode two consecutive register values in reversed order [low_word, high_word].
  Used when the meter's "Register Order" is set to reversed.
  """
  @spec decode_float32_reversed(non_neg_integer(), non_neg_integer()) :: float()
  def decode_float32_reversed(low_word, high_word) do
    decode_float32(high_word, low_word)
  end

  @doc """
  Encode a float value into two 16-bit register values [high_word, low_word].

      iex> Sdm630Modbus.DataTypes.encode_float32(230.2)
      [0x4366, 0x6666]
  """
  @spec encode_float32(number()) :: [non_neg_integer()]
  def encode_float32(value) when is_number(value) do
    <<high::unsigned-16, low::unsigned-16>> = <<value::float-32>>
    [high, low]
  end

  @doc """
  Decode a list of raw register values (pairs) into a list of floats.

      iex> Sdm630Modbus.DataTypes.decode_float32_list([0x4366, 0x6666, 0x4366, 0x6666])
      [230.39999389648438, 230.39999389648438]
  """
  @spec decode_float32_list([non_neg_integer()]) :: [float()]
  def decode_float32_list(registers) when is_list(registers) do
    registers
    |> Enum.chunk_every(2)
    |> Enum.map(fn [hi, lo] -> decode_float32(hi, lo) end)
  end

  @doc """
  Round a float to a given number of decimal places for display.
  """
  @spec round_to(float(), non_neg_integer()) :: float()
  def round_to(value, decimals) when is_float(value) do
    Float.round(value, decimals)
  end
end
