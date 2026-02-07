defmodule Sdm630Modbus.DataTypesTest do
  use ExUnit.Case, async: true

  alias Sdm630Modbus.DataTypes

  describe "decode_float32/2" do
    test "decodes 230.2V example from SDM630 protocol doc" do
      # 230.2 in IEEE 754: 0x43666666
      # High word: 0x4366, Low word: 0x6666
      result = DataTypes.decode_float32(0x4366, 0x6666)
      assert_in_delta result, 230.2, 0.2
    end

    test "decodes zero" do
      assert DataTypes.decode_float32(0x0000, 0x0000) == 0.0
    end

    test "decodes negative value" do
      # -100.0 in IEEE 754: 0xC2C80000
      result = DataTypes.decode_float32(0xC2C8, 0x0000)
      assert_in_delta result, -100.0, 0.01
    end

    test "decodes 50.0 Hz" do
      # 50.0 in IEEE 754: 0x42480000
      result = DataTypes.decode_float32(0x4248, 0x0000)
      assert_in_delta result, 50.0, 0.01
    end

    test "decodes small current value 0.5A" do
      # 0.5 in IEEE 754: 0x3F000000
      result = DataTypes.decode_float32(0x3F00, 0x0000)
      assert_in_delta result, 0.5, 0.01
    end
  end

  describe "encode_float32/1" do
    test "encodes and decodes round-trip" do
      for value <- [0.0, 1.0, -1.0, 230.2, 50.0, 100.5, -32768.0, 0.001] do
        [hi, lo] = DataTypes.encode_float32(value)
        decoded = DataTypes.decode_float32(hi, lo)
        assert_in_delta decoded, value, 0.001, "Failed for #{value}"
      end
    end

    test "returns two unsigned 16-bit integers" do
      [hi, lo] = DataTypes.encode_float32(230.2)
      assert hi >= 0 and hi <= 0xFFFF
      assert lo >= 0 and lo <= 0xFFFF
    end
  end

  describe "decode_float32_reversed/2" do
    test "decodes reversed register order" do
      [hi, lo] = DataTypes.encode_float32(230.2)
      result = DataTypes.decode_float32_reversed(lo, hi)
      assert_in_delta result, 230.2, 0.1
    end
  end

  describe "decode_float32_list/1" do
    test "decodes multiple parameters" do
      # Two copies of 50.0: 0x42480000
      registers = [0x4248, 0x0000, 0x4248, 0x0000]
      result = DataTypes.decode_float32_list(registers)
      assert length(result) == 2
      Enum.each(result, fn v -> assert_in_delta v, 50.0, 0.01 end)
    end

    test "empty list" do
      assert DataTypes.decode_float32_list([]) == []
    end
  end

  describe "round_to/2" do
    test "rounds to given decimal places" do
      assert DataTypes.round_to(230.19999, 1) == 230.2
      assert DataTypes.round_to(3.14159, 2) == 3.14
    end
  end
end

