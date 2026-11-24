defmodule Xml do
  # A small XML example for elements, text and double-quoted attributes.
  def parse(xml) when is_binary(xml) do
    {tree, ""} = element(String.trim(xml), false)
    tree
  end

  defp element("<" <> rest, parent_has_attributes) do
    [head, rest] = String.split(rest, ">", parts: 2)
    [tag | attribute_source] = String.split(head, ~r/\s+/u, parts: 2)
    attributes =
      attribute_source
      |> Enum.join()
      |> then(&Regex.scan(~r/([\w:.-]+)\s*=\s*"([^"]*)"/u, &1, capture: :all_but_first))
      |> Map.new(fn [key, value] -> {key, value} end)

    has_attributes = parent_has_attributes or map_size(attributes) > 0
    {rest, children, text} = contents(rest, tag, has_attributes, [], [])
    value = if children == [], do: text |> Enum.reverse() |> IO.iodata_to_binary(), else: children
    {%{tag => shape(value, attributes, parent_has_attributes)}, rest}
  end

  defp contents("</" <> rest, tag, _has_attributes, children, text) do
    closing = tag <> ">"
    true = String.starts_with?(rest, closing)
    {String.replace_prefix(rest, closing, ""), children, text}
  end

  defp contents("<" <> _ = rest, tag, has_attributes, children, text) do
    {child, rest} = element(rest, has_attributes)
    contents(rest, tag, has_attributes, [child | children], text)
  end

  defp contents(rest, tag, has_attributes, children, text) do
    [chunk, rest] = String.split(rest, "<", parts: 2)
    contents("<" <> rest, tag, has_attributes, children, [chunk | text])
  end

  # Preserve the sample's original output shape, including sibling order.
  defp shape(value, attributes, true), do: %{attribs: attributes, vals: List.wrap(value)}
  defp shape(value, attributes, false) when map_size(attributes) > 0,
    do: %{attribs: attributes, vals: value}

  defp shape([child], _attributes, false), do: child
  defp shape(value, _attributes, false), do: value
end

# run this inline suite with "elixir #{__ENV__.file} test"
if System.argv |> List.first == "test" do
  ExUnit.start

  defmodule XmlTest do
    use ExUnit.Case, async: true

    test "parses just a root node with a value" do
      assert Xml.parse("<root>value</root>") == %{"root" => "value"}
    end

    test "parses a root node with no value" do
      assert Xml.parse("<a></a>") == %{"a" => ""}
    end

    test "parses two nested tags with a value" do
      assert Xml.parse("<a><b>c</b></a>") == %{"a" => %{"b" => "c"}}
    end

    test "parses multiple identical tags" do
      assert Xml.parse("<a><b>foo</b><b>bar</b></a>") ==
        %{"a" =>
          [
            %{"b" => "bar"},
            %{"b" => "foo"}
          ]
        }
    end

    test "parses an attribute" do
      assert Xml.parse("<a href=\"http\">b</a>") == %{"a" => %{:attribs => %{"href" => "http"}, :vals => "b"}}
    end

    test "parses multiple identical tags with attributes" do
      assert Xml.parse("<a href=\"http\"><b id=\"1\">foo</b><b>bar</b>text</a>") ==
        %{"a" => %{attribs: %{"href" => "http"}, vals: [
          %{"b" => %{attribs: %{}, vals: ["bar"]}},
          %{"b" => %{attribs: %{"id" => "1"}, vals: ["foo"]}}
        ]}}
    end

    test "raises if end tag doesn't match start tag" do
      assert_raise MatchError, fn -> Xml.parse("<root>value</rot>") end
    end

  end
end
