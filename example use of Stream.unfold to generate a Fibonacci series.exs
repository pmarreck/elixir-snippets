# Generate the first 50 Fibonacci numbers lazily.
{1, 1}
|> Stream.unfold(fn {a, b} -> {a, {b, a + b}} end)
|> Enum.take(50)
|> IO.inspect()
