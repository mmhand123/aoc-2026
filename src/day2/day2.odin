#+feature dynamic-literals
package day2

import "base:runtime"
import "core:log"
import "core:mem"
import "core:os"
import "core:slice"
import "core:strings"
import "core:testing"

DayTwo :: struct {
	part_one: int,
	part_two: int,
}

load :: proc(allocator: mem.Allocator) -> string {
	data, err := os.read_entire_file_from_path("./src/day2/input.txt", allocator)

	if err != nil {
		panic("Error reading input file")
	}

	return string(data)
}

ALL_COLORS := []u8{'r', 'o', 'y', 'g', 'b', 'v'}
COLOR_LENGTH := 6

COLOR_MAP := map[u8]int {
	'r' = 1,
	'o' = 2,
	'y' = 3,
	'g' = 4,
	'b' = 5,
	'v' = 6,
}

solution :: proc(instructions: string, allocator: mem.Allocator) -> DayTwo {
	instruction_count := map[u8]int {
		'r' = 0,
		'o' = 0,
		'y' = 0,
		'g' = 0,
		'b' = 0,
		'v' = 0,
	}
	defer delete(instruction_count)

	instructions_slice := strings.split(instructions, "")
	defer delete(instructions_slice)

	for instruction in instructions_slice {
		instruction_count[instruction[0]] += 1
	}


	current_color: u8 = 'r'
	current_color_index := 0
	sorted_instructions, _ := strings.builder_make(allocator)

	defer strings.builder_destroy(&sorted_instructions)

	// probably simpler way but uhhhh
	for i := 0; i < len(instruction_count); i += 1 {
		if instruction_count[current_color] > 0 {
			for j := 0; j < instruction_count[current_color]; j += 1 {
				strings.write_byte(&sorted_instructions, current_color)
			}

			instruction_count[current_color] = 0
		}

		j := current_color_index - 1

		for j != current_color_index {
			if j < 0 {
				j = COLOR_LENGTH - 1
			}

			target_color := ALL_COLORS[j]

			if instruction_count[target_color] > 0 {
				for k := 0; k < instruction_count[target_color]; k += 1 {
					strings.write_byte(&sorted_instructions, target_color)
				}

				instruction_count[target_color] = 0
			}

			j -= 1
		}
	}

	sorted_instructions_str := strings.to_string(sorted_instructions)

	log.info("Sorted Instructions: ", sorted_instructions_str)

	return DayTwo {
		part_one = run_instructions(instructions),
		part_two = run_instructions(sorted_instructions_str),
	}
}

run_instructions :: proc(instructions: string) -> int {
	current_color: u8 = 'r'
	moves := 0
	instruction_index := 0

	for i := 0; i < len(instructions); i += 1 {
		target := instructions[i]

		// account for ending \n
		if target == 10 {
			break
		}

		diff := get_value(target, current_color)

		moves += diff
		current_color = target
	}

	return moves
}

get_value :: proc(target: u8, current: u8) -> int {
	target_val := COLOR_MAP[target]
	current_val := COLOR_MAP[current]

	diff := target_val - current_val

	if diff <= 0 {
		diff += COLOR_LENGTH
	}

	return diff
}

@(test)
test_day_two :: proc(t: ^testing.T) {
	allocator := runtime.default_allocator()
	testing.expect_value(t, solution("roygbv", allocator).part_one, 11)
	testing.expect_value(t, solution("vbgyor", allocator).part_one, 30)
	testing.expect_value(t, solution("vvvvvv", allocator).part_one, 35)


	testing.expect_value(t, solution("rybryb", allocator).part_two, 32)
	testing.expect_value(t, solution("vrvbvg", allocator).part_two, 33)
	testing.expect_value(t, solution("groovyyoyo", allocator).part_two, 55)
	testing.expect_value(t, solution("roygbvroygbvroygbv", allocator).part_two, 103)
}
