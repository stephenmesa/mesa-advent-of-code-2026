import day03/internal
import gleam/list
import gleam/result
import gleeunit
import simplifile

pub fn main() -> Nil {
  gleeunit.main()
}

pub fn process_file_part1_test() {
  // Arrange
  let filenames = [
    #("priv/test-data/part-one/one-square/input-1.txt", Ok("1")),
    #("priv/test-data/part-one/one-square/input-2.txt", Ok("1")),
    #("priv/test-data/part-one/one-square/input-3.txt", Ok("1")),
    #("priv/test-data/part-one/one-square/input-4.txt", Ok("1")),
    #("priv/test-data/part-one/two-square/input-1.txt", Ok("2")),
    #("priv/test-data/part-one/two-square/input-2.txt", Ok("2")),
    #("priv/test-data/part-one/two-square/input-3.txt", Ok("2")),
    #("priv/test-data/part-one/two-square/input-4.txt", Ok("2")),
    #("priv/test-data/part-one/input-simple-five-square.txt", Ok("5")),
    #("priv/test-data/part-one/input-simple-thirty-square.txt", Ok("30")),
  ]

  use #(filename, expected_result) <- list.each(filenames)

  let content =
    simplifile.read(from: filename)
    |> result.unwrap("")

  // Act
  let answer = internal.process_file(content)

  // Assert
  assert answer == expected_result
}

pub fn process_file_part2_test() {
  // Arrange
  let filenames = [
    #("priv/test-data/part-two/input-1-1.txt", Ok("1")),
    #("priv/test-data/part-two/input-1-2.txt", Ok("1")),
    #("priv/test-data/part-two/input-1-3.txt", Ok("1")),
    #("priv/test-data/part-two/input-1-4.txt", Ok("1")),
    #("priv/test-data/part-two/input-5.txt", Ok("5")),
    #("priv/test-data/part-two/input-6-1.txt", Ok("6")),
    #("priv/test-data/part-two/input-6-2.txt", Ok("6")),
    #("priv/test-data/part-two/input-196.txt", Ok("196")),
  ]

  use #(filename, expected_result) <- list.each(filenames)

  let content =
    simplifile.read(from: filename)
    |> result.unwrap("")

  // Act
  let answer = internal.part2(content)

  // Assert
  assert answer == expected_result
}
