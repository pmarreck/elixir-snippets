defmodule Halton do
  # Emits a stream of tuples of {numerator, denominator} fractions
  # because I hate floats
  def sequence(b) do
    Stream.resource(
      fn -> {0, 1} end,
      fn {n, d} ->
        {n, d} = compute_next_halton_term(n, d, b)
        {[_fraction = {n, d}], {n, d}}
      end,
      fn x -> x end
    )
  end

  defp compute_next_halton_term(n, d, b) do
    x = d - n
    if x == 1 do
      {1, d * b}
    else
      y = div(d, b)
      y = find_y(y, b, x)
      n = (b + 1) * y - x
      {n, d}
    end
  end

  defp find_y(y, b, x) do
    if x <= y do
      find_y(div(y, b), b, x)
    else
      y
    end
  end
end

# Inline compile-time test...
[{1,2},{1,4},{3,4},{1,8},{5,8},{3,8},{7,8},{1,16},{9,16},{5,16}] = Enum.take(Halton.sequence(2), 10)
