package main

import "core:fmt"
import "core:os"
import "core:strconv"
import "core:strings"


Operation :: enum {
	UNKNOWN,
	APPEND,
	MULTIPLY,
	DIVIDE,
	REPLACE,
	OCTAL,
	BACKSPACE,
}

Parsed_Value :: struct {
	a, b: int,
}


parse_int :: proc(s: string, start_char: rune, stop_char: rune) -> int {

	start_index := strings.index_rune(s, start_char)
	if start_index == -1 {
		fmt.eprintfln("failed to find stop char: %v -> %s", stop_char, s)
		os.exit(1)
	}
	start_index += 1

	stop_index := strings.index_rune(s, stop_char)
	if stop_index == -1 {
		fmt.eprintfln("failed to find stop char: %v -> %s", stop_char, s)
		os.exit(1)
	}

	int_str := string(s[start_index:stop_index])
	i, ok := strconv.parse_int(int_str)
	if !ok {
		fmt.eprintfln("failed to parsed int from string: %s", int_str)
		os.exit(1)
	}

	return i
}

parse_button_press :: proc(pressed: string) -> (Operation, Parsed_Value) {

	if pressed == "[oct]" {
		return .OCTAL, Parsed_Value{}
	}
	if pressed == "[bksp]" {
		return .BACKSPACE, Parsed_Value{}
	}


	switch len(pressed) {
	case 3:
		va := parse_int(pressed, '[', ']')
		return .APPEND, Parsed_Value{a = va}
	case 4:
		if strings.contains_rune(pressed, '*') {
			v := parse_int(pressed, '*', ']')
			return .MULTIPLY, Parsed_Value{a = v}
		}
		if strings.contains_rune(pressed, '/') {
			v := parse_int(pressed, '/', ']')
			return .DIVIDE, Parsed_Value{a = v}
		}
	case 6:
		va := parse_int(pressed, '[', '-')
		vb := parse_int(pressed, '>', ']')
		return .REPLACE, Parsed_Value{a = va, b = vb}
	}

	return .UNKNOWN, Parsed_Value{}
}

digit_count :: proc(n: int) -> int {
	n := n
	if n == 0 do return 1
	count := 0
	for n > 0 {
		n /= 10
		count += 1
	}
	return count
}

replace_digit :: proc(n, old, new: int) -> int {
	n := n
	if n == 0 {
		return new if old == 0 else 0
	}

	result := 0
	place := 1
	for n > 0 {
		d := n % 10
		if d == old {
			d = new
		}
		result += d * place
		place *= 10
		n /= 10
	}

	return result

}

// Returns the octal-digits-as-decimal value, plus its digit count.
octal_decimal :: proc(n: int) -> int {
	n := n
	if n == 0 {
		return 0
	}

	buf: [8]int
	count := 0
	for n > 0 {
		buf[count] = n % 8
		count += 1
		n /= 8
	}

	result := 0
	for i := count - 1; i >= 0; i -= 1 {
		result = result * 10 + buf[i]
	}
	return result
}

apply_button_press :: proc(display: int, button_pressed: string) -> int {
	updated_display := display
	operation, value := parse_button_press(button_pressed)
	switch operation {
	case .UNKNOWN:
		fmt.eprintfln("parsed an UNKNOWN operation: %s", button_pressed)
		os.exit(1)
	case .APPEND:
		if display == 0 {
			updated_display = value.a
		} else {
			updated_display = display * 10 + value.a
		}
	case .MULTIPLY:
		updated_display = display * value.a
	case .DIVIDE:
		updated_display = display / value.a
	case .REPLACE:
		updated_display = replace_digit(display, value.a, value.b)
	case .BACKSPACE:
		if display == 0 {
			updated_display = 0
		} else {
			updated_display = display / 10
		}
	case .OCTAL:
		updated_display = octal_decimal(display)
	}

	return updated_display
}


bfs_find_all_possible_times :: proc(buttons: []string, max_depth, digit_limit: int) -> int {

	queue := make([dynamic]int, 0, 10000, context.temp_allocator)
	defer delete(queue)
	visited := make(map[int]bool, context.temp_allocator)
	defer delete(visited)

	start := 0
	append(&queue, start)
	visited[start] = true

	max_display_time := 1
	for _ in 0 ..< digit_limit {
		max_display_time *= 10
	}

	depth := 0
	head := 0
	for head < len(queue) && (depth < max_depth || max_depth == -1) {
		depth_level_end := len(queue)
		for head < depth_level_end {
			display_value := queue[head]
			head += 1
			for button in buttons {
				next_display_value := apply_button_press(display_value, button)
				_, seen_already := visited[next_display_value]
				if next_display_value < max_display_time && !seen_already {
					visited[next_display_value] = true
					append(&queue, next_display_value)
					//fmt.printfln("depth: %d --> %d + %s = %d", depth, display_value, button, next_display_value)
				}
			}
		}
		depth += 1
	}

	total_time := 0
	for time in visited {
		total_time += time
	}

	return total_time

}

main :: proc() {


	input_file_path := len(os.args) > 1 ? os.args[1] : "input.txt"

	input_file_content, read_err := os.read_entire_file_from_path(
		input_file_path,
		context.allocator,
	)
	if read_err != nil {
		fmt.eprintfln("failed to read input file: %v", read_err)
		os.exit(1)
	}
	defer delete(input_file_content)

	input_file_lines, split_err := strings.split_lines(string(input_file_content))
	if split_err != nil {
		fmt.eprintfln("failed to split input file content: %v", split_err)
		os.exit(1)
	}
	defer delete(input_file_lines)

	for line in input_file_lines {
		clean_line := strings.trim_space(line)
		if clean_line == "" do continue
		buttons := strings.split(line, " ")
		part_one_time := bfs_find_all_possible_times(buttons, 3, 10)
		fmt.printfln("Part One Total Time: %d", part_one_time)
		part_two_time := bfs_find_all_possible_times(buttons, -1, 4)
		fmt.printfln("Part Two Total Time: %d", part_two_time)
		delete(buttons)
	}

}
