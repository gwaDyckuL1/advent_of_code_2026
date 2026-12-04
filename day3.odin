package main

import "core:fmt"
import "core:os"
import "core:strings"

main :: proc() {

	sample :: "./Imports/Day_3_Sample.txt"
	real :: "./Imports/Day_3_Real.txt"
	
	data, ok := os.read_entire_file_from_path(real, context.allocator)
	if ok != nil {
		fmt.println("Failed to import data.")
		return
	}
	defer delete(data) 
	text := string(data)

	trimmed := strings.trim_space(text)
	puzzle_board := strings.split_lines(trimmed)
	defer delete(puzzle_board)

	fmt.println(part1(puzzle_board))
	fmt.println(part2(puzzle_board))
}

part1 :: proc(board: []string) -> int {
	square_count: int
	
	for y := 0; y < len(board); y += 1 {
		for x := 0; x <len(board[0]); x += 1 {
			// fmt.printf("Value: %v, Y: %v, X: %x\n", board[y][x], y, x)
			if board[y][x] != '#' {
				continue
			}
			check_y, check_x := y+1, x+1
			for check_y < len(board) && check_x < len(board[0]) {
				// fmt.printf("Y: %v, X: %v, Check_Y: %v, Check_X: %v\n", y, x, check_y, check_x)
				if board[check_y][x] == '#' &&
				 board[y][check_x] == '#' &&
				 board[check_y][check_x] == '#'{
					square_count += 1
					// fmt.println("Found square at: ", y, x, check_y, check_x)
				}
				check_y += 1
				check_x += 1
			}
		}
	}
	return square_count
}

part2 :: proc(board: []string) -> int {
	square_count := 0
	width := len(board[0])
	locations_map := make([]int, len(board) * width)
	locations := [dynamic][2]int{}
	// fmt.println("Board: ", board, "Size of Board: ", len(board) * width)

	for y := 0; y < len(board); y += 1 {
		for x := 0; x < len(board[0]); x += 1 {
			if board[y][x] != '#' { continue }

			location := y * width + x
			locations_map[location] = 1
			append(&locations, [2]int{y,x})
		}
	}
	// fmt.println("Locations Map: ", locations_map)
	// fmt.println("Locations: ", locations)

	for curr_cord, index in locations {
		for i := index + 1; i < len(locations); i += 1 {
			curr_y := curr_cord[0]
			curr_x := curr_cord[1]
			next_y := locations[i][0]
			next_x := locations[i][1]
			difference_y := next_y - curr_y
			difference_x := next_x - curr_x

			from_curr_y := curr_y - difference_x
			from_curr_x := curr_x + difference_y
			from_next_y := next_y - difference_x
			from_next_x := next_x + difference_y

			if from_curr_y < 0 || from_curr_y >= width ||
			from_curr_x < 0|| from_curr_x >= width ||
			from_next_y < 0 || from_next_y >= width ||
			from_next_x < 0 || from_next_x >= width {
				continue
			}

			from_curr := from_curr_y * width + from_curr_x
			from_next := from_next_y * width + from_next_x

			if locations_map[from_curr] == 1 &&
			 locations_map[from_next] == 1 {
			   	square_count += 1
			 //   	fmt.printf("Found square: ")
			 //   	fmt.printf("X Difference: %v ", difference_x)
			 //   	fmt.printf("Y Difference: %v ", difference_y)
				// fmt.printf("Current: %v,%v, Next: %v,%v, From_curr: %v,%v, From_next: %v,%v\n",curr_y, curr_x, next_y, next_x, from_curr_y, from_curr_x, from_next_y, from_next_x)
				// fmt.printf("locations map index: from_curr %v, from_next %v\n", from_curr, from_next)
			   }
			// fmt.printf("Current: %v,%v, Next: %v,%v, From_curr: %v,%v, From_next: %v,%v\n",curr_y, curr_x, next_y, next_x, from_curr_y, from_curr_x, from_next_y, from_next_x)
		}
	}
	return square_count / 2
}
