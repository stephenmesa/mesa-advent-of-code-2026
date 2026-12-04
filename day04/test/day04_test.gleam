import day04/internal
import gleam/list
import gleam/result
import gleeunit
import simplifile

pub fn main() -> Nil {
  gleeunit.main()
}

pub fn process_file_part1_test() {
  // Arrange
  let content =
    simplifile.read(from: "priv/input-simple.txt")
    |> result.unwrap("")

  // Act
  let answer = internal.process_file(content)

  // Assert
  assert answer == Ok("16")
}

pub fn part2_test() {
  // Arrange
  let content =
    simplifile.read(from: "priv/input-simple-part2.txt")
    |> result.unwrap("")

  // Act
  let answer = internal.part2(content)

  // Assert
  assert answer == Ok("16")
}

pub fn get_shortest_instructions_length_test() {
  // Arrange
  let cases = [
    #("o??v???y", 5),
    #("rgbrgbrgbr", 3),
    #("?rv", 2),
    #("??bg?v??", 4),
    #("??b?????", 1),
    #("?", 1),
    #("??", 1),
    #("???", 1),
    #("??????", 1),
    #("or", 2),
    #("??or", 2),
    #("g?v????", 3),
    #("?????gv", 2),
    #("ggggggggg", 1),
    #("vy??vyoy", 4),
    #("??y??g?", 2),
    #("?oy?rg", 5),
    #("b?????o?", 4),
  ]
  use #(barcode, expected) <- list.each(cases)

  // Act
  let result = internal.get_shortest_instructions_length(barcode)

  // Assert
  assert result == expected
}
