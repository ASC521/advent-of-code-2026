package main

import "core:os"
import "core:strings"
import "core:fmt"
import "core:strconv"


Vertice :: struct {
	id: int,
	edges: [dynamic]int,
	x, y: int,
}


load_vertices :: proc(inputs: []string, allocator:= context.allocator) -> map[int]Vertice {
	vertices := make(map[int]Vertice, allocator=allocator)
	for input in inputs {
		result := strings.split(input, "-", allocator=allocator)
		if len(result) != 2 {
			fmt.eprintfln("split returned expected amount of %d: %s", len(result), input)
			os.exit(1)
		}

		id, id_ok := strconv.parse_int(result[0])
		if !id_ok {
			fmt.eprintln("failed to parse id from string %d", result[0])
			os.exit(1)
		}


		edge_ids := make([dynamic]int, allocator)
		vertice := Vertice{
			id=id,
			edges=edge_ids,
		}
		vertice_id_strings := strings.split(result[1], ",")
		for vertice_id_string in vertice_id_strings {
			vertice_edge_id, vertice_id_ok := strconv.parse_int(vertice_id_string)
			if !vertice_id_ok {
				fmt.eprintln("failed to parse vertice id %s", vertice_id_string)
				os.exit(1)
			}
			append(&vertice.edges, vertice_edge_id)
		}
		vertices[id] = vertice
	}

	return vertices
}

// find corner and assign it to (0, 0), perform breadth-first search assigning coordinates
find_center :: proc(vertices: map[int]Vertice) -> int {
	edge_frequency : map[int]int
	defer delete(edge_frequency)
	for id, vertice in vertices {
		edge_frequency[id] += len(vertice.edges)
		for edge_id in vertice.edges {
			edge_frequency[edge_id] += 1
		}
	}

	corners : [dynamic]int
	for id, frequency in edge_frequency {
		if frequency == 2 {
			append(&corners, id)
			fmt.printfln("id: %d --> freq: %d", id, frequency)
		}
	}

	queue : [dynamic]Vertice
	defer delete(queue)
	visited : map[int]bool
	defer delete(visited)
	top_left_corner := vertices[corners[0]]
	append(&queue, top_left_corner)
	head := 0
	x := 0
	y := 0
	for head < len(queue) {
		current := queue[head]
		current.x = x
		current.y = y
		for edge_id in current.edges {
			if !visited[edge_id] {
				append(&queue, vertices[edge_id])
			}
		}
	}

	fmt.println(corners)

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

	vertices := load_vertices(input_file_lines, allocator=context.temp_allocator)

	center := find_center(vertices)
	fmt.println(center)

	free_all(context.temp_allocator)

}