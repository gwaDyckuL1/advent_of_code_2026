package main

import "core:fmt"
import "core:os"
import "core:strings"
import "core:strconv"

USE_TEST :: false
TEST_DATA :: "./Imports/day_7_test.txt"
TEST_DATA2 :: "./Imports/day_7_additonal_test.txt"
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

	// part1(stringy_array)
	part2(stringy_array)
}

part1 :: proc(stringy_array: []string) {
	
	coord_map := make(map[string][2]int)
	defer delete(coord_map)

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

part2 :: proc(stringy_array: []string) {
	Term :: struct {
		name: string,
		coeff: f64,
	}
	Equation :: struct {
		terms: [dynamic]Term,
		rhs: f64,
	}
	x_equations := make([dynamic]Equation)
	y_equations := make([dynamic]Equation)
	
	col_of := make(map[string]int)
	col_idx := 0

	for line in stringy_array {
		line_array := strings.split(line, " ")
		if line_array[2] == "at" {
			coords := strings.split(line_array[3], ",")
			x,_ := strconv.parse_f64(coords[0])
			y,_ := strconv.parse_f64(coords[1])
			term := line_array[0]
			x_term := Term{
				name = term,
				coeff = 1,
			}
			x_terms := make([dynamic]Term)
			append(&x_terms, x_term)
			x_equation := Equation {
				terms = x_terms,
				rhs = x,
			}
			append(&x_equations, x_equation)
			y_term := Term{
				name = term,
				coeff = 1,
			}
			y_terms := make([dynamic]Term)
			append(&y_terms, y_term)
			y_equation := Equation {
				terms = y_terms,
				rhs = y,
			}
			append(&y_equations, y_equation)
			ok := term in col_of
			if !ok {
				col_of[term] = col_idx
				col_idx += 1
			}
		} else
		if line_array[2] == "between" {
			term := line_array[0]
			term1 := Term{
				name = line_array[0],
				coeff = 2,
			}
			term2 := Term{
				name = line_array[3],
				coeff = -1,
			}
			term3 := Term{
				name = line_array[5],
				coeff = -1,
			}
			terms := make([dynamic]Term)
			append(&terms, term1, term2, term3)
			x_equation := Equation {
				terms = terms,
				rhs = 0
			}
			append(&x_equations, x_equation)
			y_equation := Equation {
				terms = terms,
				rhs = 0
			}
			append(&y_equations, y_equation)
			ok := term in col_of
			if !ok {
				col_of[term] = col_idx
				col_idx += 1
			}
			ok = line_array[3] in col_of
			if !ok {
				col_of[line_array[3]] = col_idx
				col_idx += 1
			}
			ok = line_array[5] in col_of
			if !ok {
				col_of[line_array[5]] = col_idx
				col_idx += 1
			}
		} else {
			term := line_array[0]
			term1 := Term{
				name = term,
				coeff = 1,
			}
			term2 := Term{
				name = line_array[4],
				coeff = 1,
			}
			terms := make([dynamic]Term)
			append(&terms, term1, term2)
			coords := strings.split(line_array[2], ",")
			x, _ := strconv.parse_f64(coords[0])
			y, _ := strconv.parse_f64(coords[1])
			x_equation := Equation {
				terms = terms,
				rhs = x
			}
			append(&x_equations, x_equation)
			y_equation := Equation {
				terms = terms,
				rhs = y
			}
			append(&y_equations, y_equation)
			ok := term in col_of
			if !ok {
				col_of[term] = col_idx
				col_idx += 1
			}
			ok = line_array[4] in col_of
			if !ok {
				col_of[line_array[4]] = col_idx
				col_idx += 1
			}
		}
	}
	// fmt.println("X Equations: ", x_equations)
	// fmt.println("Y Equations: ", y_equations)
	// fmt.println("Col Locations: ", col_of)
	// fmt.println("Col Idx num: ", col_idx)

	rows := len(x_equations)
	cols := col_idx
	x_grid := make([][]f64, rows)
	x_b := make([]f64, cols)
	y_grid := make([][]f64, rows)
	y_b := make([]f64, cols)

	for r in 0..< rows {
		x_grid[r] = make([]f64, cols)
		x_b[r] = x_equations[r].rhs
		y_grid[r] = make([]f64, cols)
		y_b[r] = y_equations[r].rhs
		for term in x_equations[r].terms {
			c := col_of[term.name]
			x_grid[r][c] += term.coeff
		}
		for term in y_equations[r].terms {
			c := col_of[term.name]
			y_grid[r][c] += term.coeff
		}
	}
	elimination(&x_grid, &x_b)
	elimination(&y_grid, &y_b)
	x_answers := back_substitute(x_grid, x_b)
	y_answers := back_substitute(y_grid, y_b)

	fmt.println("X_answers: ", x_answers)

	// fmt.println("X Coord for X: ", x_answers[col_of["X"]])
	// fmt.println("Y Coord for X: ", y_answers[col_of["X"]])
}

print_grid :: proc(grid: [][]f64) {
	fmt.println("")
	for line in grid {
		fmt.println(line)
	}
}

back_substitute :: proc(grid: [][]f64, b: []f64) -> []f64 {
	n := len(b)
	answer := make([]f64, n)

	fmt.printf("Answer length: %v, grid width: %v, grid height: %v\n", n, len(grid[0]), len(grid))

	for i := n - 1; i >= 0; i -= 1 {
		sum := b[i]
		for j := i + 1; j < n; j += 1 {
			sum -= grid[i][j] * answer[j]
		}
		if abs(grid[i][i]) > 0 {
			answer[i] = sum / grid[i][i]
		}
	}

	return answer
}

elimination :: proc(grid: ^[][]f64, answer: ^[]f64) {
	rows := len(grid)
	cols := len(grid[0])

	pivot_row := 0
	for col in 0..< cols {
		best := pivot_row
		for row in pivot_row + 1..< rows {
			if abs(grid[row][col]) > grid[best][col] {
				best = row
			}
		}
		if best != pivot_row {
			grid[best], grid[pivot_row] = grid[pivot_row], grid[best]
			answer[best], answer[pivot_row] = answer[pivot_row], answer[best]
		}

		piv := grid[pivot_row][col]
		if piv == 0 { continue }
		for c in col..< cols {
			grid[pivot_row][c] /= piv
		}
		answer[pivot_row] /= piv

		for r in pivot_row + 1..< rows {
			factor := grid[r][col]
			for c in col..< cols {
				grid[r][c] -= factor * grid[pivot_row][c]
			}
			answer[r] -= factor * answer[pivot_row]
		}
		pivot_row += 1
	}
}
