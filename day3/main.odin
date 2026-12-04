package main

import "core:fmt"
import "core:os"
import "core:strings"


TREE :: '#'
GROUND :: '.'


count_grid_aligned_squares :: proc(tree_map: [dynamic][dynamic]rune) -> int {
	total_squares := 0
	for i in 0 ..< len(tree_map) {
		row := tree_map[i]
		for l in 0 ..< len(row) {
			if row[l] == GROUND {
				continue
			}
			for r in l + 1 ..< len(row) {
				if row[r] == GROUND {
					continue
				}
				distance := r - l
				if i + distance >= len(tree_map) {
					continue
				}

				if tree_map[i + distance][l] == TREE && tree_map[i + distance][r] == TREE {
					total_squares += 1
				}
			}
		}
	}

	return total_squares

}

Coordinate :: struct {
	row, col: int,
}

count_rotated_squares :: proc(tree_map: [dynamic][dynamic]rune) -> int {
	all_trees: [dynamic]Coordinate
	defer delete(all_trees)
	for i in 0 ..< len(tree_map) {
		row := tree_map[i]
		for j in 0 ..< len(row) {
			if row[j] == TREE {
				tc := Coordinate {
					row = i,
					col = j,
				}
				append(&all_trees, tc)
			}
		}
	}
	total_squares := 0
	total_rows := len(tree_map)
	total_cols := len(tree_map[0])
	for i in 0 ..< len(all_trees) {
		for j in i + 1 ..< len(all_trees) {
			tree_a := all_trees[i]
			tree_b := all_trees[j]
			vector := Coordinate {
				row = tree_b.row - tree_a.row,
				col = tree_b.col - tree_a.col,
			}
			tree_c_coordinate := Coordinate {
				row = -vector.col + tree_b.row,
				col = vector.row + tree_b.col,
			}
			tree_d_coordinate := Coordinate {
				row = -vector.col + tree_a.row,
				col = vector.row + tree_a.col,
			}

			if tree_c_coordinate.row >= total_rows ||
			   tree_c_coordinate.col >= total_cols ||
			   tree_d_coordinate.row >= total_rows ||
			   tree_d_coordinate.col >= total_cols ||
			   tree_c_coordinate.row < 0 ||
			   tree_c_coordinate.col < 0 ||
			   tree_d_coordinate.row < 0 ||
			   tree_d_coordinate.col < 0 {
				continue
			}

			tree_c := tree_map[tree_c_coordinate.row][tree_c_coordinate.col]
			if tree_c == GROUND {
				continue
			}

			tree_d := tree_map[tree_d_coordinate.row][tree_d_coordinate.col]
			if tree_d == GROUND {
				continue
			}
			total_squares += 1
		}
	}

	return total_squares / 2

}


main :: proc() {

	input_file_path := len(os.args) > 1 ? os.args[1] : "input.txt"

	input_file_content, read_err := os.read_entire_file_from_path(
		input_file_path,
		context.allocator,
	)
	if read_err != nil {
		fmt.eprintfln("failed to load input file: %v", read_err)
		os.exit(1)
	}
	defer delete(input_file_content)

	lines, lines_err := strings.split_lines(string(input_file_content))
	if lines_err != nil {
		fmt.eprintfln("failed to split input by lines: %v", lines_err)
		os.exit(1)
	}
	defer delete(lines)
	
	tree_map: [dynamic][dynamic]rune
	defer {
		for row in tree_map do delete(row)
		delete(tree_map)
	}
	for line in lines {
		if len(line) == 0 {
			continue
		}
		positions: [dynamic]rune
		for position in line {
			append(&positions, position)
		}
		append(&tree_map, positions)
	}

	// answer to part 1
	total_squares := count_grid_aligned_squares(tree_map)
	fmt.printfln("Number of grid aligned squares: %d", total_squares)

	total_rotated_squares := count_rotated_squares(tree_map)
	fmt.printfln("Number of rotated squares: %d", total_rotated_squares)

}
