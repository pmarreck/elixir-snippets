defmodule Maze do
  def generate(w, h, maze \\ %{}, rand_seed \\ :os.timestamp) do
    :random.seed(rand_seed)
    :rand.seed(:exs64, rand_seed)
    maze_tuples = (for i <- 1..w, j <- 1..h, do: {i,j})
    maze = Enum.reduce(maze_tuples, maze, fn({i,j}, maze) -> Map.put(maze, {:vis, i, j}, true) end)
    get(w, h, walk(:random.uniform(w), :random.uniform(h), maze))
  end

  def print(w, h, maze \\ %{}, rand_seed \\ :os.timestamp) do
    Maze.generate(w, h, maze, rand_seed) |> Enum.each(&IO.puts(&1))
  end

  defp walk(x, y, %{} = maze) do
    Enum.reduce(
      Enum.shuffle([{x-1,y}, {x,y+1}, {x+1,y}, {x,y-1}]),
      %{maze | {:vis, x, y} => false},
      fn({i,j}, maze) ->
        if maze[{:vis, i, j}] do
          walk(i, j, (if i == x, do: Map.put(maze, {:hor, x, max(y, j)}, "+   "), else: Map.put(maze, {:ver, max(x, i), y}, "    ")))
        else
          maze
        end
      end
    )
  end

  defp get(w, h, %{} = maze) do
    Enum.map(1..h, fn j ->
      [(Enum.map(1..w, fn i -> Map.get(maze, {:hor, i, j}, "+---") end) |> Enum.join) <> "+",
       (Enum.map(1..w, fn i -> Map.get(maze, {:ver, i, j}, "|   ") end) |> Enum.join) <> "|"]
    end) ++ [String.duplicate("+---", w) <> "+"]
    |> List.flatten
  end
end

# run this inline suite with "elixir #{__ENV__.file} test"
if System.argv |> List.first == "test" do
  ExUnit.start

  defmodule MazeTest do
    use ExUnit.Case, async: true
    @rand_seed {1454, 367294, 550155}

    if System.version() == "1.20.5" and System.otp_release() == "28" do
      test "5x5 output on Elixir 1.20.5 and OTP 28" do
        assert Maze.generate(5, 5, %{}, @rand_seed) == [
          "+---+---+---+---+---+",
          "|   |           |   |",
          "+   +   +---+   +   +",
          "|       |       |   |",
          "+   +---+   +---+   +",
          "|   |   |   |       |",
          "+   +   +   +   +   +",
          "|   |       |   |   |",
          "+   +---+---+---+   +",
          "|                   |",
          "+---+---+---+---+---+"
        ]
      end
    end

    test "seeded mazes are reproducible and connect every room without loops" do
      for {width, height} <- [{5, 5}, {2, 7}, {1, 1}] do
        rows = Maze.generate(width, height, %{}, @rand_seed)
        assert rows == Maze.generate(width, height, %{}, @rand_seed)
        assert length(rows) == 2 * height + 1
        assert Enum.all?(rows, &(byte_size(&1) == 4 * width + 1))

        boundary = String.duplicate("+---", width) <> "+"
        assert hd(rows) == boundary
        assert List.last(rows) == boundary

        {neighbors, passages} =
          rows
          |> Enum.chunk_every(3, 2, :discard)
          |> Enum.with_index()
          |> Enum.reduce({%{}, 0}, fn {[_top, rooms, floor], y}, graph ->
            assert :binary.first(rooms) == ?|
            assert :binary.last(rooms) == ?|

            Enum.reduce(0..(width - 1), graph, fn x, graph ->
              here = {x, y}
              graph = connect(graph, here, {x + 1, y}, :binary.at(rooms, 4 * x + 4))
              connect(graph, here, {x, y + 1}, :binary.at(floor, 4 * x + 1))
            end)
          end)

        assert passages == width * height - 1
        assert MapSet.size(reachable([{0, 0}], neighbors, MapSet.new())) == width * height
      end
    end

    defp connect({neighbors, passages}, left, right, ?\s) do
      neighbors =
        neighbors
        |> Map.update(left, [right], &[right | &1])
        |> Map.update(right, [left], &[left | &1])

      {neighbors, passages + 1}
    end

    defp connect(graph, _, _, _), do: graph

    defp reachable([], _, visited), do: visited

    defp reachable([room | rest], neighbors, visited) do
      if MapSet.member?(visited, room) do
        reachable(rest, neighbors, visited)
      else
        reachable(Map.get(neighbors, room, []) ++ rest, neighbors, MapSet.put(visited, room))
      end
    end
  end
end

# run this inline performance suite with "elixir #{__ENV__.file} perf"
if System.argv |> List.first == "perf" do
  # just a timing utility
  defmodule Time do
    def now, do: ({msecs, secs, musecs} = :erlang.timestamp; ((msecs*1000000 + secs)*1000000 + musecs)/1000000)
  end
  iters = 5000
  i = 20
  j = 20
  t = Time.now
  Enum.each(1..iters, fn(_) -> Maze.generate(i,j) end)
  IO.puts "elapsed time #{Time.now - t} secs for #{iters} iterations of a #{i}x#{j} maze"
end
