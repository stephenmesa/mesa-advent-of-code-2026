import gleam/dict
import gleam/int
import gleam/list
import gleam/order
import gleam/result
import gleam/string

// WARNING: This code is VERY GROSS. But it works LOL

fn is_tree(cell: String) -> Bool {
  case cell {
    "#" -> True
    _ -> False
  }
}

pub fn process_file(content: String) -> Result(String, Nil) {
  let parsed_rows = get_parsed_rows(content)
  let tree_coords = get_tree_coords(parsed_rows)
  let height = list.length(parsed_rows)

  let total_count =
    dict.fold(tree_coords, 0, fn(square_count, k, _) {
      let #(row_index, col_index) = k

      int.range(
        from: int.min(height - row_index, height - col_index),
        to: 0,
        with: [],
        run: list.prepend,
      )
      |> list.fold(0, fn(count, i) {
        case dict.has_key(tree_coords, #(row_index + i, col_index + i)) {
          True -> {
            case
              dict.has_key(tree_coords, #(row_index, col_index + i))
              && dict.has_key(tree_coords, #(row_index + i, col_index))
            {
              True -> count + 1
              False -> count
            }
          }
          False -> count
        }
      })
      |> int.add(square_count)
    })

  Ok(int.to_string(total_count))
}

fn get_tree_coords(rows: List(List(String))) -> dict.Dict(#(Int, Int), Bool) {
  // Generate dict of tree coordinates
  list.index_fold(rows, dict.new(), fn(all_trees, row, row_index) {
    dict.merge(
      all_trees,
      list.index_fold(row, dict.new(), fn(row_trees, cell, col_index) {
        case is_tree(cell) {
          // Insert the tree with its coordinates
          True ->
            dict.insert(
              into: row_trees,
              for: #(row_index, col_index),
              insert: True,
            )
          // No tree found, move on
          _ -> row_trees
        }
      }),
    )
  })
}

fn get_parsed_rows(input: String) -> List(List(String)) {
  string.split(input, "\n")
  |> list.map(fn(row) { string.split(row, "") })
}

pub fn get_possible_next_clockwise_corners(
  height: Int,
  col_index: Int,
  row_index: Int,
) -> List(#(Int, Int)) {
  // Grab all coordinates to the right on the same row

  // The possible range to look at is:
  // Nothing higher in row index than the coordinate
  // Nothing lower than row index + half the height, rounded down

  // Look at rows from row_index to row_index + floor(height / 2)

  // for each row, look at columns from 
  // Left-most is col_index + (current_row_index - row_index)
  // max distance is (height - row_index - 1)
  // to right-most is col_index + max distance - current_row_index - row_index

  let half_height = result.unwrap(int.floor_divide(height, 2), 0)
  let max_distance = height - row_index - 1

  int.range(
    from: row_index + half_height,
    to: row_index - 1,
    with: [],
    run: list.prepend,
  )
  |> list.fold([], fn(possible_coordinates, current_row_index) {
    let left = col_index + current_row_index - row_index - 1
    let right =
      int.min(
        col_index + max_distance - current_row_index - row_index,
        height - 1,
      )

    int.range(from: right, to: left, with: [], run: list.prepend)
    |> list.fold([], fn(possible_row_coordinates, current_col_index) {
      case current_col_index, current_row_index {
        // Don't include the coordinate being asked about
        c, r if c == col_index && r == row_index -> possible_row_coordinates
        _, _ ->
          list.append(possible_row_coordinates, [
            #(current_row_index, current_col_index),
          ])
      }
    })
    |> list.append(possible_coordinates)
  })
}

fn get_possible_next_coords(
  coords: dict.Dict(#(Int, Int), Bool),
  row_index: Int,
  col_index: Int,
) -> List(#(Int, Int)) {
  dict.fold(coords, [], fn(possible_next_coords, k, _) {
    let #(next_row_index, next_col_index) = k
    case next_row_index, next_col_index {
      // Ignore the main coord
      r, c if r == row_index && c == col_index -> possible_next_coords
      // Ignore any coords to the left or above the main coord
      r, c if r < row_index || c < col_index -> possible_next_coords
      // Otherwise add the coords to the list
      r, c -> [#(r, c), ..possible_next_coords]
    }
  })
}

fn get_square(
  coords: dict.Dict(#(Int, Int), Bool),
  height: Int,
  coord1: #(Int, Int),
  coord2: #(Int, Int),
) -> Result(List(#(Int, Int)), Nil) {
  // Calculate vector between main coord and this coord
  let vector_x = coord2.1 - coord1.1
  let vector_y = coord2.0 - coord1.0

  let lower_left_coord = #(coord1.0 + vector_x, coord1.1 + vector_y * -1)
  let lower_right_coord = #(coord2.0 + vector_x, coord2.1 + vector_y * -1)

  // Make sure lower left and lower right coords aren't above the first coord or right of the second coord
  // and that the coords aren't completely off the grid
  case lower_left_coord, lower_right_coord {
    l, r
      if l.0 > height
      || l.1 > height
      || r.0 > height
      || r.1 > height
      || l.0 < coord1.0
      || r.0 < coord1.0
      || l.1 > coord2.1
      || r.1 > coord2.1
    -> Error(Nil)
    _, _ -> {
      // Check for lower left coord by swapping vector x/y and times x by -1, and starting from first coord
      // Check for lower right coord by using same vector as above but starting from second coord
      case
        dict.has_key(coords, lower_left_coord)
        && dict.has_key(coords, lower_right_coord)
      {
        True -> Ok([coord1, coord2, lower_right_coord, lower_left_coord])
        False -> Error(Nil)
      }
    }
  }
}

fn format_square(square: List(#(Int, Int))) -> List(#(Int, Int)) {
  list.sort(square, fn(a, b) {
    int.compare(a.0, b.0)
    |> order.break_tie(int.compare(a.1, b.1))
  })
}

fn check_for_duplicate_square(
  squares: List(List(#(Int, Int))),
  square: List(#(Int, Int)),
) -> Bool {
  list.contains(squares, square)
}

pub fn part2(content: String) -> Result(String, Nil) {
  // Get all coordinates

  // Parse the board
  let parsed_rows = get_parsed_rows(content)

  // Get all tree coordinates
  let tree_coords = get_tree_coords(parsed_rows)
  let height = list.length(parsed_rows)

  // Loop through each coordinate
  let squares =
    dict.fold(tree_coords, [], fn(squares, k, _) {
      let #(row_index, col_index) = k
      // Assume top-left-most corner
      // Filter list of other coordinates by only ones not-left and not-above
      let possible_next_coords =
        get_possible_next_coords(tree_coords, row_index, col_index)

      // Loop through each of those coordinates
      let squares_for_this_one =
        list.fold(possible_next_coords, [], fn(inner_squares, next_coord) {
          case get_square(tree_coords, height, k, next_coord) {
            Ok(square_found) -> {
              let formatted_square = format_square(square_found)
              case
                check_for_duplicate_square(
                  list.append(inner_squares, squares),
                  formatted_square,
                )
              {
                True -> inner_squares
                False ->
                  list.append(inner_squares, [format_square(formatted_square)])
              }
            }
            _ -> inner_squares
          }
        })
      list.append(squares, squares_for_this_one)
    })

  Ok(int.to_string(list.length(squares)))
}
