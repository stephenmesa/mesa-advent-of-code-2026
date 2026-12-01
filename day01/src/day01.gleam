import day01/internal
import gleam/io
import simplifile

pub fn main() -> Nil {
  case simplifile.read(from: "priv/input.txt") {
    Ok(content) -> {
      case internal.process_file(content, True) {
        Ok(answer) -> io.println("Part 1:" <> answer)
        Error(_) -> io.println("Could not process the file contents")
      }
      case internal.process_file(content, False) {
        Ok(answer) -> io.println("Part 2:" <> answer)
        Error(_) -> io.println("Could not process the file contents")
      }
    }
    Error(_) -> io.println("Could not read the file")
  }
}
