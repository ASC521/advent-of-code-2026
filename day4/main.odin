package main

import "core:fmt"
import "core:os"
import "core:strings"

ILLEGIBLE_COLOR :: '?'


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
		// iterate through subset of barcode
		possible_instruction : [dynamic]rune
		defer delete(possible_instruction)
		outer: for c in barcode {
			append(&possible_instruction, c)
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
			number_of_instructions += len(possible_instruction)
			break
		}
	}

	fmt.printfln("Number of instructions: %d", number_of_instructions)

}
