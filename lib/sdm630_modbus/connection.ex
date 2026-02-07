defmodule Sdm630Modbus.Connection do
  @moduledoc """
  GenServer managing the Modbus connection to an Eastron SDM630 energy meter.

  Supports both **Modbus RTU** (RS485) and **Modbus TCP** transports.

  ## SDM630 Protocol Notes

  - Input registers (3X): FC 0x04, read-only measured values
  - Holding registers (4X): FC 0x03 (read) / FC 0x10 (write)
  - All values: IEEE 754 float32 (2 registers per parameter)
  - Max 40 parameters (80 registers) per read request
  - Register addresses must be even (start of float32 pair)
  - Slave address: 1-247 (configurable, default 1)
  - Default baud: 9600, 8 data bits, Even parity, 1 stop bit

  ## Usage (RTU)

      {:ok, conn} = Sdm630Modbus.Connection.start_link(
        transport: :rtu,
        tty: "/dev/ttyUSB0",
        slave_id: 1
      )

  ## Usage (TCP)

      {:ok, conn} = Sdm630Modbus.Connection.start_link(
        transport: :tcp,
        ip: {192, 168, 1, 100},
        port: 502
      )
  """

  use GenServer

  alias Sdm630Modbus.DataTypes
  alias Sdm630Modbus.Registers.{Input, Holding}

  @default_slave_id 1
  @registers_per_param 2

  # ── Public API: Lifecycle ──

  @doc """
  Start the connection GenServer.

  ## Common Options

  - `:transport` - `:tcp` or `:rtu` (required)
  - `:slave_id` - Modbus unit ID (default: 1)
  - `:name` - Optional GenServer name

  ## RTU Options

  - `:tty` - Serial port path (required)
  - `:baud` - Baud rate (default: 9600)
  - `:parity` - `:even` (default), `:odd`, or `:none`
  - `:timeout` - Response timeout in ms (default: 3000)

  ## TCP Options

  - `:ip` - IP address tuple (required)
  - `:port` - TCP port (default: 502)
  - `:timeout` - Response timeout in ms (default: 5000)
  """
  def start_link(opts) do
    name = Keyword.get(opts, :name)
    gen_opts = if name, do: [name: name], else: []
    GenServer.start_link(__MODULE__, opts, gen_opts)
  end

  def stop(pid), do: GenServer.stop(pid)

  # ── Raw Register Access ──

  @doc """
  Read input registers (FC 0x04). Returns `{:ok, [values]}`.
  `count` is in 16-bit registers (use 2 per float parameter).
  """
  def read_input_registers(pid, address, count) do
    GenServer.call(pid, {:read_input, address, count})
  end

  @doc """
  Read a single float32 from input registers.
  Returns `{:ok, float_value}`.
  """
  def read_input_float(pid, address) do
    with {:ok, [hi, lo]} <- read_input_registers(pid, address, 2) do
      {:ok, DataTypes.decode_float32(hi, lo)}
    end
  end

  @doc """
  Read multiple consecutive float32 values from input registers.
  `param_count` = number of float parameters to read.
  Returns `{:ok, [float_values]}`.
  """
  def read_input_floats(pid, address, param_count) do
    count = param_count * @registers_per_param
    with {:ok, registers} <- read_input_registers(pid, address, count) do
      {:ok, DataTypes.decode_float32_list(registers)}
    end
  end

  @doc "Read holding registers (FC 0x03)."
  def read_holding_registers(pid, address, count) do
    GenServer.call(pid, {:read_holding, address, count})
  end

  @doc "Read a single float32 from holding registers."
  def read_holding_float(pid, address) do
    with {:ok, [hi, lo]} <- read_holding_registers(pid, address, 2) do
      {:ok, DataTypes.decode_float32(hi, lo)}
    end
  end

  @doc "Write holding registers (FC 0x10). Write one float32 parameter at a time."
  def write_holding_float(pid, address, value) do
    [hi, lo] = DataTypes.encode_float32(value)
    GenServer.call(pid, {:write_holding, address, [hi, lo]})
  end

  # ── Per-Phase Readings ──

  @doc "Read phase 1 voltage (Volts)."
  def read_phase_1_voltage(pid), do: read_input_float(pid, Input.phase_1_voltage())
  @doc "Read phase 2 voltage (Volts)."
  def read_phase_2_voltage(pid), do: read_input_float(pid, Input.phase_2_voltage())
  @doc "Read phase 3 voltage (Volts)."
  def read_phase_3_voltage(pid), do: read_input_float(pid, Input.phase_3_voltage())

  @doc "Read phase 1 current (Amps)."
  def read_phase_1_current(pid), do: read_input_float(pid, Input.phase_1_current())
  @doc "Read phase 2 current (Amps)."
  def read_phase_2_current(pid), do: read_input_float(pid, Input.phase_2_current())
  @doc "Read phase 3 current (Amps)."
  def read_phase_3_current(pid), do: read_input_float(pid, Input.phase_3_current())

  @doc "Read phase 1 active power (Watts)."
  def read_phase_1_power(pid), do: read_input_float(pid, Input.phase_1_power())
  @doc "Read phase 2 active power (Watts)."
  def read_phase_2_power(pid), do: read_input_float(pid, Input.phase_2_power())
  @doc "Read phase 3 active power (Watts)."
  def read_phase_3_power(pid), do: read_input_float(pid, Input.phase_3_power())

  @doc "Read phase 1 power factor."
  def read_phase_1_pf(pid), do: read_input_float(pid, Input.phase_1_power_factor())
  @doc "Read phase 2 power factor."
  def read_phase_2_pf(pid), do: read_input_float(pid, Input.phase_2_power_factor())
  @doc "Read phase 3 power factor."
  def read_phase_3_pf(pid), do: read_input_float(pid, Input.phase_3_power_factor())

  # ── System Totals ──

  @doc "Read total system power (Watts)."
  def read_total_power(pid), do: read_input_float(pid, Input.total_power())

  @doc "Read total system volt amps (VA)."
  def read_total_va(pid), do: read_input_float(pid, Input.total_volt_amps())

  @doc "Read total system VAr (VAr)."
  def read_total_var(pid), do: read_input_float(pid, Input.total_var())

  @doc "Read total system power factor."
  def read_total_power_factor(pid), do: read_input_float(pid, Input.total_power_factor())

  @doc "Read supply frequency (Hz)."
  def read_frequency(pid), do: read_input_float(pid, Input.frequency())

  @doc "Read average line to neutral voltage (Volts)."
  def read_average_ln_voltage(pid), do: read_input_float(pid, Input.average_ln_voltage())

  @doc "Read average line current (Amps)."
  def read_average_current(pid), do: read_input_float(pid, Input.average_current())

  @doc "Read neutral current (Amps)."
  def read_neutral_current(pid), do: read_input_float(pid, Input.neutral_current())

  # ── Line-to-Line Voltages ──

  @doc "Read L1-L2 voltage (Volts)."
  def read_l1_l2_voltage(pid), do: read_input_float(pid, Input.l1_l2_voltage())
  @doc "Read L2-L3 voltage (Volts)."
  def read_l2_l3_voltage(pid), do: read_input_float(pid, Input.l2_l3_voltage())
  @doc "Read L3-L1 voltage (Volts)."
  def read_l3_l1_voltage(pid), do: read_input_float(pid, Input.l3_l1_voltage())
  @doc "Read average L-L voltage (Volts)."
  def read_average_ll_voltage(pid), do: read_input_float(pid, Input.average_ll_voltage())

  # ── Energy ──

  @doc "Read import active energy since last reset (kWh)."
  def read_import_energy(pid), do: read_input_float(pid, Input.import_energy())

  @doc "Read export active energy since last reset (kWh)."
  def read_export_energy(pid), do: read_input_float(pid, Input.export_energy())

  @doc "Read import reactive energy since last reset (kVArh)."
  def read_import_reactive_energy(pid), do: read_input_float(pid, Input.import_reactive_energy())

  @doc "Read export reactive energy since last reset (kVArh)."
  def read_export_reactive_energy(pid), do: read_input_float(pid, Input.export_reactive_energy())

  @doc "Read total kWh (kWh)."
  def read_total_kwh(pid), do: read_input_float(pid, Input.total_kwh())

  @doc "Read total kVArh (kVArh)."
  def read_total_kvarh(pid), do: read_input_float(pid, Input.total_kvarh())

  # ── THD ──

  @doc "Read phase 1 voltage THD (%)."
  def read_phase_1_voltage_thd(pid), do: read_input_float(pid, Input.phase_1_voltage_thd())
  @doc "Read phase 2 voltage THD (%)."
  def read_phase_2_voltage_thd(pid), do: read_input_float(pid, Input.phase_2_voltage_thd())
  @doc "Read phase 3 voltage THD (%)."
  def read_phase_3_voltage_thd(pid), do: read_input_float(pid, Input.phase_3_voltage_thd())

  @doc "Read phase 1 current THD (%)."
  def read_phase_1_current_thd(pid), do: read_input_float(pid, Input.phase_1_current_thd())
  @doc "Read phase 2 current THD (%)."
  def read_phase_2_current_thd(pid), do: read_input_float(pid, Input.phase_2_current_thd())
  @doc "Read phase 3 current THD (%)."
  def read_phase_3_current_thd(pid), do: read_input_float(pid, Input.phase_3_current_thd())

  # ── Demand ──

  @doc "Read total system power demand (Watts)."
  def read_total_power_demand(pid), do: read_input_float(pid, Input.total_power_demand())

  @doc "Read maximum total system power demand (Watts)."
  def read_max_total_power_demand(pid), do: read_input_float(pid, Input.max_total_power_demand())

  # ── Batch Reads (efficient multi-parameter reads) ──

  @doc """
  Read all per-phase basic parameters in a single request.
  Returns a map with phase 1-3 voltage, current, power, VA, VAr, PF, and angle.
  21 parameters in one read (42 registers).
  """
  def read_phase_basics(pid) do
    {addr, count} = Input.phase_basics_range()
    with {:ok, registers} <- read_input_registers(pid, addr, count) do
      values = DataTypes.decode_float32_list(registers)
      {:ok, %{
        phase_1_voltage: Enum.at(values, 0),
        phase_2_voltage: Enum.at(values, 1),
        phase_3_voltage: Enum.at(values, 2),
        phase_1_current: Enum.at(values, 3),
        phase_2_current: Enum.at(values, 4),
        phase_3_current: Enum.at(values, 5),
        phase_1_power: Enum.at(values, 6),
        phase_2_power: Enum.at(values, 7),
        phase_3_power: Enum.at(values, 8),
        phase_1_va: Enum.at(values, 9),
        phase_2_va: Enum.at(values, 10),
        phase_3_va: Enum.at(values, 11),
        phase_1_var: Enum.at(values, 12),
        phase_2_var: Enum.at(values, 13),
        phase_3_var: Enum.at(values, 14),
        phase_1_pf: Enum.at(values, 15),
        phase_2_pf: Enum.at(values, 16),
        phase_3_pf: Enum.at(values, 17),
        phase_1_angle: Enum.at(values, 18),
        phase_2_angle: Enum.at(values, 19),
        phase_3_angle: Enum.at(values, 20)
      }}
    end
  end

  @doc """
  Read energy accumulators in a single request.
  Returns import/export kWh, kVArh, kVAh, and Ah.
  """
  def read_energy_summary(pid) do
    {addr, count} = Input.energy_range()
    with {:ok, registers} <- read_input_registers(pid, addr, count) do
      values = DataTypes.decode_float32_list(registers)
      {:ok, %{
        import_kwh: Enum.at(values, 0),
        export_kwh: Enum.at(values, 1),
        import_kvarh: Enum.at(values, 2),
        export_kvarh: Enum.at(values, 3),
        total_kvah: Enum.at(values, 4),
        total_ah: Enum.at(values, 5)
      }}
    end
  end

  @doc """
  Read all line-to-line voltages in a single request.
  """
  def read_ll_voltages(pid) do
    {addr, count} = Input.ll_voltage_range()
    with {:ok, registers} <- read_input_registers(pid, addr, count) do
      values = DataTypes.decode_float32_list(registers)
      {:ok, %{
        l1_l2: Enum.at(values, 0),
        l2_l3: Enum.at(values, 1),
        l3_l1: Enum.at(values, 2),
        average: Enum.at(values, 3)
      }}
    end
  end

  @doc """
  Read a comprehensive system snapshot with multiple batch reads.
  Returns per-phase data, totals, energy, and frequency.
  """
  def read_snapshot(pid) do
    with {:ok, phases} <- read_phase_basics(pid),
         {:ok, total_power} <- read_total_power(pid),
         {:ok, total_va} <- read_total_va(pid),
         {:ok, total_var} <- read_total_var(pid),
         {:ok, total_pf} <- read_total_power_factor(pid),
         {:ok, frequency} <- read_frequency(pid),
         {:ok, energy} <- read_energy_summary(pid) do
      {:ok,
       Map.merge(phases, %{
         total_power: total_power,
         total_va: total_va,
         total_var: total_var,
         total_pf: total_pf,
         frequency: frequency,
         import_kwh: energy.import_kwh,
         export_kwh: energy.export_kwh,
         import_kvarh: energy.import_kvarh,
         export_kvarh: energy.export_kvarh
       })}
    end
  end

  # ── Holding Register Operations ──

  @doc "Read the current demand period (minutes)."
  def read_demand_period(pid), do: read_holding_float(pid, Holding.demand_period())

  @doc "Write the demand period (valid: 0, 1, 2, 5, 10, 15, 20, 30, 60 minutes)."
  def write_demand_period(pid, minutes), do: write_holding_float(pid, Holding.demand_period(), minutes * 1.0)

  @doc "Read the current system type."
  def read_system_type(pid) do
    with {:ok, value} <- read_holding_float(pid, Holding.system_type()) do
      {:ok, Holding.decode_system_type(value)}
    end
  end

  @doc "Write the system type (:single_phase_2_wire, :three_phase_3_wire, :three_phase_4_wire)."
  def write_system_type(pid, type) do
    with {:ok, val} <- Holding.encode_system_type(type) do
      write_holding_float(pid, Holding.system_type(), val * 1.0)
    end
  end

  @doc "Read the current baud rate."
  def read_baud_rate(pid) do
    with {:ok, value} <- read_holding_float(pid, Holding.baud_rate()) do
      Holding.decode_baud_rate(value)
    end
  end

  @doc "Write the baud rate (2400, 4800, 9600, 19200, 38400, 115200)."
  def write_baud_rate(pid, baud) do
    with {:ok, val} <- Holding.encode_baud_rate(baud) do
      write_holding_float(pid, Holding.baud_rate(), val * 1.0)
    end
  end

  @doc "Read the current slave address."
  def read_slave_address(pid), do: read_holding_float(pid, Holding.slave_address())

  @doc "Write the slave address (1-247)."
  def write_slave_address(pid, addr) when addr >= 1 and addr <= 247 do
    write_holding_float(pid, Holding.slave_address(), addr * 1.0)
  end

  # ── GenServer Implementation ──

  @impl true
  def init(opts) do
    transport = Keyword.fetch!(opts, :transport)
    slave_id = Keyword.get(opts, :slave_id, @default_slave_id)

    case transport do
      :tcp -> init_tcp(opts, slave_id)
      :rtu -> init_rtu(opts, slave_id)
    end
  end

  defp init_tcp(opts, slave_id) do
    ip = Keyword.fetch!(opts, :ip)
    port = Keyword.get(opts, :port, 502)
    timeout = Keyword.get(opts, :timeout, 5000)

    case Modbux.Tcp.Client.start_link(ip: ip, tcp_port: port, timeout: timeout, active: false) do
      {:ok, pid} ->
        case Modbux.Tcp.Client.connect(pid) do
          :ok -> {:ok, %{transport: :tcp, client: pid, slave_id: slave_id}}
          {:error, reason} -> {:stop, {:connect_failed, reason}}
        end

      {:error, reason} ->
        {:stop, reason}
    end
  end

  defp init_rtu(opts, slave_id) do
    tty = Keyword.fetch!(opts, :tty)
    baud = Keyword.get(opts, :baud, 9600)
    parity = Keyword.get(opts, :parity, :even)
    timeout = Keyword.get(opts, :timeout, 3000)

    uart_opts = [
      speed: baud,
      data_bits: 8,
      stop_bits: if(parity == :none, do: 2, else: 1),
      parity: parity,
      rx_framing_timeout: 500
    ]

    case Modbux.Rtu.Master.start_link(
           tty: tty,
           timeout: timeout,
           uart_opts: uart_opts,
           active: false
         ) do
      {:ok, pid} -> {:ok, %{transport: :rtu, client: pid, slave_id: slave_id}}
      {:error, reason} -> {:stop, reason}
    end
  end

  @impl true
  def handle_call({:read_input, address, count}, _from, state) do
    # FC 0x04 → :rir (read input registers)
    result = do_request(state, {:rir, state.slave_id, address, count})
    {:reply, result, state}
  end

  def handle_call({:read_holding, address, count}, _from, state) do
    # FC 0x03 → :rhr (read holding registers)
    result = do_request(state, {:rhr, state.slave_id, address, count})
    {:reply, result, state}
  end

  def handle_call({:write_holding, address, values}, _from, state) do
    # FC 0x10 → :phr with list (write multiple holding registers)
    result = do_request(state, {:phr, state.slave_id, address, values})

    reply =
      case result do
        :ok -> :ok
        {:ok, _} -> :ok
        error -> error
      end

    {:reply, reply, state}
  end

  defp do_request(%{transport: :tcp, client: pid}, cmd) do
    :ok = Modbux.Tcp.Client.request(pid, cmd)
    Modbux.Tcp.Client.confirmation(pid)
  end

  defp do_request(%{transport: :rtu, client: pid}, cmd) do
    Modbux.Rtu.Master.request(pid, cmd)
  end
end
