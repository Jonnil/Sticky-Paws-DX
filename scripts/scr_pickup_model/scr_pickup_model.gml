function scr_pickup_material(_name)
{
	switch (_name)
	{
		case "badge_rim": return make_colour_rgb(0, 0, 64);
		case "badge_side": return make_colour_rgb(233, 95, 183);
	}
	return c_white;
}

function scr_pickup_vertex(_buffer, _p, _n, _colour)
{
	vertex_position_3d(_buffer, _p[0], _p[1], _p[2]);
	vertex_normal(_buffer, _n[0], _n[1], _n[2]);
	vertex_colour(_buffer, _colour, 1);
	vertex_texcoord(_buffer, 0, 0);
}

function scr_pickup_triangle(_buffer, _a, _b, _c, _colour)
{
	var _u = [_b[0] - _a[0], _b[1] - _a[1], _b[2] - _a[2]];
	var _v = [_c[0] - _a[0], _c[1] - _a[1], _c[2] - _a[2]];
	var _n = [_u[1] * _v[2] - _u[2] * _v[1],
		_u[2] * _v[0] - _u[0] * _v[2], _u[0] * _v[1] - _u[1] * _v[0]];
	var _length = sqrt(sqr(_n[0]) + sqr(_n[1]) + sqr(_n[2]));
	if (_length <= 0.00001) return false;
	for (var _i = 0; _i < 3; ++_i) _n[_i] /= _length;
	scr_pickup_vertex(_buffer, _a, _n, _colour);
	scr_pickup_vertex(_buffer, _b, _n, _colour);
	scr_pickup_vertex(_buffer, _c, _n, _colour);
	return true;
}

/* Small OBJ subset: positive vertex indices, polygon fans, groups and colours */
function scr_pickup_obj_load(_path, _format)
{
	var _result = {parts: [], vertices: 0, triangles: 0, errors: 0};
	if (!file_exists(_path))
	{
		_result.errors += 1;
		show_debug_message("Model missing: " + _path);
		return _result;
	}
	var _positions = [];
	var _buffer = -1;
	var _group = "body";
	var _colour = c_white;
	var _file = file_text_open_read(_path);
	while (!file_text_eof(_file))
	{
		var _line = string_trim(file_text_read_string(_file));
		file_text_readln(_file);
		var _tokens = string_split(_line, " ", true);
		if (array_length(_tokens) == 0) continue;
		switch (_tokens[0])
		{
			case "v":
				if (array_length(_tokens) >= 4)
				{
					array_push(_positions, [real(_tokens[1]), real(_tokens[2]), real(_tokens[3])]);
				} else _result.errors += 1;
				break;
			case "g":
				if (_buffer != -1)
				{
					vertex_end(_buffer);
					vertex_freeze(_buffer);
					array_push(_result.parts, {name: _group, buffer: _buffer});
				}
				_group = _tokens[1];
				_buffer = vertex_create_buffer();
				vertex_begin(_buffer, _format);
				break;
			case "usemtl":
				_colour = scr_pickup_material(_tokens[1]);
				break;
			case "f":
				if (_buffer == -1)
				{
					_buffer = vertex_create_buffer();
					vertex_begin(_buffer, _format);
				}
				var _indices = [];
				for (var _i = 1; _i < array_length(_tokens); ++_i)
				{
					var _index = real(string_split(_tokens[_i], "/")[0]) - 1;
					if (_index < 0 || _index >= array_length(_positions))
					{
						_result.errors += 1;
					} else array_push(_indices, _index);
				}
				for (var _j = 1; _j + 1 < array_length(_indices); ++_j)
				{
					if (scr_pickup_triangle(_buffer, _positions[_indices[0]],
						_positions[_indices[_j]], _positions[_indices[_j + 1]], _colour))
						{
						_result.triangles += 1;
					} else _result.errors += 1;
				}
				break;
		}
	}
	file_text_close(_file);
	if (_buffer != -1)
	{
		vertex_end(_buffer);
		vertex_freeze(_buffer);
		array_push(_result.parts, {name: _group, buffer: _buffer});
	}
	_result.vertices = array_length(_positions);
	show_debug_message("OBJ: " + string(_result.vertices) + " vertices, "
		+ string(_result.triangles) + " triangles, " + string(_result.errors) + " errors");
	return _result;
}

function scr_pickup_model_create()
{
	if (!shader_is_compiled(shd_pickup_model) || !file_exists("pickup_double_jump.obj")) return false;
	vertex_format_begin();
	vertex_format_add_position_3d();
	vertex_format_add_normal();
	vertex_format_add_colour();
	vertex_format_add_texcoord();
	var _format = vertex_format_end();
	var _p =
	{
		model: scr_pickup_obj_load("pickup_double_jump.obj", _format),
		front: -1, back: -1, surface: -1, format: _format,
		cache_angle: undefined, renders: 0, rebuilds: 0,
		surface_size: 256, view_size: 72,
		textured_uniform: shader_get_uniform(shd_pickup_model, "u_Textured")
	};
	if (_p.model.errors > 0)
	{
		scr_pickup_model_free(_p);
		return false;
	}
	var _uv = sprite_get_uvs(spr_ability_double_jump, 0);
	var _left = _uv[4] - 32;
	var _right = _left + 64 * _uv[6];
	var _top = 32 - _uv[5];
	var _bottom = _top - 64 * _uv[7];
	for (var _side = 0; _side < 2; ++_side)
	{
		var _buffer = vertex_create_buffer();
		vertex_begin(_buffer, _format);
		var _depth = _side == 0 ? -3.1 : 3.1;
		var _normal = _side == 0 ? -1 : 1;
		var _u0 = _side == 0 ? _uv[0] : _uv[2];
		var _u1 = _side == 0 ? _uv[2] : _uv[0];
		var _vertices = [
			[_left,_depth,_bottom,_u0,_uv[3]], [_right,_depth,_bottom,_u1,_uv[3]],
			[_right,_depth,_top,_u1,_uv[1]], [_left,_depth,_top,_u0,_uv[1]]
		];
		var _order = [0,1,2,0,2,3];
		for (var _i = 0; _i < 6; ++_i)
		{
			var _v = _vertices[_order[_i]];
			vertex_position_3d(_buffer, _v[0], _v[1], _v[2]);
			vertex_normal(_buffer, 0, _normal, 0);
			vertex_colour(_buffer, c_white, 1);
			vertex_texcoord(_buffer, _v[3], _v[4]);
		}
		vertex_end(_buffer);
		vertex_freeze(_buffer);
		if (_side == 0) _p.front = _buffer; else _p.back = _buffer;
	}
	return _p;
}

