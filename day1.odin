package day_one

import "core:fmt"
import "core:os"
import "core:strings"
import "core:strconv"

test_data :: "./Imports/Day_1_Sample.txt"
real_data :: "./Imports/Day_1_Real.txt"

main :: proc() {
	data, ok := os.read_entire_file_from_path(real_data, context.allocator)
	if ok != nil {
		fmt.println("Failed to import data.")
		return
	}
	defer delete(data) 
	text := string(data)
	sample_array := strings.split_lines(text)
	part_1(sample_array)
}

push_min :: proc(min_heap: ^[3]string, key: string, value: int, id_map: ^map[string]int) {
	min_heap[0] = min_heap[2]
	min_heap[2] = key
	
	min_heap[2], min_heap[0] = min_heap[0], min_heap[2]
	for key, index in min_heap {
		if index < len(min_heap) - 1 {
			current_count := id_map[key]
			next_count := id_map[min_heap[index+1]]

			if next_count < current_count {
				min_heap[index], min_heap[index+1] = min_heap[index+1], min_heap[index]
			}
		}

	}
	
}

push_max :: proc(max_heap: ^[3]string, key: string, value: int, id_map: ^map[string]int) {
	max_heap[0] = max_heap[2]
	max_heap[2] = key
	max_heap[2], max_heap[0] = max_heap[0], max_heap[2]
	for key, index in max_heap {
		if index < len(max_heap) - 1 {
			current_count := id_map[key]
			next_key := max_heap[index + 1]
			ok := next_key in id_map
			next_count := 0
			if ok {
				next_count = id_map[max_heap[index+1]]
			}

			if next_count > current_count || next_count == 0{
				max_heap[index], max_heap[index+1] = max_heap[index+1], max_heap[index]
			}
		}

	}
	
}

part_1 :: proc(input: []string) {
	id_map := make(map[string]int)
	defer delete(id_map)

	for key in input {
		ok := key in id_map
		if ok {
			id_map[key] += 1
		} else {
			id_map[key] = 1
		}
	}
	min_heap := [3]string{}
	max_heap := [3]string{}

	index := 0
	for key, value in id_map {
		if index < 3 {
			push_min(&min_heap, key, value, &id_map)
			push_max(&max_heap, key, value, &id_map)
			index += 1
			if index == 3 {
			}
		} else {
			if value > id_map[min_heap[0]] {
				push_min(&min_heap, key, value, &id_map)
			}
			if value < id_map[max_heap[0]] {
				push_max(&max_heap, key, value, &id_map)
			}
		}
	}
	part_1_answer := 1
	for str_value in min_heap {
		num, _ := strconv.parse_int(str_value)
		part_1_answer *= num
	}

	part_2_answer := 1
	for str_value in max_heap {
		num, _ := strconv.parse_int(str_value)
		part_2_answer *= num
	}
	fmt.println("Part 1: ", part_1_answer, "\nPart 2: ", part_2_answer)
}
