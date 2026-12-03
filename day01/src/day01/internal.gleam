import gleam/dict
import gleam/int
import gleam/list
import gleam/string

fn is_not_empty(content: String) {
  content != ""
}

pub fn process_file(content: String, highest: Bool) -> Result(String, Nil) {
  let lines =
    content
    |> string.split("\n")
    |> list.map(string.trim)
    |> list.filter(is_not_empty)

  case list.try_map(lines, int.parse) {
    Error(_) -> Error(Nil)
    Ok(numbers) -> {
      let counts =
        list.fold(numbers, dict.new(), fn(counts, id) {
          let count = case dict.get(counts, id) {
            Ok(count) -> count
            Error(_) -> 0
          }
          dict.insert(counts, id, count + 1)
        })

      let top_three =
        counts
        |> dict.to_list
        |> list.sort(by: fn(a, b) {
          case highest {
            True -> int.compare(b.1, a.1)
            False -> int.compare(a.1, b.1)
          }
        })
        |> list.take(3)

      case top_three {
        [#(first_id, _), #(second_id, _), #(third_id, _)] ->
          Ok(int.to_string(first_id * second_id * third_id))
        _ -> Error(Nil)
      }
    }
  }
}
