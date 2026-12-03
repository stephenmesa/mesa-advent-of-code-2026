import day02/internal
import gleam/list
import gleeunit

pub fn main() -> Nil {
  gleeunit.main()
}

pub fn process_file_part1_test() {
  // Arrange
  let cases = [
    #("obbvb", Ok("16")),
    #("roygbv", Ok("11")),
    #("vbgyor", Ok("30")),
    #("vvvvvv", Ok("35")),
  ]

  // Act
  use #(pattern, expected) <- list.each(cases)

  // Assert
  assert internal.process_file(pattern) == expected
}

pub fn part2_test() {
  // Arrange
  let cases = [
    #("rybryb", Ok("32")),
    #("vrvbvg", Ok("33")),
    #("groovyyoyo", Ok("55")),
    #("roygbvroygbvroygbv", Ok("103")),
  ]

  // Act
  use #(pattern, expected) <- list.each(cases)

  // Assert
  assert internal.part2(pattern) == expected
}
