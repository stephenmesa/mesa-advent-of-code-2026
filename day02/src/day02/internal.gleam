import gleam/int
import gleam/list
import gleam/result
import gleam/string

type Waypoint {
  Red
  Orange
  Yellow
  Green
  Blue
  Violet
}

fn get_waypoint(character: String) -> Result(Waypoint, Nil) {
  case character {
    "r" -> Ok(Red)
    "o" -> Ok(Orange)
    "y" -> Ok(Yellow)
    "g" -> Ok(Green)
    "b" -> Ok(Blue)
    "v" -> Ok(Violet)
    _ -> Error(Nil)
  }
}

fn get_waypoint_character(waypoint: Waypoint) -> String {
  case waypoint {
    Red -> "r"
    Orange -> "o"
    Yellow -> "y"
    Green -> "g"
    Blue -> "b"
    Violet -> "v"
  }
}

fn get_waypoint_index(waypoint: Waypoint) -> Int {
  case waypoint {
    Red -> 0
    Orange -> 1
    Yellow -> 2
    Green -> 3
    Blue -> 4
    Violet -> 5
  }
}

fn get_waypoint_distance(
  current_waypoint: Waypoint,
  next_waypoint: Waypoint,
) -> Int {
  let current_index = get_waypoint_index(current_waypoint)
  let next_index = get_waypoint_index(next_waypoint)

  case next_index {
    i if i == current_index -> 6
    i if i < current_index -> 6 - current_index + next_index
    i -> i - current_index
  }
}

pub fn process_file(content: String) -> Result(String, Nil) {
  use program <- result.try(list.try_map(
    string.split(content, ""),
    get_waypoint,
  ))

  let #(distance_traveled, _) =
    list.fold(program, #(0, Red), fn(state, next_waypoint) {
      let total_distance = state.0
      let current_waypoint = state.1

      let additional_distance =
        get_waypoint_distance(current_waypoint, next_waypoint)

      #(total_distance + additional_distance, next_waypoint)
    })

  Ok(int.to_string(distance_traveled))
}

fn get_rearranging_waypoint_rank(waypoint: Waypoint) -> Int {
  case waypoint {
    Red -> 0
    Violet -> 1
    Blue -> 2
    Green -> 3
    Yellow -> 4
    Orange -> 5
  }
}

fn rearrange_program(program: String) -> Result(String, Nil) {
  use waypoints <- result.try(list.try_map(
    string.split(program, ""),
    get_waypoint,
  ))

  // First look for all Rs, then all Vs, then all Bs, then all Gs, then all Ys, and finally all Os

  let rearranged =
    waypoints
    |> list.sort(fn(a: Waypoint, b: Waypoint) {
      int.compare(
        get_rearranging_waypoint_rank(a),
        get_rearranging_waypoint_rank(b),
      )
    })
    |> list.map(get_waypoint_character)
    |> string.join("")

  Ok(rearranged)
}

pub fn part2(content: String) -> Result(String, Nil) {
  rearrange_program(content)
  |> result.try(process_file)
}
