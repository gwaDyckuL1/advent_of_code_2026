package main

import "core:fmt"
import "core:os"
import "core:strings"

TEST_FILE :: false
TEST :: "./Imports/day_4_test.txt"
REAL :: "./Imports/day_4_real.txt"

main :: proc() {
	file := TEST if TEST_FILE else REAL 

	data, ok := os.read_entire_file_from_path(file, context.allocator)
	if ok != nil {
		fmt.println("Failed to import data.")
		return
	}
	text := string(data)
	clean := strings.trim_space(text)
	text_array := strings.split_lines(clean)

	// fmt.println(part1(text_array))
	fmt.println(part2(text_array))
}

Color_Index :: struct {
	color: rune,
	index: int,
}

part1 :: proc(text: []string) -> int {
	answer: int

	for line in text {
		required_letters := [dynamic]Color_Index{}

		for letter, index in line {
			digit := line[index]
			if letter != '?' {
				color_index := Color_Index{letter, index}  
				append(&required_letters, color_index)
			}
		}
		if len(required_letters) < 2 {
			answer += 1
			continue
		}
		pattern_length := 0		
		found := false
		for !found {
			pattern_length += 1
			test_sequence :=make([]rune, pattern_length)
			for option, index in required_letters {
				test_index_to_check := option.index % pattern_length
				test_rune := test_sequence[test_index_to_check]
				if test_rune == 0 {
					test_sequence[test_index_to_check] = option.color
				} else if test_rune != option.color {
					break
				} 
				if index == len(required_letters) - 1 {
					found = true
				}
			}
		}
		answer += pattern_length
	}

	return answer
}

part2 :: proc(text: []string) -> int {
	sb := strings.builder_make()

	for line in text {
		strings.write_string(&sb, line)
	}
	one_line := strings.to_string(sb)
	return part1([]string{one_line})
}
