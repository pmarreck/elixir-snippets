# A list generator:
IO.inspect(for n <- [1, 2, 3, 4], do: n * 2)

# A comprehension with two generators
IO.inspect(for x <- [1, 2], y <- [2, 3], do: x * y)

# A comprehension with a generator and a filter
IO.inspect(for n <- [1, 2, 3, 4, 5, 6], rem(n, 2) == 0, do: n)

# Filter using `when`.
users = [user: "john", admin: "meg", guest: "barbara"]
names = for {type, name} when type != :guest <- users, do: String.upcase(name)
IO.inspect(names)

# Parse a binary stream/bitstring.
pixels = <<213, 45, 132, 64, 76, 32, 76, 0, 0, 234, 32, 15>>
IO.inspect(for <<r::8, g::8, b::8 <- pixels>>, do: {r, g, b})

# Remove all spaces from a string.
IO.inspect(for <<c <- " hello world ">>, c != ?\s, into: "", do: <<c>>)

# filtering a bunch of items on a value and extracting another value
room_uuid = "21b2de86-7c75-11e7-8acc-00218628f526"
items = [{1, "Bed", "21b15d72-7c75-11e7-b18d-00218628f526", 1, 490.0, nil},
 {2, "Table", "21b15d72-7c75-11e7-b18d-00218628f526", 1, 105.0, nil},
 {2, "Table", "21b15d72-7c75-11e7-b18d-00218628f526", 1, 105.0, nil},
 {3, "Chair", "21b15d72-7c75-11e7-b18d-00218628f526", 1, 35.0, nil},
 {1, "Bed", "21b1d0c2-7c75-11e7-8c40-00218628f526", 1, 490.0, nil},
 {2, "Table", "21b1d0c2-7c75-11e7-8c40-00218628f526", 1, 105.0, nil},
 {2, "Table", "21b1d0c2-7c75-11e7-8c40-00218628f526", 1, 105.0, nil},
 {3, "Chair", "21b1d0c2-7c75-11e7-8c40-00218628f526", 1, 35.0, nil},
 {1, "Bed", "21b2301c-7c75-11e7-addd-00218628f526", 1, 490.0, nil},
 {2, "Table", "21b2301c-7c75-11e7-addd-00218628f526", 1, 105.0, nil},
 {2, "Table", "21b2301c-7c75-11e7-addd-00218628f526", 1, 105.0, nil},
 {3, "Chair", "21b2301c-7c75-11e7-addd-00218628f526", 1, 35.0, nil},
 {2, "Table", "21b28cba-7c75-11e7-833d-00218628f526", 3, 105.0, nil},
 {3, "Chair", "21b28cba-7c75-11e7-833d-00218628f526", 3, 35.0, nil},
 {8, "Buffet", "21b28cba-7c75-11e7-833d-00218628f526", 3, 210.0, nil},
 {2, "Table", "21b2de86-7c75-11e7-8acc-00218628f526", 4, 105.0, nil},
 {3, "Chair", "21b2de86-7c75-11e7-8acc-00218628f526", 4, 35.0, nil},
 {8, "Buffet", "21b2de86-7c75-11e7-8acc-00218628f526", 4, 210.0, nil}]

# new_items = Enum.filter(items, fn(
#   { _ , _ , ^room_uuid , _room, _ ,_ }) -> true
#   _ -> false
#   end)
new_items = for { _ , _ , ^room_uuid , _room, _ ,_ } = item <- items, do: item
IO.inspect new_items

# Pass "echo" to try the uppercase echo example.
if System.argv() == ["echo"] do
  for line <- IO.stream(:stdio, :line), into: IO.stream(:stdio, :line) do
    String.upcase(line)
  end
end
