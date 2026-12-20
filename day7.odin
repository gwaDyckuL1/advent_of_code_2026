package main

import "core:fmt"
import "core:os"
import "core:strings"
import "core:strconv"

USE_TEST :: false
TEST_DATA :: "./Imports/day_7_test.txt"
REAL_DATA :: "./Imports/day_7_real.txt"

main :: proc() {
	input := TEST_DATA if USE_TEST else REAL_DATA
	data, error := os.read_entire_file_from_path(input, context.allocator)
	if error != nil {
		fmt.println("There was a problem importing file: ", error)
		return
	}

	stringy := strings.trim_space(string(data))
	stringy_array := strings.split_lines(stringy)

	part1(stringy_array)
}

part1 :: proc(stringy_array: []string) {
	
	coord_map := make(map[string][2]int)
	defer delete(coord_map)

	skip_count := 0
	for  {
		if "SHOVEL" in coord_map {
			break
		}
		start_map_length := len(coord_map)
		for line in stringy_array {
			line_array := strings.split(line," ")
			curr_loc := line_array[0]
			if curr_loc in coord_map {
				continue
			}
			if line_array[2] == "at" {
				coords := strings.split(line_array[3], ",")
				x,_ := strconv.parse_int(coords[0])
				y,_ := strconv.parse_int(coords[1])
				coord_map[curr_loc] = [2]int{x, y}
			} else if line_array[2] == "between" {
				top_loc := line_array[3]
				bottom_loc := line_array[5]
				if top_loc not_in coord_map || bottom_loc not_in coord_map {
					continue
				}
				top_coords := coord_map[top_loc]
				bottom_coords := coord_map[bottom_loc]
				new_x := (top_coords[0] + bottom_coords[0]) / 2
				new_y := (top_coords[1] + bottom_coords[1]) / 2
				coord_map[curr_loc] = [2]int{new_x, new_y}
			} else {
				chord_change := strings.split(line_array[2], ",")
				known_loc := line_array[4]
				known_coords, ok := coord_map[known_loc]
				if !ok {
					continue
				}
				known_x := known_coords[0]
				known_y := known_coords[1]
				change_x, _ := strconv.parse_int(chord_change[0])
				change_y, err := strconv.parse_int(chord_change[1])
				if !err  {
					fmt.println("problem with sign in number: ", err)
				}
				coord_map[curr_loc] = [2]int{known_x + change_x, known_y + change_y}
			}
		}
		end_map_length := len(coord_map)
		fmt.println(end_map_length)
		if end_map_length == start_map_length {
			fmt.println("No progress made, in loop")
			return
		}
	}
	fmt.println(coord_map["SHOVEL"])
}