function scr_pickup_model_free(_p)
{
	if (surface_exists(_p.surface)) surface_free(_p.surface);
	for (var _i = 0; _i < array_length(_p.model.parts); ++_i)
	{
		vertex_delete_buffer(_p.model.parts[_i].buffer);
	}
	if (_p.front != -1) vertex_delete_buffer(_p.front);
	if (_p.back != -1) vertex_delete_buffer(_p.back);
	vertex_format_delete(_p.format);
}

function scr_pickup_model_mesh(_p, _matrix)
{
	matrix_set(matrix_world, _matrix);
	gpu_push_state();
	gpu_set_blendenable(false);
	shader_set(shd_pickup_model);
	shader_set_uniform_f(_p.textured_uniform, 0);
	for (var _i = 0; _i < array_length(_p.model.parts); ++_i)
	{
		vertex_submit(_p.model.parts[_i].buffer, pr_trianglelist, -1);
	}
	/* Source-over keeps the solid backing opaque and preserves texture antialiasing */
	gpu_set_blendenable(true);
	gpu_set_blendmode(bm_normal);
	gpu_set_blendmode_ext_sepalpha(bm_src_alpha,bm_inv_src_alpha,bm_one,bm_inv_src_alpha);
	shader_set_uniform_f(_p.textured_uniform, 1);
	var _texture = sprite_get_texture(spr_ability_double_jump, 0);
	vertex_submit(_p.front, pr_trianglelist, _texture);
	vertex_submit(_p.back, pr_trianglelist, _texture);
	gpu_pop_state();
}

/* Render the real model offscreen, preserving the caller's complete draw context */
function scr_pickup_model_cache(_p, _angle)
{
	if (_p.cache_angle == _angle && surface_exists(_p.surface)) return true;
	if (!surface_exists(_p.surface))
	{
		_p.surface = surface_create(_p.surface_size, _p.surface_size);
		_p.cache_angle = undefined;
		_p.rebuilds += 1;
	}
	if (!surface_exists(_p.surface)) return false;
	var _world = matrix_get(matrix_world);
	var _view = matrix_get(matrix_view);
	var _projection = matrix_get(matrix_projection);
	var _shader = shader_current();
	gpu_push_state();
	if (surface_set_target(_p.surface))
	{
		draw_clear_alpha(c_black, 0);
		draw_clear_depth(1);
		gpu_set_ztestenable(true);
		gpu_set_zwriteenable(true);
		gpu_set_zfunc(cmpfunc_lessequal);
		gpu_set_cullmode(cull_noculling);
		gpu_set_texfilter(true);
		/* Faces accumulate premultiplied colour over transparent black */
		gpu_set_blendenable(false);
		matrix_set(matrix_view, matrix_build_lookat(0,-200,20, 0,0,0, 0,0,1));
		matrix_set(matrix_projection, matrix_build_projection_ortho(-_p.view_size,_p.view_size,1,500));
		scr_pickup_model_mesh(_p, matrix_build(0,0,0, 0,0,_angle, 1,1,1));
		surface_reset_target();
		_p.cache_angle = _angle;
		_p.renders += 1;
	}
	gpu_pop_state();
	if (_shader == -1) shader_reset(); else shader_set(_shader);
	matrix_set(matrix_world, _world);
	matrix_set(matrix_view, _view);
	matrix_set(matrix_projection, _projection);
	return _p.cache_angle == _angle;
}

/* World and GUI callers supply their own owner, clock and 2D position */
function scr_draw_pickup_badge(_owner, _time, _x, _y, _sx, _sy)
{
	if (is_undefined(_owner.pickup_model)) _owner.pickup_model = scr_pickup_model_create();
	var _p = _owner.pickup_model;
	if (is_struct(_p) && scr_pickup_model_cache(_p,(_time * 70) mod 360))
	{
		gpu_push_state();
		gpu_set_blendenable(true);
		gpu_set_blendmode(bm_normal);
		gpu_set_blendmode_ext_sepalpha(bm_one,bm_inv_src_alpha,bm_one,bm_inv_src_alpha);
		var _unit = _p.view_size / _p.surface_size;
		draw_surface_ext(_p.surface,_x - _p.view_size * _sx / 2,_y - _p.view_size * _sy / 2,
			_unit * _sx,_unit * _sy,0,c_white,1);
		gpu_pop_state();
	} else draw_sprite_ext(scr_ability_icon_sprite(),0,_x,_y,_sx,_sy,0,c_white,1);
}

/* The level camera owns one synchronized pose for every world pickup */
function scr_draw_pickup_model(_x, _y, _sx, _sy)
{
	var _owner = instance_find(obj_camera,0);
	var _time = _owner.pickup_model_time;
	scr_draw_pickup_badge(_owner,_time,_x,_y + sin(_time * 3) * 2,_sx,_sy);
}
