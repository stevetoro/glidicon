# glidicon

[![Package Version](https://img.shields.io/hexpm/v/glidicon)](https://hex.pm/packages/glidicon)
[![Hex Docs](https://img.shields.io/badge/hex-docs-ffaff3)](https://hexdocs.pm/glidicon/)

Gleam library for generating identicon images. This package targets Erlang.

```sh
gleam add glidicon
gleam add simplifile
```

```gleam
import glidicon
import simplifile

pub fn main() {
  let png = glidicon.create("gleam") |> glidicon.image
  let assert Ok(_) = simplifile.write_bits("gleam.png", png)
}
```

`image` returns a 250x250 PNG as `BitArray` bytes. Write those bytes to a
file rather than treating them as a string.

Further documentation can be found at <https://hexdocs.pm/glidicon>.

## Development

```sh
gleam test  # Run the tests
```
