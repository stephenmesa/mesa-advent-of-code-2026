import gleam/dict
import gleam/int
import gleam/list
import gleam/option
import gleam/regexp
import gleam/result
import gleam/set
import gleam/string

type Instruction {
  Instruction(id: Int, connected_ids: List(Int))
}

fn parse_instruction(instruction: String) -> Result(Instruction, Nil) {
  let assert Ok(instruction_pattern) = regexp.from_string("^(\\d+)-([\\d,]+)")
  let matches = regexp.scan(instruction_pattern, instruction)
  case matches {
    [
      regexp.Match(
        submatches: [
          option.Some(id_string),
          option.Some(connected_ids_string),
          ..
        ],
        ..,
      ),
      ..
    ] -> {
      use id <- result.try(int.parse(id_string))
      let connected_id_strings = string.split(connected_ids_string, ",")
      use connected_ids <- result.try(list.try_map(
        connected_id_strings,
        int.parse,
      ))
      Ok(Instruction(id, connected_ids))
    }
    _ -> Error(Nil)
  }
}

fn process_instruction(
  instruction_string: String,
  lights: dict.Dict(Int, set.Set(Int)),
) -> Result(dict.Dict(Int, set.Set(Int)), Nil) {
  use instruction <- result.try(parse_instruction(instruction_string))

  let full_board =
    list.fold(instruction.connected_ids, lights, fn(local_lights, connected_id) {
      let updated_dict =
        dict.upsert(local_lights, instruction.id, fn(x) {
          case x {
            option.Some(id_set) -> {
              set.insert(id_set, connected_id)
            }
            option.None -> {
              set.from_list([connected_id])
            }
          }
        })
      dict.upsert(updated_dict, connected_id, fn(x) {
        case x {
          option.Some(id_set) -> {
            set.insert(id_set, instruction.id)
          }
          option.None -> {
            set.from_list([instruction.id])
          }
        }
      })
    })

  Ok(full_board)
}

fn get_next_numbers(
  numbers: dict.Dict(Int, set.Set(Int)),
  numbers_to_check: List(Int),
) -> Result(set.Set(Int), Nil) {
  list.fold(numbers_to_check, Ok(set.new()), fn(acc, num) {
    use acc_safe <- result.try(acc)
    case dict.get(numbers, num) {
      Ok(number_connections) -> Ok(set.union(acc_safe, number_connections))
      Error(_) -> Error(Nil)
    }
  })
}

fn get_all_distances(
  numbers: dict.Dict(Int, set.Set(Int)),
  current_depth: Int,
  depths: dict.Dict(Int, set.Set(Int)),
  seen_numbers: set.Set(Int),
) -> Result(dict.Dict(Int, set.Set(Int)), Nil) {
  // If current_depth is 0, then only check the starting number
  // otherwise check all of the numbers for the current depth

  use numbers_to_check <- result.try(dict.get(depths, current_depth))

  let connected_numbers =
    get_next_numbers(numbers, set.to_list(numbers_to_check))

  use connected_numbers_safe <- result.try(connected_numbers)

  let new_connected_numbers =
    set.filter(connected_numbers_safe, fn(connected_num) {
      !set.contains(seen_numbers, connected_num)
    })

  let new_depths = dict.insert(depths, current_depth + 1, new_connected_numbers)
  let new_seen_numbers =
    set.fold(new_connected_numbers, seen_numbers, set.insert)

  case set.size(new_connected_numbers) {
    0 -> Ok(new_depths)
    _ ->
      get_all_distances(
        numbers,
        current_depth + 1,
        new_depths,
        new_seen_numbers,
      )
  }
}

fn calculate_farthest_distance(
  numbers: dict.Dict(Int, set.Set(Int)),
  number: Int,
) -> Result(Int, Nil) {
  let initial_set = set.new() |> set.insert(number)
  let initial_depths = dict.new() |> dict.insert(0, initial_set)
  use all_distances <- result.try(get_all_distances(
    numbers,
    0,
    initial_depths,
    set.new(),
  ))

  dict.keys(all_distances) |> list.sort(int.compare) |> list.last()
}

pub fn part1(content: String) -> Result(String, Nil) {
  use parsed_lights <- result.try(
    string.split(content, "\n")
    |> list.fold(Ok(dict.new()), fn(lights, instruction) {
      use safe_lights <- result.try(lights)
      use new_numbers <- result.try(process_instruction(
        instruction,
        safe_lights,
      ))

      // Ok(dict.merge(new_numbers, safe_lights))
      Ok(new_numbers)
    }),
  )

  // Calculate farthest distances for each number, and use the smallest one
  let farthest_lengths =
    list.try_map(dict.keys(parsed_lights), fn(i) {
      use farthest_distance <- result.try(calculate_farthest_distance(
        parsed_lights,
        i,
      ))
      Ok(#(i, farthest_distance))
    })

  use farthest_lengths_safe <- result.try(farthest_lengths)

  use farthest <- result.try(
    farthest_lengths_safe
    |> list.sort(fn(a, b) { int.compare(a.1, b.1) })
    |> list.first(),
  )

  // Ok(int.to_string(get_number_with_most_connections(parsed_lights)))
  Ok(int.to_string(farthest.0))
}
// pub fn part2(content: String) -> Result(String, Nil) {
//   todo
// }
