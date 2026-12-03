package util

import "core:mem"
import "core:strconv"
import "core:strings"

to_int_slice :: proc(input: string, allocator: mem.Allocator) -> [dynamic]int {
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
