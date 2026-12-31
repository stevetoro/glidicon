import gleam/bit_array
import gleam/list
import gleeunit
import gleeunit/should
import glidicon
import simplifile

pub fn main() {
  gleeunit.main()
}

pub fn identicon_create_test() {
  list.each(fixture_names(), fn(file_name) {
    glidicon.create(file_name)
    |> glidicon.image
    |> should_be_fixture(file_name)
  })
}

pub fn identicon_hash_test() {
  list.each(known_identicons(), fn(known) {
    glidicon.create(known.name)
    |> glidicon.hash
    |> should.equal(known.hash)
  })
}

pub fn identicon_color_test() {
  list.each(known_identicons(), fn(known) {
    glidicon.create(known.name)
    |> glidicon.color
    |> should.equal(known.color)
  })
}

type KnownIdenticon {
  KnownIdenticon(name: String, hash: BitArray, color: #(Int, Int, Int))
}

fn fixture_names() -> List(String) {
  ["erlang", "joearmstrong", "elixir", "josevalim", "gleam", "louispilfold"]
}

fn known_identicons() -> List(KnownIdenticon) {
  [
    KnownIdenticon("erlang", md5("622c84b69ee448a07d80de5cbeb13e3d"), #(
      98,
      44,
      132,
    )),
    KnownIdenticon("joearmstrong", md5("10bf7e66304b84af1c8e1486374a45ec"), #(
      16,
      191,
      126,
    )),
    KnownIdenticon("elixir", md5("74b565865a192cc8693c530d48eb383a"), #(
      116,
      181,
      101,
    )),
    KnownIdenticon("josevalim", md5("a8305b2589c8a8354717693c3a33efc8"), #(
      168,
      48,
      91,
    )),
    KnownIdenticon("gleam", md5("c38f933e3ca3a33dfe84dc5257d75e41"), #(
      195,
      143,
      147,
    )),
    KnownIdenticon("louispilfold", md5("41cdd0002f7e8c3735b6aadd548604e8"), #(
      65,
      205,
      208,
    )),
  ]
}

fn md5(hex: String) -> BitArray {
  let assert Ok(bits) = bit_array.base16_decode(hex)
  bits
}

fn should_be_fixture(image: BitArray, file_name: String) {
  let image_b64 = bit_array.base64_encode(image, False)

  let file_b64 =
    simplifile.read_bits("test/fixtures/" <> file_name <> ".png")
    |> should.be_ok
    |> bit_array.base64_encode(False)

  image_b64 |> should.equal(file_b64)
}
