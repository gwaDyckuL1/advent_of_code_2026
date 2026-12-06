package main

import "core:fmt"
import "core:os"
import "core:strings"
import "core:strconv"

TEST :: "./Imports/day_5_test.txt"
REAL ::"./Imports/day_5_real.txt"
TEST_DATA :: false

main :: proc() {
	input := TEST if TEST_DATA else REAL
	data, ok := os.read_entire_file_from_path(input, context.allocator)
	if ok != nil {
		fmt.println("Failed to load data.")
	}
	defer delete(data)

	text := string(data)
	clean := strings.trim_space(text)
	buttons := strings.split(clean, " ")
	for button, index in buttons {
		value := button[1:len(button)-1]
		buttons[index] = value
	}
	// fmt.println(part1(buttons))
	fmt.println("Part 2: ", part2(buttons))
}

part1 :: proc (buttons: []string) -> int {
	numbers_found := make([]int, 1000)
	stack := [dynamic]string{}
	append(&stack, "0")

	for round in 1..=3 {
		fmt.println("stack for round: ", round, stack)
		stack_size_for_round := len(stack)
		// fmt.printf("Will loop %v times\n", stack_size_for_round)
		for count in 1..= stack_size_for_round {
			stack_string := pop_front(&stack)
			stack_num, _ := strconv.parse_int(stack_string)
			// fmt.printf("Stack string: %v, Stack number: %v, Stack: %v\n", stack_string, stack_num, stack)
			new_number: int
			for button in buttons {
				// fmt.println("Button and len of button: ", button, len(button), button[0:1])
				switch button[0] {
					case '*':
						num, ok := strconv.parse_int(button[1:])
						if !ok || num == 0 {
							fmt.println("failed converting number for multiplication")
						}
						new_number := stack_num * num 
						numbers_found[new_number] += 1
						if new_number == 0 {continue}
						num_string := fmt.tprintf("%v", new_number)
						append(&stack, num_string)
					case '/':
						num, ok := strconv.parse_int(button[1:])
						if !ok || num == 0{
							fmt.println("failed converting number for multiplication")
						}
						new_number := stack_num / num 
						numbers_found[new_number] += 1
						if new_number == 0 {continue}
						num_string := fmt.tprintf("%v", new_number)
						append(&stack, num_string)
					case 'o':
						octo_string := fmt.tprintf("%o",stack_num)
						// fmt.println("Stack_num -> octo change: ", stack_num, octo_string, typeid_of(type_of(octo_string)))
						if octo_string == "0" {continue}
						append(&stack, octo_string)
						num, ok := strconv.parse_int(octo_string)
						if !ok {
							fmt.println("Octo did not transform to number")
						}
						numbers_found[num] += 1
					case 'b':
						new_string := stack_string[:len(stack_string)-1]
						// fmt.println("stack string delete one: ", stack_string, new_string)
						if len(new_string) == 0 {
							continue
						}
						append(&stack, new_string)
						num, ok := strconv.parse_int(new_string)
						if !ok {
							fmt.println("Backspace did not transform to number")
						}
						numbers_found[num] += 1
					case:
						if len(button) > 1{
							replace := button[:1]
							replacer := button [len(button)-1:]
							sb := strings.builder_make()
							// defer strings.builder_destroy(&sb)
							for index in 0..<len(stack_string) {
								letter := stack_string[index:index+1]
								if letter == replace{
									strings.write_string(&sb, replacer)
								} else {
									strings.write_string(&sb, letter)
								}
							}
							the_string := strings.to_string(sb)
							append(&stack, the_string)
							num, ok := strconv.parse_int(the_string)
							if !ok {
								fmt.println("Transformed number did not transform to number")
							}
							numbers_found[num] += 1
						} else {
							if stack_string == "0" {
								// fmt.println("stack number == 0")
								append(&stack, button)
								num, ok := strconv.parse_int(button)
								if !ok {
									fmt.println("Replacing zero failed")
								}
								numbers_found[num] += 1
							} else {
								sb := strings.builder_make()
								// defer strings.builder_destroy(&sb)
								strings.write_string(&sb, stack_string)
								strings.write_string(&sb, button)
								the_string := strings.to_string(sb)
								append(&stack, the_string)
								num, ok := strconv.parse_int(the_string)
								if !ok {
									fmt.println("Number growing did not transform")
								}
								numbers_found[num] += 1
							}
						}
				}
			}
		}
	}
	answer := 0
	answer_list := [dynamic]int{}
	for i in 0..<len(numbers_found) {
		if numbers_found[i] > 0 {
			answer += i
			append(&answer_list, i)
		}
	}
	fmt.println("Answer List: ", answer_list)
	return answer
}

part2 :: proc(buttons: []string) -> int {
	seen := make([]int, 10_000)
	queue := [dynamic]string{}
	append(&queue, "0")
	for len(queue) > 0{
		curr_string := pop_front(&queue)
		curr_num, ok := strconv.parse_int(curr_string) 
		if !ok {
			fmt.println("Failed to convert number from queue. ", ok)
			return 0
		}

		for button in buttons {
			number_for_queue: int
			qnumber_as_string: string
			switch button[0] {
				case '*':
					num_to_multiply, _ := strconv.parse_int(button[1:])
					number_for_queue = curr_num * num_to_multiply
				case '/':
					num_to_divide, _ := strconv.parse_int(button[1:])
					number_for_queue = curr_num / num_to_divide
				case 'o':
					qnumber_as_string = fmt.tprintf("%o", curr_num)
				case 'b':
					qnumber_as_string = curr_string[:len(curr_string)-1]
				case:
					if len(button) > 1 {
						to_be_replaced := button[:1]
						replaced_with := button[len(button)-1:]
						for i in 0..<len(curr_string) {
							letter := curr_string[i:i+1]
							if letter == to_be_replaced {
								qnumber_as_string = fmt.tprintf("%v%v", qnumber_as_string, replaced_with)
							} else {
								qnumber_as_string = fmt.tprintf("%v%v", qnumber_as_string, letter)
							}
						}
					} else if curr_string == "0" {
						qnumber_as_string = button
					} else {
						qnumber_as_string = fmt.tprintf("%v%v", curr_string, button)
					}
			}
			if number_for_queue != 0 && number_for_queue < 10_000 {
				been_seen := seen[number_for_queue]
				if been_seen == 1 { continue }
				seen[number_for_queue] = 1
				qnumber_as_string = fmt.tprintf("%v", number_for_queue)
			} else {
				if len(qnumber_as_string) < 1 {
					continue
				}
				number_for_queue, ok = strconv.parse_int(qnumber_as_string)
				if !ok {
					return 0
				}
				if number_for_queue == 0 || number_for_queue > 9_999 || seen[number_for_queue] == 1 {
					continue
				}
				seen[number_for_queue] = 1
			}
			append(&queue, qnumber_as_string)
		}
	}
	answer:int
	for num, index in seen {
		if num != 0 {
			answer += index
		}
	}
	return answer
}
