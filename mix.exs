defmodule Sdm630Modbus.MixProject do
  use Mix.Project

  def project do
    [
      app: :sdm630_modbus,
      version: "0.1.0",
      elixir: "~> 1.14",
      start_permanent: Mix.env() == :prod,
      deps: deps(),
      description: "Eastron SDM630 three-phase energy meter Modbus RTU/TCP protocol implementation"
    ]
  end

  def application do
    [
      extra_applications: [:logger]
    ]
  end

  defp deps do
    [
      {:modbux, "~> 0.3.14"},
      {:ex_doc, "~> 0.31", only: :dev, runtime: false}
    ]
  end
end
