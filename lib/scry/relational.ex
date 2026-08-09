defmodule Scry.Relational do
  @moduledoc """
  The `relational` kind for [Scry](https://github.com/joetjen/scry)
  (lang_spec.md §2/§7) -- a **degenerate kind**, not a stand-in for
  grammar work that hasn't landed yet: `relational` has no EP1/EP2
  vocabulary of its own, and lang_spec.md says so explicitly ("`relational`
  and `olap` are core-only kinds today -- no grammar-contributing
  variant, because nothing beyond core's shared vocabulary has been
  needed for them"). Core's own `SELECT`/`WHERE`/`GROUP BY`/nested-`SELECT`
  -as-`JOIN` semantics already *are* the relational kind's full grammar.

  `scry_core` itself already fully supports a `type Foo: relational`
  declaration with zero code from this package (`Scry.Core.TypeCheck`'s
  own `@degenerate_kinds ["relational", "olap"]`) -- so what does this
  package actually add? Two things, both real: a canonical dependency
  name a relational application declares (`{:scry_relational, "~> 0.1"}`,
  matching impl_spec.md §5's own consumption model), and `parse/1` below,
  which mirrors every other `scry_<kind>`'s own `<Kind>.parse/1` entry
  point so relational code reads the same way graph/time-series/document
  code does, without every caller needing to know relational is the one
  kind that happens to resolve straight back to `Scry.Core.parse/1`.

  **No `Scry.Relational.Executor`, `.Actions`, or `.Grammar` modules
  exist here**, unlike `scry_time_series` -- there is nothing for any of
  them to do. A relational query needs no AST rewriting before
  execution (contrast `Scry.TimeSeries.Executor.run/5`, which lowers
  `LAST` into an ordinary predicate first); use `Scry.Core.Executor.
  run/3,4` directly against the query this module's `parse/1` returns.

  **No `scry_test_relational` package either** -- `scry_test_core`
  already exercises exactly this grammar (core's own baseline, byte-
  identical to relational's own), so a second, duplicate fixture
  package would add nothing genuinely new to test against.
  """

  alias Scry.Core.{CombinedQuery, Query}

  @doc """
  Parses `source` (Scry query text) into a `%Scry.Core.Query{}` (or a
  `%Scry.Core.CombinedQuery{}`, per `Scry.Core.parse/1`'s own combinator
  handling) -- a direct, permanent delegation, not a temporary shim:
  relational has no grammar fragment to compose in, so there is nothing
  for this function to do beyond calling straight through.
  """
  @spec parse(String.t()) :: {:ok, Query.t() | CombinedQuery.t()} | {:error, term()}
  def parse(source) when is_binary(source) do
    Scry.Core.parse(source)
  end
end
