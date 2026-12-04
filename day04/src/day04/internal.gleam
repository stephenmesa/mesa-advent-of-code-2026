import gleam/int
import gleam/list
import gleam/string

fn is_not_empty(content: String) {
  content != ""
}

pub fn chunk_string(input: String, size: Int) -> List(String) {
  input
  |> string.to_graphemes
  |> list.sized_chunk(into: size)
  |> list.map(string.concat)
}

fn is_valid_split_length(barcode: String, split_index: Int) -> Bool {
  let instruction = string.slice(barcode, 0, split_index)
  let chunks = chunk_string(barcode, split_index)
  let final_instruction =
    list.fold(chunks, instruction, fn(instruction, chunk) {
      let instruction_characters = string.split(instruction, "")
      list.index_map(instruction_characters, fn(instruction_character, index) {
        let character_to_match = string.slice(chunk, index, 1)
        case character_to_match {
          // If there's no character to match against, all good!
          c if c == "" -> instruction_character
          // If it's the same letter, we match- all good!
          c if c == instruction_character -> instruction_character
          // If it's a ? then anything can work- all good!
          c if c == "?" -> instruction_character
          c -> {
            case instruction_character {
              // If it's not matching, and it's a question mark, update it to match the correct character
              "?" -> c
              // Otherwise, it's incompatible with the chunk, and we set a sentinel value
              // Note: we should be using Results here properly to indicate an Error(Nil), but that's a future opportunity
              _ -> "x"
            }
          }
        }
      })
      |> string.join("")
    })
  !string.contains(final_instruction, "x")
}

pub fn get_shortest_instructions_length(barcode: String) -> Int {
  let possible_instruction_lengths =
    int.range(from: string.length(barcode), to: 0, with: [], run: list.prepend)
  list.fold_until(
    possible_instruction_lengths,
    string.length(barcode),
    fn(shortest_length, split_index) {
      let is_valid = is_valid_split_length(barcode, split_index)
      // echo "is valid: " <> bool.to_string(is_valid)
      case is_valid {
        // case is_valid_split_length(barcode, split_index) {
        True -> list.Stop(split_index)
        False -> list.Continue(shortest_length)
      }
    },
  )
}

pub fn process_file(content: String) -> Result(String, Nil) {
  let barcodes =
    content
    |> string.split("\n")
    |> list.map(string.trim)
    |> list.filter(is_not_empty)

  Ok(int.to_string(
    barcodes
    |> list.fold(0, fn(total_instruction_count, barcode) {
      total_instruction_count + get_shortest_instructions_length(barcode)
    }),
  ))
}

pub fn part2(content: String) -> Result(String, Nil) {
  let barcode =
    content
    |> string.split("\n")
    |> list.map(string.trim)
    |> list.filter(is_not_empty)
    |> string.join("")

  Ok(int.to_string(get_shortest_instructions_length(barcode)))
}
