import gleam/int
import gleam/list
import gleam/option
import gleam/regexp
import gleam/result
import gleam/set
import gleam/string

type Button {
  Append(operand: Int)
  Multiply(operand: Int)
  Divide(operand: Int)
  Replace(old_value: Int, new_value: Int)
  Octal
  Backspace
}

fn parse_button(button_text: String) -> Result(Button, Nil) {
  case
    button_text
    |> string.replace("[", "")
    |> string.replace("]", "")
  {
    "bksp" -> Ok(Backspace)
    "oct" -> Ok(Octal)
    "" -> Error(Nil)
    str -> {
      let assert Ok(button_type_pattern) =
        regexp.from_string("^(?:(\\d+)->(\\d+)|\\*(\\d+)|/(\\d+)|(\\d+))$")
      let matches = regexp.scan(button_type_pattern, str)
      case matches {
        [
          regexp.Match(
            submatches: [option.Some(old_value), option.Some(new_value), ..],
            ..,
          ),
          ..
        ] -> {
          use old_value_num <- result.try(int.parse(old_value))
          use new_value_num <- result.try(int.parse(new_value))
          Ok(Replace(old_value_num, new_value_num))
        }
        [regexp.Match(submatches: [_, _, option.Some(operand), ..], ..), ..] -> {
          use operand_int <- result.try(int.parse(operand))
          Ok(Multiply(operand_int))
        }
        [regexp.Match(submatches: [_, _, _, option.Some(operand), ..], ..), ..] -> {
          use operand_int <- result.try(int.parse(operand))
          Ok(Divide(operand_int))
        }
        [regexp.Match(submatches: [_, _, _, _, option.Some(operand)], ..), ..] -> {
          use operand_int <- result.try(int.parse(operand))
          Ok(Append(operand_int))
        }
        _ -> Error(Nil)
      }
    }
  }
}

fn get_buttons(content: String) -> Result(List(Button), Nil) {
  string.split(content, " ")
  |> list.try_map(parse_button)
}

fn convert_number_to_octal(number: Int) -> Result(Int, Nil) {
  int.parse(int.to_base8(number))
}

fn backspace_number(number: Int) -> Result(Int, Nil) {
  case number {
    num if num < 10 && num > -10 -> Ok(0)
    num -> {
      let num_str = int.to_string(num)
      int.parse(string.slice(num_str, 0, string.length(num_str) - 1))
    }
  }
}

fn replace_number(
  number: Int,
  old_value: Int,
  new_value: Int,
) -> Result(Int, Nil) {
  number
  |> int.to_string()
  |> string.replace(int.to_string(old_value), int.to_string(new_value))
  |> int.parse()
}

fn append_number(number: Int, operand: Int) -> Result(Int, Nil) {
  case number {
    0 -> Ok(operand)
    num -> int.parse(int.to_string(num) <> int.to_string(operand))
  }
}

fn process_button(number: Int, button: Button) -> Result(Int, Nil) {
  case button {
    Append(operand) -> append_number(number, operand)
    Multiply(operand) -> Ok(int.multiply(number, operand))
    Divide(operand) -> int.floor_divide(number, operand)
    Replace(old_value, new_value) ->
      replace_number(number, old_value, new_value)
    Octal -> convert_number_to_octal(number)
    Backspace -> backspace_number(number)
  }
}

fn get_possible_numbers_for_button(
  possible_numbers: set.Set(Int),
  button: Button,
) -> Result(set.Set(Int), Nil) {
  possible_numbers
  |> set.fold(Ok(possible_numbers), fn(numbers_result, number) {
    use numbers <- result.try(numbers_result)
    use new_number <- result.try(process_button(number, button))
    Ok(set.insert(numbers, new_number))
  })
}

fn get_possible_numbers_for_buttons(
  current_possible_numbers: set.Set(Int),
  buttons: List(Button),
) -> Result(set.Set(Int), Nil) {
  buttons
  |> list.fold(
    Ok(current_possible_numbers),
    fn(possible_numbers_result, button) {
      use possible_numbers <- result.try(possible_numbers_result)
      use new_numbers <- result.try(get_possible_numbers_for_button(
        current_possible_numbers,
        button,
      ))
      Ok(set.union(possible_numbers, new_numbers))
    },
  )
}

pub fn part1(content: String) -> Result(String, Nil) {
  // Parse input to get buttons
  use buttons <- result.try(get_buttons(content))

  let initial_numbers = set.from_list([0])
  use all_possible_numbers <- result.try(
    int.range(4, 1, [], list.prepend)
    |> list.fold(Ok(initial_numbers), fn(possible_numbers, _) {
      use nums <- result.try(possible_numbers)
      use possible_numbers <- result.try(get_possible_numbers_for_buttons(
        nums,
        buttons,
      ))

      Ok(set.union(possible_numbers, nums))
    }),
  )

  let sum = set.fold(all_possible_numbers, 0, fn(sum, entry) { sum + entry })

  Ok(int.to_string(sum))
}
// pub fn part2(content: String) -> Result(String, Nil) {
//   // Parse input to get buttons
//   use buttons <- result.try(get_buttons(content))

//   let initial_numbers = set.from_list([0])
//   use all_possible_numbers <- result.try(
//     int.range(40, 1, [], list.prepend)
//     |> list.fold(Ok(initial_numbers), fn(possible_numbers, _) {
//       use nums <- result.try(possible_numbers)
//       use possible_numbers <- result.try(get_possible_numbers_for_buttons(
//         nums,
//         buttons,
//       ))

//       Ok(set.union(possible_numbers, nums))
//     }),
//   )

//   let sum = set.fold(all_possible_numbers, 0, fn(sum, entry) { sum + entry })

//   Ok(int.to_string(sum))
// }
