package main

import "core:fmt"
import "core:strings"
import "core:math"

TEST_SEED :: "abcde"
TEST_START :: 60
TEST_LEN :: 8

SEED :: "gwcsktvn"
START :: 1573
LENGTH :: 16

TESTING :: false
PART_2 :: true

main :: proc() {
	seed := TEST_SEED if TESTING else SEED
	length := TEST_LEN if TESTING else LENGTH
	start := TEST_START if TESTING else START
	if PART_2 {
		start += 100000000000000
		part2(seed, i64(start), i64(length))
	} else {
		part1(seed, start, length)
		part2(seed, i64(start), i64(length))
	}
}

part1 :: proc(seed: string, start, length: int) {
	string_length := len(seed)

	final_string := strings.builder_make()
	defer strings.builder_destroy(&final_string)
	strings.write_string(&final_string, seed)
	count := 1
	index := 0
	for string_length < start + length {
		string_length += count
		temp := strings.to_string(final_string)
		next_string := strings.reverse(temp[index:index+count])
		strings.write_string(&final_string, next_string)
		count += 1
		index += 1
	}
	final := strings.to_string(final_string)
	answer := final[start-1:start + length-1]
	fmt.println("Password: ", answer)
}

char_seed :: proc(seed: string, pos: i64) -> u8 {
	s := i64(len(seed))
	p := pos

	for p >= s {
		t := p - s
		k := i64((math.sqrt(f64(8*t + 1)) - 1.0) / 2.0)
		for (k*(k+1))/ 2 <= t {
			k += 1
		}
		for k > 1 && ((k - 1)*k)/2 > t {
			k -= 1
		}
		o := t - ((k-1)*k)/2
		p = 2*k - 2 - o
		fmt.printf("S: %v, P: %v, T: %v, K: %v, O: %v\n", s, p,t,k,o)
	}
	return seed[p]
}

part2 :: proc(seed: string, start, length: i64) {
	final_string := strings.builder_make()
	s := len(seed)
	for i in 0..< length {
		strings.write_byte(&final_string, char_seed(seed, (start - 1) + i))
	}
	fmt.println("part 2 answer: ", strings.to_string(final_string))
}
