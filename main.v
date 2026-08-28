module main

import os

const null_byte = u8(0)

fn main() {
	if os.args[1] == '-c' {
		compress(os.args[2])!
	} else {
		decompress(os.args[2])!
	}
}

fn compress(path_file string) ! {
	file := os.read_bytes(path_file)!

	mut accum := u8(0)
	mut accum_final_bytes := []u8{cap: file.len}

	for i in 0 .. file.len {
		current_byte := file[i]
		is_equal := file.len >= i + 2 && current_byte == file[i + 1]
		last_is_equal := file.len - 1 == i && current_byte == file[i - 1]

		if is_equal {
			if accum < 254 {
				accum++
			} else {
				accum_final_bytes << [null_byte, accum + 1, current_byte]
				accum = 0
			}
		} else if !is_equal && accum > 0 {
			accum_final_bytes << [null_byte, accum + 1, current_byte]
			accum = 0
		} else if !is_equal {
			accum_final_bytes << if current_byte == null_byte {
				[null_byte, 1, null_byte]
			} else {
				[current_byte]
			}
		} else if last_is_equal {
			accum_final_bytes << [null_byte, accum, current_byte]
			accum = 0
		} else if !last_is_equal {
			accum_final_bytes << if current_byte == null_byte {
				[null_byte, 1, null_byte]
			} else {
				[current_byte]
			}
		}
	}

	os.write_bytes('${path_file}.rle', accum_final_bytes)!
}

fn decompress(path_file string) ! {
	file := os.read_bytes(path_file)!

	mut skip := 0
	mut accum_final_bytes := []u8{cap: file.len}

	for i in 0 .. file.len {
		if skip > 0 {
			skip--
			continue
		}
		current_byte := file[i]
		is_handle := current_byte == null_byte && (file.len >= i + 2 && file[i + 1] != null_byte)
		qtd := if is_handle {
			file[i + 1]
		} else {
			0
		}
		repeated_byte := if is_handle {
			file[i + 2]
		} else {
			null_byte
		}

		if is_handle {
			for _ in 0 .. qtd {
				accum_final_bytes << repeated_byte
			}
			skip = 2
		} else {
			accum_final_bytes << current_byte
		}
	}

	os.write_bytes('${path_file}.d', accum_final_bytes)!
}
