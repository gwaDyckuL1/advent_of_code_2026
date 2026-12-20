package main

import "core:fmt"
import "core:os"
import "core:strings"
import "core:strconv"
import "core:math"

USING_TEST :: false
TEST :: "./Imports/day_6_test.txt"
REAL :: "./Imports/day_6_real.txt"

Pole_Data :: struct {
	neighbors: [dynamic]string,
	x: int,
	y: int,
	target_x: int,
	target_y: int,
}

main :: proc() {
	input := TEST if USING_TEST else REAL
	data, error := os.read_entire_file_from_path(input, context.allocator)	
	if error != nil {
		fmt.println("Failed to import data.", error)
		return
	}
	text := string(data)
	clean := strings.trim_space(text)
	text_to_lines := strings.split_lines(clean)

	map_of_connectors := make(map[string]Pole_Data)
	defer delete(map_of_connectors)
	for line in text_to_lines {
		dash_index := find_dash(line)
		key := line[:dash_index]
		connections := strings.split(line[dash_index + 1:], ",")
		pole := map_of_connectors[key]
		ok := key in map_of_connectors
		if !ok {
			append(&pole.neighbors, ..connections[:])
		} else {
			for connection in connections {
				if !neighbor_found(pole.neighbors, connection) {
					append(&pole.neighbors, connection)
				}
			}		
		}
		map_of_connectors[key] = pole
		add_key_to_child_map(key, &map_of_connectors)
	}
	// fmt.println(part1(map_of_connectors))
	fmt.println(part2(map_of_connectors))
}

part2 :: proc(map_of_connectors: map[string]Pole_Data) -> [2]int {
	answer := [2]int{}

	starting_pole_number: string
	for key, value in map_of_connectors {
		if len(value.neighbors) == 2 {
			starting_pole_number = key
			break
		}
	}

	num_of_poles := len(map_of_connectors)
	sides_count := math.sqrt(f64(num_of_poles))
	// fmt.println("Side count: ", sides_count)
	grid := make([][]string, int(sides_count))
	for i in 0..< int(sides_count) {
		grid[i] = make([]string, int(sides_count))
	}

	current_pole_number := starting_pole_number
	visited := make(map[string]bool)

	for y in 0..< int(sides_count) {
		for x in 0..< int(sides_count) {
			grid[y][x] = current_pole_number
			visited[current_pole_number] = true

			next_pole_number: string

			if x == len(grid) - 1{
				first_of_line_pole_num := grid[y][0]
				first_pole := map_of_connectors[first_of_line_pole_num]
				for neighbor in first_pole.neighbors {
					if !visited[neighbor] {
						next_pole_number = neighbor
						break
					}
				}
			} else if y == 0 {
				for neighbor in map_of_connectors[current_pole_number].neighbors {
					next_neighbor := map_of_connectors[neighbor]
					if len(next_neighbor.neighbors) == 4 || visited[neighbor] { continue }
					next_pole_number = neighbor
				}
			} else {
				pole_above_num := grid[y-1][x + 1]
				pole_above := &map_of_connectors[pole_above_num]
				for neighbor in pole_above.neighbors{
					if visited[neighbor] { continue }
					next_pole_number = neighbor
				}
			}
			current_pole_number = next_pole_number
		}
	}

	// fmt.println("grid: ", grid)
	// fmt.println("map: ", map_of_connectors)

	// for line in grid {
	// 	fmt.println(line)
	// }

	for y in 0..< int(sides_count) {
		for x in 0..< int(sides_count) {
			pole_num := grid[y][x]
			pole := &map_of_connectors[pole_num]
			switch grid[y][x] {
				case "1":
					pole.x=x
					pole.y=y
				case "2":
					pole.x=x
					pole.y=y
				case "3":
					pole.x=x
					pole.y=y
				case "2026":
					pole.x=x
					pole.y=y
			}
			// fmt.println(pole)
		}
	}

	pole1 := map_of_connectors["1"]
	pole1.target_x = 30
	pole1.target_y = 47
	pole2 := map_of_connectors["2"]
	pole2.target_x = 59
	pole2.target_y = 29
	pole3 := map_of_connectors["3"]
	pole3.target_x = 35
	pole3.target_y = 56
	pole7 := map_of_connectors["2026"]

	vect12_x := pole2.x - pole1.x
	vect12_y := pole2.y - pole1.y
	vect13_x := pole3.x - pole1.x
	vect13_y := pole3.y - pole1.y

	target_dx12 := pole2.target_x - pole1.target_x 
	target_dy12 := pole2.target_y - pole1.target_y 
	target_dx13 := pole3.target_x - pole1.target_x 
	target_dy13 := pole3.target_y - pole1.target_y 

	chosen_rotation: int
	for rotation in 1..=8 {
		cor12_x, cor12_y := grid_rotation(vect12_x, vect12_y, rotation)
		cor13_x, cor13_y := grid_rotation(vect13_x, vect13_y, rotation)

		if cor12_x == target_dx12 && cor12_y == target_dy12 && cor13_x == target_dx13 && cor13_y == target_dy13 {
			chosen_rotation = rotation
			break
		}
	}
	fmt.println("rotation: ", chosen_rotation)
	vect17_x := pole7.x - pole1.x
	vect17_y := pole7.y - pole1.y
	correct_x, correct_y := grid_rotation(vect17_x, vect17_y, chosen_rotation)

	answer[1] = pole1.target_x + correct_x
	answer[0] = pole1.target_y + correct_y
	
	return answer
}

