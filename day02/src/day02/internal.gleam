import gleam/int
import gleam/list
import gleam/order
import gleam/string

fn get_waypoint_index(waypoint: String) -> Int {
  case waypoint {
    "r" -> 0
    "o" -> 1
    "y" -> 2
    "g" -> 3
    "b" -> 4
    "v" -> 5
    _ -> -1
  }
}

fn get_waypoint_distance(current_index: Int, next_index: Int) -> Int {
  case next_index {
    i if i == current_index -> 6
    i if i < current_index -> 6 - current_index + next_index
    i if i > current_index -> next_index - current_index
    _ -> 0
  }
}

pub fn process_file(content: String) -> Result(String, Nil) {
  let program = string.split(content, "")

  let starting_index = 0

  let #(distance_traveled, _) =
    list.fold(program, #(0, starting_index), fn(cursor, next_waypoint) -> #(
      Int,
      Int,
    ) {
      let current_index = cursor.1
      let total_distance = cursor.0

      let next_waypoint_index = get_waypoint_index(next_waypoint)
      let additional_distance =
        get_waypoint_distance(current_index, next_waypoint_index)

      #(total_distance + additional_distance, next_waypoint_index)
    })

  Ok(int.to_string(distance_traveled))
}

fn rearrange_program(program: String) -> String {
  // First look for all Rs, then all Vs, then all Bs, then all Gs, then all Ys, and finally all Os
  string.split(program, "")
  |> list.sort(fn(a: String, b: String) {
    let a_index = get_waypoint_index(a)
    let b_index = get_waypoint_index(b)
    case a_index, b_index {
      0, _ -> order.Lt
      _, 0 -> order.Gt
      _, _ -> int.compare(b_index, a_index)
    }
  })
  |> string.join("")
}

pub fn part2(content: String) -> Result(String, Nil) {
  process_file(rearrange_program(content))
}
