defmodule Scrape do
  # Load HTTPotion and Floki in the host project before invoking the closure.
  def scraper(url, element \\ "body") do
    fn ->
      HTTPotion.get(url)
      |> Map.fetch!(:body)
      |> Floki.parse_document!()
      |> Floki.find(element)
      |> Floki.text()
    end
  end
end
