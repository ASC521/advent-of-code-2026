package main

import "core:fmt"
import "core:os"
import "core:slice"
import "core:strconv"
import "core:strings"


Direction :: enum {
	Right,
	Left,
	Up,
	Down,
}

Vertice :: struct {
	id:    int,
	edges: [dynamic]int,
	x, y:  int,
}


load_vertices :: proc(instructions: []string, allocator := context.allocator) -> map[int]Vertice {
	vertices := make(map[int]Vertice, allocator = allocator)
	for instruction in instructions {
		result := strings.split(instruction, "-", allocator = allocator)
		if len(result) != 2 {
			fmt.eprintfln("split returned expected amount of %d: %s", len(result), instruction)
			os.exit(1)
		}

		instruction_id, id_ok := strconv.parse_int(result[0])
		if !id_ok {
			fmt.eprintln("failed to parse id from instruction %d", result[0])
			os.exit(1)
		}


		instruction_vertice, instruction_vertice_ok := vertices[instruction_id]
		if !instruction_vertice_ok {
			edge_ids := make([dynamic]int, allocator)
			instruction_vertice = Vertice {
				id    = instruction_id,
				edges = edge_ids,
			}
		}

		vertice_id_strings := strings.split(result[1], ",")
		for vertice_id_string in vertice_id_strings {
			vertice_edge_id, vertice_id_ok := strconv.parse_int(vertice_id_string)
			if !vertice_id_ok {
				fmt.eprintln("failed to parse vertice id %s", vertice_id_string)
				os.exit(1)
			}
			append(&instruction_vertice.edges, vertice_edge_id)


			// need to check if edge relationship is represented in both structs
			// not all vertice are listed in instructions but are listed within the edges
			edge_vertice, edge_vertice_ok := vertices[vertice_edge_id]
			if !edge_vertice_ok {
				edge_edges_ids := make([dynamic]int, allocator)
				append(&edge_edges_ids, instruction_vertice.id)
				edge_vertice = Vertice {
					id    = vertice_edge_id,
					edges = edge_edges_ids,
				}
			}
			if !slice.contains(edge_vertice.edges[:], instruction_vertice.id) {
				append(&edge_vertice.edges, instruction_vertice.id)
			}
			vertices[vertice_edge_id] = edge_vertice
		}
		vertices[instruction_id] = instruction_vertice
	}

	return vertices
}

// find corner and assign it to (0, 0), perform depth-first search assigning coordinates
// assigned coordinates to all vertices in the graph by making the assumption one corner is the top left
// coordinates of the center of the graph can be found via Cx = (X_left + X_right) / 2 + (Y_bottom + Y_top) / 2
find_center :: proc(vertices: map[int]Vertice) -> int {

	bottom_left_corner : Vertice
	for _, vertice in vertices {
		if len(vertice.edges) == 2 {
			bottom_left_corner = vertice
			break
		}
	}

	if bottom_left_corner.id == 0 {
		fmt.eprintln("failed to find a corner")
		os.exit(1)
	}

	queue: [dynamic]Vertice
	defer delete(queue)
	visited: map[int]bool
	defer delete(visited)
	append(&queue, bottom_left_corner)
	head := 0
	x := 0
	y := 0
	direction := Direction.Right
	for head < len(queue) {
		current := queue[head]
		switch direction {
		case .Right:
			current.x = x
			x += 1
		case .Left:
			current.x = x
			x -= 1
		case .Up:
			current.y = y
			y += 1
		case .Down:
			current.y = y
			y -= 1
		}
		current.x = x
		for edge_id in current.edges {
			if !visited[edge_id] {
				edge_vertice := vertices[edge_id]
				switch len(edge_vertice.edges) {
				case 3:
					append(&queue, edge_vertice)
				case:
				}

				append(&queue, vertices[edge_id])
			}
		}
		visited[current.id] = true
		head += 1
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

	input_file_lines, split_err := strings.split_lines(string(input_file_content))
	if split_err != nil {
		fmt.eprintfln("failed to split input file content: %v", split_err)
		os.exit(1)
	}
	defer delete(input_file_lines)

	vertices := load_vertices(input_file_lines, allocator = context.temp_allocator)

	for id, vert in vertices {
		fmt.printfln("%d --> %v", id, vert)
	}

	center := find_center(vertices)
	fmt.println(center)

	free_all(context.temp_allocator)

}
