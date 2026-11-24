defmodule UUIDValidate do
  @uuid_format "xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx"

  def validate(uuid) when is_binary(uuid), do: valid?(uuid, @uuid_format)
  def validate(_), do: false

  defp valid?("", ""), do: true

  defp valid?(<<digit, uuid::binary>>, <<?x, format::binary>>)
       when digit in ?0..?9 or digit in ?A..?F or digit in ?a..?f,
       do: valid?(uuid, format)

  defp valid?(<<"-", uuid::binary>>, <<"-", format::binary>>), do: valid?(uuid, format)
  defp valid?(_, _), do: false
end

# Run this inline suite with `elixir validate_uuid.exs test`.
if List.first(System.argv()) == "test" do
  ExUnit.start()

  defmodule UUIDValidationTest do
    use ExUnit.Case, async: true

    test "accepts canonical UUID text" do
      assert UUIDValidate.validate("123e4567-e89b-12d3-a456-426652340000")
      assert UUIDValidate.validate("123E4567-E89B-12D3-A456-426652340000")
    end

    test "rejects malformed UUID text and non-binaries" do
      refute UUIDValidate.validate("123e4567e89b12d3a456-426652340000")
      refute UUIDValidate.validate(<<"123e4567-e89b-12d3-a456-42665234000", ?x>>)
      refute UUIDValidate.validate(<<"123e4567-e89b-12d3-a456-426652340000", 0>>)
      refute UUIDValidate.validate("")
      refute UUIDValidate.validate(:uuid)
    end
  end
end
