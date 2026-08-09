# scry_relational

The `relational` kind for [Scry](https://github.com/joetjen/scry)
(lang_spec.md §2/§7) — a `scry_<kind>` package (impl_spec.md §2), but a
**degenerate** one: `relational` has no EP1/EP2 vocabulary of its own.
lang_spec.md says so directly: *"`relational` and `olap` are core-only
kinds today — no grammar-contributing variant, because nothing beyond
core's shared vocabulary has been needed for them."* Core's own
`SELECT`/`WHERE`/`GROUP BY`/nested-`SELECT`-as-`JOIN` semantics already
*are* the relational kind's full grammar — there is no grammar fragment
to compose, and no `Scry.Relational.Grammar`/`.Actions`/`.Executor`
module exists here the way `scry_time_series` has its own.

`scry_core` itself already fully supports a `type Foo: relational`
declaration with zero code from this package (`Scry.Core.TypeCheck`'s
own `@degenerate_kinds ["relational", "olap"]`). So what does this
package add? Two real things: a canonical dependency name a relational
application declares (`{:scry_relational, "~> 0.1"}`, matching
impl_spec.md §5's own consumption model), and `Scry.Relational.parse/1`,
which mirrors every other `scry_<kind>`'s own `<Kind>.parse/1` entry
point — a direct, permanent delegation to `Scry.Core.parse/1`, not a
placeholder for grammar work that hasn't landed.

No `scry_test_relational` package exists either —
[`scry_test_core`](https://github.com/joetjen/scry_test_core) already
exercises exactly this grammar (core's own baseline, byte-identical to
relational's own), so a second, duplicate fixture package would add
nothing genuinely new to test against.

Source: <https://github.com/joetjen/scry_relational>. Specs live in the
separate [`scry`](https://github.com/joetjen/scry) repository; the
grammar/type-check machinery this delegates to lives in
[`scry_core`](https://github.com/joetjen/scry_core).

## Usage

```elixir
{:ok, %Scry.Core.Query{} = query} =
  Scry.Relational.parse(~s(SELECT users WHERE age > 18 { name }))

{:ok, cursor} = Scry.Core.Executor.run(query, MyEngine, conn)
rows = Scry.Core.Cursor.to_list(cursor)
```

There is no `Scry.Relational.Executor` — unlike a kind with real
grammar extensions (`scry_time_series`'s own `LAST`, say, which its own
`Executor.run/5` has to lower into an ordinary predicate first), a
relational query needs no rewriting before execution. Use
`Scry.Core.Executor.run/3,4` directly against whatever `Scry.Relational.
parse/1` returns.

## Installation

```elixir
def deps do
  [
    {:scry_relational, "~> 0.1.0"}
  ]
end
```

## Documentation

Documentation is generated with [ExDoc](https://github.com/elixir-lang/ex_doc):

- Released versions are published to [HexDocs](https://hexdocs.pm) once the
  package ships, at <https://hexdocs.pm/scry_relational>.
- Latest `main` is built and deployed automatically by
  [`.github/workflows/docs.yml`](.github/workflows/docs.yml) to
  [GitHub Pages](https://joetjen.github.io/scry_relational/) on every push to `main`.
