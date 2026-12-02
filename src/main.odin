package main

import "base:runtime"
import "core:fmt"
import "core:log"
import "core:mem"
import "core:os"
import "core:slice"
import "core:strconv"
import "core:strings"
import "core:testing"

main :: proc() {
	context.logger = log.create_console_logger()
	allocator := runtime.default_allocator()
	data, err := os.read_entire_file_from_path("./src/input.txt", allocator)

	if err != nil {
		fmt.println("Error reading file:", err)
		return
	}

	defer delete(data)

	day_one_data := to_int_array(string(data), allocator)

	defer delete(day_one_data)

	log.info("Day One Part One: ", day_one(day_one_data[:]))
}

part_one_test := []int {
	57,
	57,
	55,
	57,
	76,
	78,
	57,
	45,
	43,
	78,
	43,
	76,
	43,
	78,
	57,
	45,
	57,
	76,
	43,
	43,
	76,
}

Count :: struct {
	key, count: int,
}

DayOne :: struct {
	least_common, most_common: int,
}


day_one :: proc(input: []int) -> DayOne {
	m := map[int]int{}
	defer delete(m)

	for n, _ in input {
		if _, ok := m[n]; !ok {
			m[n] = 0
		}

		m[n] += 1
	}

	counts := [dynamic]Count{}
	defer delete(counts)

	for k, v in m {
		append(&counts, Count{k, v})
	}

	slice.sort_by(counts[:], proc(a, b: Count) -> bool {
		return a.count > b.count
	})

	most_common := counts[0].key * counts[1].key * counts[2].key

	least_common :=
		counts[len(counts) - 1].key * counts[len(counts) - 2].key * counts[len(counts) - 3].key

	return DayOne{least_common, most_common}
}

to_int_array :: proc(input: string, allocator: mem.Allocator) -> [dynamic]int {
	lines := strings.split(input, "\n", allocator)
	converted := [dynamic]int{}

	for line in lines {
		if line == "" {
			continue
		}

		n, ok := strconv.parse_int(line, 10)

		if !ok {
			panic("Error parsing line to int")
		}

		append(&converted, n)
	}

	return converted
}

@(test)
test_day_one_part_one :: proc(t: ^testing.T) {
	n := day_one(part_one_test)
	testing.expect_value(t, n.most_common, 186276)
	testing.expect_value(t, n.least_common, 193050)
}
