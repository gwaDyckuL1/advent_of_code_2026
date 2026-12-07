package main

import "core:fmt"
import "core:os"
import "core:strings"
import "core:strconv"

USING_TEST :: true
TEST :: "./Imports/day_6_test.txt"
REAL :: "./Imports/day_6_real.txt"

Pole_Data :: struct {
	neighbors: [dynamic]string,
	x: int,
	y: int,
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
	fmt.println(part1(map_of_connectors))
	num_of_poles: int
	for each in map_of_connectors {
		num_of_poles += 1
	}
	fmt.printf("Total number of poles: %v\n", num_of_poles)
	fmt.println("Map of Connectors: ", map_of_connectors)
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
		visited[current_pole] = true
		append(&grid_edge, current_pole)
		step_count += 1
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
