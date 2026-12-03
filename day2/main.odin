package main

import "core:fmt"
import "core:os"
import "core:strings"


calc_distance_v1 :: proc(instructions: string) -> int {
	waypoints := make(map[rune]int, 6, context.allocator)
	waypoints['r'] = 1
	waypoints['o'] = 2
	waypoints['y'] = 3
	waypoints['g'] = 4
	waypoints['b'] = 5
	waypoints['v'] = 6
	defer delete(waypoints)

	distance_traveled := 0
	previous_instruction := 'r'
	for instruction in instructions {
		waypoint := waypoints[instruction]
		previous_waypoint := waypoints[previous_instruction]

		distance := 0
		switch {
		case waypoint == previous_waypoint:
			distance = 6
		case waypoint < previous_waypoint:
			distance = 6 - previous_waypoint + waypoint
		case waypoint > previous_waypoint:
			distance = waypoint - previous_waypoint
		}
		distance_traveled += distance
		previous_instruction = instruction
	}

	return distance_traveled
}


WAYPOINTS_CONST :: "roygbv"

waypoint_index :: proc(c: byte) -> (int, bool) {
	index := strings.index_byte(WAYPOINTS_CONST, c)
		return index, index >= 0
}

calc_distance_v2 :: proc(program: string) -> int {

	total := 0
	previous := 0 // red
	for i in 0 ..< len(program) {
		current, ok := waypoint_index(program[i])
		if !ok {
			fmt.eprintfln("invalid waypoint %v in program", rune(program[i]))
			os.exit(1)
		}
		// 1..6 steps forward; landing on the same color costs a full lap.
		total += (current - previous + 5) % 6 + 1
		previous = current
	}

	return total

}


optimize_program_v2 :: proc(program: string) -> int {
	counts: [6]int
	for i in 0 ..< len(program) {
		index, ok := waypoint_index(program[i])
		if !ok {
			fmt.eprintfln("invalid waypoint %v in program", rune(program[i]))
			os.exit(1)
		}
		counts[index] += 1
	}

	total := 0
	position := 0
	remaining := len(program)
	for remaining > 0 {
		for step in 0 ..<6 {
			next := (position - step + 6) % 6
			if counts[next] == 0 {
				continue
			}
			total += 6 - step
			counts[next] -= 1
			position = next
			remaining -= 1
			break
		}
	}

	return total
}

optimize_program :: proc(instructions: string) -> string {

	waypoint_count := make(map[rune]int, 6, context.allocator)
	defer delete(waypoint_count)
	for instruction in instructions {
		waypoint_count[instruction] += 1
	}


	waypoints_next := make(map[rune]rune, 6, context.allocator)
	waypoints_next['o'] = 'r'
	waypoints_next['y'] = 'o'
	waypoints_next['g'] = 'y'
	waypoints_next['b'] = 'g'
	waypoints_next['v'] = 'b'
	waypoints_next['r'] = 'v'
	defer delete(waypoints_next)

	previous_instruction := 'r'
	sb := strings.builder_make()
	defer strings.builder_destroy(&sb)
	for len(waypoint_count) > 0 {

		// check if more of the same rune
		count, ok := waypoint_count[previous_instruction]
		if ok {
			strings.write_rune(&sb, previous_instruction)
			updated_count := count - 1
			if updated_count == 0 {
				delete_key(&waypoint_count, previous_instruction)
			} else {
				waypoint_count[previous_instruction] = updated_count
			}
		} else {
			for {
				next_furthest_waypoint, next_ok := waypoints_next[previous_instruction]
				if !next_ok {
					fmt.eprintfln(
						"failed to find next furthest waypoint: %v",
						previous_instruction,
					)
					fmt.eprintln(waypoints_next)
					os.exit(1)
				}
				furthest_count, furthest_ok := waypoint_count[next_furthest_waypoint]
				if furthest_ok {
					strings.write_rune(&sb, next_furthest_waypoint)
					updated_count := furthest_count - 1
					if updated_count == 0 {
						delete_key(&waypoint_count, next_furthest_waypoint)
					} else {
						waypoint_count[next_furthest_waypoint] = updated_count
					}
					break
				}
				previous_instruction = next_furthest_waypoint
			}
		}

	}

	return strings.clone(strings.to_string(sb))
}

main :: proc() {

	path := len(os.args) > 1 ? os.args[1] : "input.txt"

	input_file_content, read_err := os.read_entire_file_from_path(path, context.allocator)
	if read_err != nil {
		fmt.eprintfln("failed to read input file: %v", read_err)
		os.exit(1)
	}
	defer delete(input_file_content)

	distance_traveled := calc_distance_v2(string(input_file_content))

	// answer to part 1
	fmt.printfln("Distanced Traveled From Program: %d", distance_traveled)


	// part 2
	optimized_instructions := optimize_program(string(input_file_content))
	optimized_distance := calc_distance_v2(optimized_instructions)
	fmt.println(optimized_distance)

	fmt.println(optimize_program_v2(string(input_file_content)))

}
