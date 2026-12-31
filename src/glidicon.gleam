//// Generate identicon images from a string.
////
//// An identicon is a 5x5 mirrored grid drawn from an MD5 hash of the input.
//// The first three hash bytes become the foreground RGB color. `image`
//// returns a 250x250 PNG as bytes.
////
//// This package targets Erlang.
////
//// ```gleam
//// import glidicon
////
//// pub fn main() {
////   let identicon = glidicon.create("gleam")
////   let png = glidicon.image(identicon)
//// }
//// ```

import gleam/bit_array
import gleam/crypto
import gleam/int
import gleam/list
import glee_gd as egd

/// A generated identicon.
///
/// The hash, foreground color, and PNG bytes are computed when the identicon
/// is created.
pub opaque type Identicon {
  Identicon(hash: BitArray, color: RGB, image: BitArray)
}

/// An RGB color with integer channels from `0` to `255`.
pub type RGB =
  #(Int, Int, Int)

/// Create an identicon from `input`.
///
/// The same input always produces the same hash, color, and image.
pub fn create(from input: String) -> Identicon {
  identicon()
  |> set_hash(input)
  |> set_color
  |> set_image
}

/// The foreground color derived from the hash.
///
/// The red, green, and blue channels are the first three bytes of `hash`.
pub fn color(identicon: Identicon) -> RGB {
  identicon.color
}

/// The MD5 hash of the input string.
///
/// MD5 is used only as a visual seed. It is not a security primitive.
pub fn hash(identicon: Identicon) -> BitArray {
  identicon.hash
}

/// The identicon as PNG bytes.
///
/// The result is a binary, not UTF-8 text. Write it to a `.png` file or send
/// it as binary data.
pub fn image(identicon: Identicon) -> BitArray {
  identicon.image
}

fn identicon() -> Identicon {
  Identicon(<<>>, #(0, 0, 0), <<>>)
}

fn set_hash(identicon: Identicon, input: String) -> Identicon {
  Identicon(
    ..identicon,
    hash: crypto.hash(crypto.Md5, bit_array.from_string(input)),
  )
}

fn set_color(identicon: Identicon) -> Identicon {
  let assert <<r, g, b, _rest:bits>> = identicon.hash
  Identicon(..identicon, color: #(r, g, b))
}

fn set_image(identicon: Identicon) -> Identicon {
  Identicon(
    ..identicon,
    image: identicon.hash
      |> chunk
      |> mirror_chunks
      |> list.flatten
      |> add_indices
      |> remove_odd_values
      |> calculate_diagonals
      |> draw_image(identicon.color),
  )
}

fn chunk(bits: BitArray) -> List(#(Int, Int, Int)) {
  case bits {
    <<a, b, c, rest:bits>> -> [#(a, b, c), ..chunk(rest)]
    _ -> []
  }
}

fn mirror_chunks(chunks: List(#(Int, Int, Int))) {
  list.map(chunks, fn(chunk) {
    let #(a, b, c) = chunk
    [a, b, c, b, a]
  })
}

fn add_indices(bits: List(Int)) {
  bits |> list.index_map(fn(val, index) { #(index, val) })
}

fn remove_odd_values(bits: List(#(Int, Int))) {
  list.filter(bits, fn(bit) { int.is_even(bit.1) })
}

fn calculate_diagonals(bits: List(#(Int, Int))) {
  list.map(bits, fn(bit) {
    let #(index, _val) = bit
    let horizontal = index % 5 * 50
    let vertical = index / 5 * 50
    let top_left = #(horizontal, vertical)
    let bottom_right = #(horizontal + 50, vertical + 50)
    #(top_left, bottom_right)
  })
}

fn draw_image(
  diagonals: List(#(#(Int, Int), #(Int, Int))),
  color: RGB,
) -> BitArray {
  let assert Ok(image) = egd.create(250, 250)
  let fill_color = egd.color(color)

  let image =
    list.fold(diagonals, image, fn(image, diagonal) {
      let #(top_left, bottom_right) = diagonal
      egd.filled_rectangle(image, top_left, bottom_right, fill_color)
    })

  let rendered = egd.render(image)
  egd.destroy(image)
  let assert Ok(binary) = rendered
  binary
}
