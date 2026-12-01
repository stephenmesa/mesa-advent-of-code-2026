import day01/internal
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
  let answer = internal.process_file(content, True)

  // Assert
  assert answer == Ok("186276")
}

pub fn process_file_part2_test() {
  // Arrange
  let content =
    simplifile.read(from: "priv/input-simple.txt")
    |> result.unwrap("")

  // Act
  let answer = internal.process_file(content, False)

  // Assert
  assert answer == Ok("193050")
}
