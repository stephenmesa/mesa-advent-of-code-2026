import day06/internal
import gleam/result
import gleeunit
import simplifile

pub fn main() -> Nil {
  gleeunit.main()
}

pub fn part1_test() {
  // Arrange
  let content =
    simplifile.read(from: "priv/input-simple.txt")
    |> result.unwrap("")

  // Act
  let answer = internal.part1(content)

  // Assert
  assert answer == Ok("6")
}
// pub fn part2_test() {
//   // Arrange
//   let content =
//     simplifile.read(from: "priv/input-simple.txt")
//     |> result.unwrap("")

//   // Act
//   let answer = internal.part2(content)

//   // Assert
//   assert answer == Ok("35332647")
// }