grid_rotation :: proc(x, y, rotation: int) -> (cx, cy: int) {
	switch rotation {
		case 1: return x,y
		case 2: return x,-y
		case 3: return -x, y
		case 4: return -x,-y
		case 5: return y, x
		case 6: return y, -x
		case 7: return -y,x
		case 8: return -y, -x
	}
	return x, y
}

part1 :: proc(map_of_connectors: map[string]Pole_Data) -> string {
	//finding a corner to start in
	current_pole: string
	for key, value in map_of_connectors {
		if len(value.neighbors) == 2 {
			current_pole = key
			break
		}
	}

	//walking the edge to find the other corner and get the length of a side
	grid_edge := [dynamic]string{}
	visited := make(map[string]bool)
	defer delete(visited)
	append(&grid_edge, current_pole)
	visited[current_pole] = true
	step_count := 0
	fmt.printf("Starting at pole %v\n", current_pole)
	for {
		current_neighbors := map_of_connectors[current_pole].neighbors
		for neighbor in current_neighbors {
			its_neighbors := map_of_connectors[neighbor].neighbors
			if len(its_neighbors) == 4 || visited[neighbor] {
				continue			
			}
			current_pole = neighbor
		}
		step_count += 1
		pole := &map_of_connectors[current_pole]
		pole.x = step_count
		visited[current_pole] = true
		append(&grid_edge, current_pole)
		if len(map_of_connectors[current_pole].neighbors) == 2 { break }
	}
	fmt.printf("Other corner pole: %v. It took %v steps\n", current_pole, step_count)
	fmt.printf("The grid edge navigated is: %v", grid_edge)
	fmt.printf("Poles visited: %v\n", visited)

	//walking to the center of the grid
	half_step := step_count / 2
	mid_point_pole := grid_edge[half_step]
	current_pole = mid_point_pole
	last_pole := mid_point_pole
	for half_step != 0 {
		half_step -= 1
		current_neighbors := map_of_connectors[current_pole].neighbors
		for neighbor in current_neighbors {
			if visited[neighbor] { continue }
			visited[neighbor] = true
			last_pole = current_pole
			current_pole = neighbor
		}
		//marking side neighbors
		next_neighbors := map_of_connectors[current_pole].neighbors
		for neighbor in next_neighbors {
			// fmt.printf("Current_pole: %v, next_neighbors: %v, neighbor: %v\n", current_pole, next_neighbors, neighbor)
			// fmt.println("visited: ", visited)
			next_next_neighbor_count := 0
			next_next_neighbor := map_of_connectors[neighbor].neighbors
			for this_neighbor in next_next_neighbor {
				if visited[this_neighbor] {
					next_next_neighbor_count += 1
				}
			}
			if next_next_neighbor_count > 1 {
				visited[neighbor] = true
			}
		}
	}
	
	return current_pole
}

add_key_to_child_map :: proc(key: string, the_map: ^map[string]Pole_Data) {
	children := the_map[key].neighbors
	for child in children {
		pole := the_map[child]
		if neighbor_found(pole.neighbors, key) { continue }
		append(&pole.neighbors, key)
		the_map[child] = pole
	}
}

neighbor_found :: proc(list: [dynamic]string, neighbor:string) -> bool {
	for digit in list {
		if digit == neighbor {
			return true
		}
	}
	return false
}

find_dash :: proc(line: string) -> int {
	for letter, index in line {
		if letter == '-' {
			return index
		}
	}
	return -1
}
