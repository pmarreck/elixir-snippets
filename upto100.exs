defmodule Upto100 do
  def go do
    explore("1", 2, 0, 1)
  end

  defp explore(expression, 10, subtotal, term) do
    if subtotal + term == 100, do: IO.puts(expression)
  end

  defp explore(expression, digit, subtotal, term) do
    suffix = Integer.to_string(digit)
    sign = if term < 0, do: -1, else: 1
    next = digit + 1
    explore(expression <> suffix, next, subtotal, term * 10 + sign * digit)
    explore(expression <> "+" <> suffix, next, subtotal + term, digit)
    explore(expression <> "-" <> suffix, next, subtotal + term, -digit)
  end
end

Upto100.go()
