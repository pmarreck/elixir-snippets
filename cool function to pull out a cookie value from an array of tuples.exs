defmodule Cookie do
  def run([{"Set-Cookie", _}, {"Set-Cookie", value} | _]), do: value
  def run([{"Set-Cookie", value} | _]), do: value
  def run([_ | rest]), do: run(rest)
  def run([]), do: nil
end
