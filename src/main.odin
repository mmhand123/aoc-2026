package main

import day1 "./day1"
import day2 "./day2"
import "base:runtime"
import "core:log"

main :: proc() {
	context.logger = log.create_console_logger()
	allocator := runtime.default_allocator()

	day_one_data := day1.load(allocator)

	defer delete(day_one_data)

	day_one_solution := day1.solution(day_one_data)

	day_two_data := day2.load(allocator)

	defer delete(day_two_data)

	day_two_solution := day2.solution(day_two_data, allocator)

	log.info("Day One Part One: ", day_one_solution)
	log.info("Day Two Part One: ", day_two_solution)
}
