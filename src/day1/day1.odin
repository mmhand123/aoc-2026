package day1

import util "../util"
import "core:mem"
import "core:os"
import "core:slice"
import "core:testing"

Count :: struct {
	key, count: int,
}

DayOne :: struct {
	least_common, most_common: int,
}

load :: proc(allocator: mem.Allocator) -> []int {
	data, err := os.read_entire_file_from_path("./src/day1/input.txt", allocator)

	if err != nil {
		panic("Error reading input file")
	}

	defer delete(data)

	day_one_data := util.to_int_slice(string(data), allocator)

	return day_one_data[:]
}


solution :: proc(input: []int) -> DayOne {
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

day_one_test_input := []int {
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

@(test)
test_day_one :: proc(t: ^testing.T) {
	n := solution(day_one_test_input)
	testing.expect_value(t, n.most_common, 186276)
	testing.expect_value(t, n.least_common, 193050)
}
