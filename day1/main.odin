package main

import "core:fmt"
import "core:os"
import "core:slice"
import "core:strconv"
import "core:strings"

main :: proc() {

	path := len(os.args) > 1 ? os.args[1] : "input.txt"

	input_file_content, read_err := os.read_entire_file_from_path(path, context.allocator)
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

	id_frequency: map[int]int
	defer delete(id_frequency)
	for line in input_file_lines {
		clean_line := strings.trim_space(line)
		if clean_line == "" do continue
		id, ok := strconv.parse_int(clean_line, 10)
		if !ok {
			fmt.printfln("failed to convert line %s", line)
			os.exit(1)
		}

		id_frequency[id] += 1
	}

	entries, entries_err := slice.map_entries(id_frequency)
	if entries_err != nil {
		fmt.eprintfln("failed to retrieve map entries: %v", entries_err)
		os.exit(1)
	}
	defer delete(entries)

	slice.sort_by(entries, proc(a, b: slice.Map_Entry(int, int)) -> bool {
		return a.value > b.value
	})

	// answer to part 1
	id_total := entries[0].key * entries[1].key * entries[2].key
	fmt.printfln("3 Most Frequent IDs multiplied: %d", id_total)

	// answer to part 2
	total_num_ids := len(entries)
	least_freq_total :=
		entries[total_num_ids - 1].key *
		entries[total_num_ids - 2].key *
		entries[total_num_ids - 3].key
	fmt.printfln("3 Least Frequent IDs multiplied: %d", least_freq_total)
}