defmodule Sdm630Modbus.Registers.InputTest do
  use ExUnit.Case, async: true

  alias Sdm630Modbus.Registers.Input

  test "register addresses match protocol hex values" do
    # From the uploaded register document
    assert Input.phase_1_voltage() == 0x0000
    assert Input.phase_2_voltage() == 0x0002
    assert Input.phase_3_voltage() == 0x0004
    assert Input.phase_1_current() == 0x0006
    assert Input.phase_2_current() == 0x0008
    assert Input.phase_3_current() == 0x000A
    assert Input.phase_1_power() == 0x000C
    assert Input.phase_2_power() == 0x000E
    assert Input.phase_3_power() == 0x0010
    assert Input.phase_1_volt_amps() == 0x0012
    assert Input.phase_2_volt_amps() == 0x0014
    assert Input.phase_3_volt_amps() == 0x0016
    assert Input.phase_1_var() == 0x0018
    assert Input.phase_2_var() == 0x001A
    assert Input.phase_3_var() == 0x001C
    assert Input.phase_1_power_factor() == 0x001E
    assert Input.phase_2_power_factor() == 0x0020
    assert Input.phase_3_power_factor() == 0x0022
    assert Input.phase_1_phase_angle() == 0x0024
    assert Input.phase_2_phase_angle() == 0x0026
    assert Input.phase_3_phase_angle() == 0x0028
  end

  test "system totals/averages addresses" do
    assert Input.average_ln_voltage() == 0x002A
    assert Input.average_current() == 0x002E
    assert Input.sum_currents() == 0x0030
    assert Input.total_power() == 0x0034
    assert Input.total_volt_amps() == 0x0038
    assert Input.total_var() == 0x003C
    assert Input.total_power_factor() == 0x003E
    assert Input.total_phase_angle() == 0x0042
    assert Input.frequency() == 0x0046
  end

  test "energy accumulator addresses" do
    assert Input.import_energy() == 0x0048
    assert Input.export_energy() == 0x004A
    assert Input.import_reactive_energy() == 0x004C
    assert Input.export_reactive_energy() == 0x004E
    assert Input.apparent_energy() == 0x0050
    assert Input.ah_since_reset() == 0x0052
  end

  test "demand addresses" do
    assert Input.total_power_demand() == 0x0054
    assert Input.max_total_power_demand() == 0x0056
    assert Input.total_va_demand() == 0x0064
    assert Input.max_total_va_demand() == 0x0066
    assert Input.neutral_current_demand() == 0x0068
    assert Input.max_neutral_current_demand() == 0x006A
  end

  test "line-to-line voltage addresses" do
    assert Input.l1_l2_voltage() == 0x00C8
    assert Input.l2_l3_voltage() == 0x00CA
    assert Input.l3_l1_voltage() == 0x00CC
    assert Input.average_ll_voltage() == 0x00CE
  end

  test "neutral current" do
    assert Input.neutral_current() == 0x00E0
  end

  test "THD addresses" do
    assert Input.phase_1_voltage_thd() == 0x00EA
    assert Input.phase_2_voltage_thd() == 0x00EC
    assert Input.phase_3_voltage_thd() == 0x00EE
    assert Input.phase_1_current_thd() == 0x00F0
    assert Input.phase_2_current_thd() == 0x00F2
    assert Input.phase_3_current_thd() == 0x00F4
    assert Input.average_voltage_thd() == 0x00F8
    assert Input.average_current_thd() == 0x00FA
  end

  test "per-phase current demand addresses" do
    assert Input.phase_1_current_demand() == 0x0102
    assert Input.phase_2_current_demand() == 0x0104
    assert Input.phase_3_current_demand() == 0x0106
    assert Input.max_phase_1_current_demand() == 0x0108
    assert Input.max_phase_2_current_demand() == 0x010A
    assert Input.max_phase_3_current_demand() == 0x010C
  end

  test "L-L THD addresses" do
    assert Input.l1_l2_voltage_thd() == 0x014E
    assert Input.l2_l3_voltage_thd() == 0x0150
    assert Input.l3_l1_voltage_thd() == 0x0152
    assert Input.average_ll_voltage_thd() == 0x0154
  end

  test "per-phase energy addresses" do
    assert Input.total_kwh() == 0x0156
    assert Input.total_kvarh() == 0x0158
    assert Input.l1_import_kwh() == 0x015A
    assert Input.l2_import_kwh() == 0x015C
    assert Input.l3_import_kwh() == 0x015E
    assert Input.l1_export_kwh() == 0x0160
    assert Input.l2_export_kwh() == 0x0162
    assert Input.l3_export_kwh() == 0x0164
    assert Input.l1_total_kwh() == 0x0166
    assert Input.l2_total_kwh() == 0x0168
    assert Input.l3_total_kwh() == 0x016A
    assert Input.l1_import_kvarh() == 0x016C
    assert Input.l2_import_kvarh() == 0x016E
    assert Input.l3_import_kvarh() == 0x0170
    assert Input.l1_export_kvarh() == 0x0172
    assert Input.l2_export_kvarh() == 0x0174
    assert Input.l3_export_kvarh() == 0x0176
    assert Input.l1_total_kvarh() == 0x0178
    assert Input.l2_total_kvarh() == 0x017A
    assert Input.l3_total_kvarh() == 0x017C
  end

  test "all addresses are even (float32 alignment)" do
    funcs = [
      :phase_1_voltage,
      :phase_2_voltage,
      :phase_3_voltage,
      :phase_1_current,
      :phase_2_current,
      :phase_3_current,
      :phase_1_power,
      :phase_2_power,
      :phase_3_power,
      :total_power,
      :frequency,
      :import_energy,
      :export_energy,
      :l1_l2_voltage,
      :neutral_current,
      :total_kwh
    ]

    for f <- funcs do
      addr = apply(Input, f, [])
      assert rem(addr, 2) == 0, "#{f} address #{addr} is not even"
    end
  end
end

defmodule Sdm630Modbus.Registers.HoldingTest do
  use ExUnit.Case, async: true

  alias Sdm630Modbus.Registers.Holding

  test "baud rate encoding" do
    assert {:ok, 0} = Holding.encode_baud_rate(2400)
    assert {:ok, 2} = Holding.encode_baud_rate(9600)
    assert {:ok, 5} = Holding.encode_baud_rate(115_200)
    assert {:error, :invalid_baud_rate} = Holding.encode_baud_rate(1200)
  end

  test "baud rate decoding" do
    assert {:ok, 9600} = Holding.decode_baud_rate(2.0)
    assert {:ok, 2400} = Holding.decode_baud_rate(0.0)
  end

  test "system type encoding/decoding" do
    assert {:ok, 2} = Holding.encode_system_type(:three_phase_4_wire)
    assert Holding.decode_system_type(2.0) == :three_phase_4_wire
    assert Holding.decode_system_type(0.0) == :single_phase_2_wire
    assert {:error, :invalid_system_type} = Holding.encode_system_type(:bogus)
  end
end
