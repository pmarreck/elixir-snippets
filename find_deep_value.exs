defmodule EnumTools do

  def find_deep_values(map, value) when is_map(map), do: find_deep_values(map, value, [])

  defp find_deep_values(map, value, path) do
    Enum.flat_map(map, fn
      {key, child} when is_map(child) -> find_deep_values(child, value, [key | path])
      {key, leaf} when leaf == value -> [Enum.reverse([key | path])]
      _ -> []
    end)
  end
end


# run this inline suite with "elixir #{__ENV__.file} test"
if System.argv |> List.first == "test" do
  ExUnit.start

  defmodule FindDeepTest do
    use ExUnit.Case, async: true
    alias EnumTools, as: ET

    test "find a deep value" do
      assert ET.find_deep_values(%{a: %{b: %{c: "d"}, e: "f"}, g: "h"}, "d") == [[:a, :b, :c]]
    end

    # negative case
    test "could not find a deep value" do
      assert ET.find_deep_values(%{a: %{b: %{c: "d"}}}, "f") == []
    end

  end
end
