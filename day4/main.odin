package main

import "core:fmt"
import "core:os"
import "core:strings"
import "core:unicode/utf8"

ILLEGIBLE_COLOR :: '?'


find_shortest_instructions :: proc(barcode: string) -> int {
	outer: for c in 1 ..= len(barcode) {
		possible_instruction := utf8.string_to_runes(barcode[0:c])
		defer delete(possible_instruction)
		for color, index in barcode {
			if color == ILLEGIBLE_COLOR {
				continue
			}
			instruction_index := index % len(possible_instruction)
			instruction_color := possible_instruction[instruction_index]
			if instruction_color == ILLEGIBLE_COLOR {
				possible_instruction[instruction_index] = color
				continue
			}

			if instruction_color != color {
				continue outer
			}
		}
		fmt.printfln(
			"barcode: %s  instruction: %v  num of instruction: %d",
			barcode,
			possible_instruction,
			len(possible_instruction),
		)
		return len(possible_instruction)
	}

	return 0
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

	barcodes, split_err := strings.split_lines(string(input_file_content))
	if split_err != nil {
		fmt.eprintfln("failed to split input file: %v", split_err)
		os.exit(1)
	}
	defer delete(barcodes)


	number_of_instructions := 0
	for barcode in barcodes {
		number_of_instructions += find_shortest_instructions(barcode)
	}

	fmt.printfln("Number of instructions: %d", number_of_instructions)

	long_barcode, _ := strings.remove(string(input_file_content), "\n", -1)
	long_instruction := find_shortest_instructions(long_barcode)
	fmt.printfln("Number of instructions: %d", long_instruction)
}
