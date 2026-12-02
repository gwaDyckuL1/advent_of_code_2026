package main

import "core:fmt"
import "core:os"
import "core:strings"

main :: proc() {
	test_1 := "roygbv"
	test_2 := "vbgyor"
	test_3 := "vvvvvv"

	color_values := [128]int{
		'r' = 1,
		'o' = 2,
		'y' = 3,
		'g' = 4,
		'b' = 5,
		'v' = 6,
	}	

	// answer := part_1(test_1,color_values)
	// fmt.println(answer)
	// answer2 := part_1(test_2,color_values)
	// fmt.println(answer2)
	// answer3 := part_1(test_3,color_values)
	// fmt.println(answer3)
	//
	
	data, ok := os.read_entire_file_from_path("./Imports/Day_2_Real.txt", context.allocator)
	if ok != nil {
		fmt.println("Failed to import data.")
		return
	}
	defer delete(data) 
	text := string(data)

	// part_1_answer := part_1(text, color_values)
	// fmt.println(part_1_answer)

	p2_test_1 :: "rybryb"
	p2_test_2 :: "groovyyoyo"
	p2_test_3 :: "roygbvroygbvroygbv"
	p2_test_4 :: "vrvbvg"

	// p2_answer1 := part_2(p2_test_1, color_values)
	// fmt.println(p2_answer1)
	// p2_answer2 := part_2(p2_test_2, color_values)
	// fmt.println(p2_answer2)
	// p2_answer3 := part_2(p2_test_3, color_values)
	// fmt.println(p2_answer3)
	// p2_answer4 := part_2(p2_test_4, color_values)
	// fmt.println(p2_answer4)
	//
	part_2_answer := part_2(text, color_values)
	fmt.println(part_2_answer)
}

part_1 :: proc (instructions: string, color_values: [128]int) -> int {
	start := 'r'
	distance := 0
	
	for current_letter, i in instructions {
		current_value := color_values[current_letter]
		last_value: int
			
		if i == 0 {
			last_value = color_values['r']
		} else {
			last_letter := instructions[i-1]
			last_value = color_values[last_letter]
		}
		if last_value >= current_value {
			distance += current_value + 6 - last_value
		} else if last_value < current_value {
			distance += current_value - last_value 
		} 
		// fmt.println("Letter: ", current_letter, "Values: ", current_value, last_value, "distance: ", distance)

	}
	return distance
}

part_2 :: proc(instructions: string, color_values: [128]int) -> int {
	letter_count := [128]int{}
	letters := [6]int{'r','v','b','g','y','o'}
	distance := 0
	fmt.println(instructions)

	for i in 0..<len(instructions) {
		letter_count[instructions[i]] += 1
	}

	last_valid_value := color_values['r']
	start_distance := 0
	for letter, index in letters {
		if index == 0 {
			next_letter := 0
			for next in letters {
				if letter_count[next] != 0 {
					next_letter = next
					break
				}
			}
			if next_letter != 'r' {
				start_distance = color_values[next_letter] - 1
			} else {
				start_distance = 6
			}
		} else {
			if letter_count[letter] == 0 {continue}
			if color_values[letter] > last_valid_value {
				start_distance = color_values[letter] - last_valid_value
			} else {
				start_distance = color_values[letter] + 6 - last_valid_value
			}
			last_valid_value = color_values[letter]
		}

		visits_to_letter := letter_count[letter]
		distance_at_letter := 6 * (visits_to_letter - 1)

		distance += start_distance + distance_at_letter
		fmt.printf("For letter %v: start distance %d, times at letter %d, distance at letter %d, total_distance %d\n", rune(letter), start_distance, visits_to_letter, start_distance + distance_at_letter, distance)
		letter_count[letter] = 0
	}

	return distance
}
