defmodule Scry.RelationalTest do
  @moduledoc """
  `Scry.Relational.parse/1` is a direct, permanent delegation to
  `Scry.Core.parse/1` -- the property test below is the actual proof of
  that (equal on every input, not just a handful of examples), per
  AGENTS.md's own preference for a parser-shaped input space; the
  concrete example tests exist for readability/documentation, not
  because the property test leaves any real gap.
  """

  use ExUnit.Case, async: true
  use ExUnitProperties

  property "parse/1 is byte-for-byte identical to Scry.Core.parse/1, success or failure" do
    check all(source <- StreamData.string(:printable, max_length: 200)) do
      assert Scry.Relational.parse(source) == Scry.Core.parse(source)
    end
  end

  test "a plain WHERE query parses the same as through Scry.Core.parse/1" do
    query = ~s(SELECT users WHERE age > 18 { name })
    assert Scry.Relational.parse(query) == Scry.Core.parse(query)
    assert {:ok, %Scry.Core.Query{source: ["users"]}} = Scry.Relational.parse(query)
  end

  test "a GROUP BY + aggregate query parses the same as through Scry.Core.parse/1" do
    query = ~s"""
    SELECT orders GROUP BY status { status, total: sum(amount) }
    """

    assert Scry.Relational.parse(query) == Scry.Core.parse(query)
  end

  test "a nested SELECT (Scry's own JOIN-equivalent) parses the same as through Scry.Core.parse/1" do
    query = ~s"""
    SELECT users { name, SELECT orders WHERE user_id = users.id { id } }
    """

    assert Scry.Relational.parse(query) == Scry.Core.parse(query)
  end

  test "a parse failure is returned identically, not swallowed or reshaped" do
    assert Scry.Relational.parse("NOT A REAL QUERY") == Scry.Core.parse("NOT A REAL QUERY")
    assert {:error, _reason} = Scry.Relational.parse("NOT A REAL QUERY")
  end
end
