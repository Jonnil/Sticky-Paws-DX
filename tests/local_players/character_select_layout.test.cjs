// Exercise the real character-select layout with simulated input devices.
// GameMaker runtime and physical controller checks are still required.
const { test } = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');

function portraitRefreshFixture() {
  let gml = fs.readFileSync(path.join(__dirname, '../../scripts/scr_change_character_portrait/scr_change_character_portrait.gml'), 'utf8');
  // Translate GML's multiline if syntax and region directives for the JS VM.
  const lines = gml.split(/\r?\n/);
  const adapted = [];
  for (let i = 0; i < lines.length; i++) {
    if (/^\s*#(?:end)?region\b/.test(lines[i])) continue;
    const start = lines[i].match(/^(\s*)if \((.*)\)\s*$/);
    if (start && /^\s*(?:&&|\|\|)/.test(lines[i + 1] || '')) {
      let condition = start[2];
      while (/^\s*(?:&&|\|\|)/.test(lines[i + 1] || '')) condition += ' ' + lines[++i].trim();
      adapted.push(start[1] + 'if (' + condition + ')');
    } else adapted.push(lines[i]);
  }
  gml = adapted.join('\n');
  const slots = fn => Array.from({length: 9}, (_, i) => fn(i));
  const deleted = [];
  const c = {
    global: {max_players: 8, all_loaded_characters: ['sticky', 'catlyn'],
      character_index: Array(8).fill(0), skin_for_player: slots(() => 1),
      voicepack_for_player: slots(() => 0), sprite_select_player: slots(i => `old-${i}`),
      sprite_player_stand: slots(i => `stand-${i}`)},
    character_folder: slots(() => ''), skin_folder: '/', game_save_id: 'save/',
    character_portrait_for_player_dir_exists_1: slots(() => false),
    character_portrait_for_player_dir_exists_2: slots(() => false),
    character_portrait_for_player_dir_exists_3: slots(() => false),
    character_portrait_for_player_dir_exists_4: slots(() => false),
    xx_delay: slots(() => 0), xx: slots(() => 0), player_display_x: slots(i => i * 100),
    spr_noone: -4, string: String, ds_list_find_value: (list, i) => list[i],
    file_exists: filename => /(?:character_config\.ini|\/skin1\/mask\.png)$/.test(filename),
    scr_delete_sprite_properly: sprite => deleted.push(sprite),
    scr_initialize_character_sprite: (name, previous, folder) => `${folder}:${c.skin_folder}:${name}`,
    ini_open: () => {}, ini_close: () => {}, scr_save_ini_open: () => {}, ini_write_real: () => {},
    deleted
  };
  vm.createContext(c);
  vm.runInContext(gml, c);
  return c;
}

test('portrait refresh scopes navigation to one player and retains full refresh', () => {
  const c = portraitRefreshFixture();
  c.xx_delay[3] = 1;
  c.xx_delay[5] = -1;
  c.scr_change_character_portrait(3);
  assert.deepEqual(c.deleted, ['old-3']);
  assert.equal(c.global.sprite_select_player[5], 'old-5');
  assert.equal(c.xx[3], 332);
  assert.equal(c.xx_delay[5], -1, 'another seat keeps its pending animation');
  c.scr_change_character_portrait(5);
  assert.deepEqual(c.deleted, ['old-3', 'old-5']);
  assert.equal(c.xx[5], 468);
  c.deleted.length = 0;
  c.scr_change_character_portrait();
  assert.equal(c.deleted.length, 8, 'initialization still refreshes every seat');
  const navigation = fs.readFileSync(path.join(__dirname, '../../scripts/scr_character_select_player_navigation/scr_character_select_player_navigation.gml'), 'utf8');
  const playerStep = fs.readFileSync(path.join(__dirname, '../../scripts/scr_character_portrait_for_player_step/scr_character_portrait_for_player_step.gml'), 'utf8');
  assert.equal((navigation.match(/scr_change_character_portrait\(what_player\)/g) || []).length, 2);
  assert.equal((playerStep.match(/scr_change_character_portrait\(what_player\)/g) || []).length, 4);
});

test('missing skin fallback refreshes only the changed player', () => {
  const c = portraitRefreshFixture();
  c.global.skin_for_player[3] = 3;
  c.global.skin_for_player[5] = 3;
  c.scr_change_character_portrait(3);
  assert.equal(c.global.skin_for_player[3], 1);
  assert.equal(c.global.skin_for_player[5], 3, 'another player is not changed by recursion');
  assert.equal(c.global.sprite_select_player[5], 'old-5');
  assert.equal(c.deleted.length, 2, 'only player 3 sprites were replaced');
});

const source = fs.readFileSync(path.join(__dirname, '../../scripts/scr_character_portrait_for_player_step/scr_character_portrait_for_player_step.gml'), 'utf8');
const start = source.indexOf('function scr_character_select_layout()');
const end = source.indexOf('\n/* Use the displayed arrow', start);
assert.ok(start >= 0 && end > start, 'character-select layout must be available');

function fixture() {
  const keyboard = Array.from({ length: 9 }, () => [[], [0], [0]]);
  const connected = new Set();
  const context = {
    global: {
      max_players: 8, enable_keyboard_and_mouse_settings: true,
      character_select_show_all_slots: false, player_: [keyboard],
      player_slot: [-1, 0, 1, 2, 3, 4, 5, 6, 7],
      what_controller_sprites_to_use: Array(9).fill(1)
    },
    inp: { key: 0 }, action: { accept: 0 },
    player_accept_selection: Array(9).fill(-1),
    player_automatically_join: Array(9).fill(false),
    player_display_x: Array(9).fill(0), player_scale: Array(9).fill(0),
    array_create: (length, value) => Array(length).fill(value),
    display_get_gui_width: () => 640,
    display_get_gui_height: () => 1080,
    scr_device_is_connected: port => {
      assert.ok(port >= 0, 'unassigned ports must not be queried');
      return connected.has(port);
    },
    max: Math.max, min: Math.min, ceil: Math.ceil, floor: Math.floor,
    sprite_exists: () => true, sprite_get_width: () => 64,
    sprite_get_height: () => 64, sprite_get_xoffset: () => 32,
    sprite_get_yoffset: () => 32,
    spr_select_character_background: 1, spr_keyboard_keys: 1,
    spr_keyboard_keys_none: 1
  };
  vm.createContext(context);
  vm.runInContext(source.slice(start, end).replace(/\bmod\b/g, '%'), context);
  function visible(expected) {
    context.scr_character_select_layout();
    const actual = Array.from(context.character_select_visible, (shown, player) => shown ? player : 0).filter(Boolean);
    assert.deepEqual(actual, expected);
    assert.equal(context.character_select_visible_count, expected.length);
    const width = 640 / expected.length;
    expected.forEach((player, index) => {
      assert.equal(context.player_display_x[player], (index + 0.5) * width - 320);
      assert.ok(context.player_action_halfwidth * 2 <= width);
      assert.ok(context.arrow_offset + context.arrow_hit_radius <= width / 2);
    });
  }
  return { context, keyboard, connected, visible };
}

test('filtered layout starts with player one, then responds to four connected controllers', () => {
  const f = fixture();
  f.visible([1]);
  for (const port of [0, 1, 2, 3]) f.connected.add(port);
  f.visible([1, 2, 3, 4]);
});

test('all slots displays eight seats with bounded columns', () => {
  const f = fixture();
  f.context.global.character_select_show_all_slots = true;
  f.visible([1, 2, 3, 4, 5, 6, 7, 8]);
});

test('joined players remain visible after disconnect while unused seats hide', () => {
  const f = fixture();
  f.connected.add(3);
  f.visible([1, 4]);
  f.context.player_accept_selection[4] = 0;
  f.connected.clear();
  f.visible([1, 4]);
  f.context.player_accept_selection[4] = -1;
  f.visible([1]);
});

test('assigned Accept keys make keyboard seats visible', () => {
  const f = fixture();
  f.keyboard[6][1][0] = 65;
  f.keyboard[7][2][0] = 66;
  f.visible([1, 6, 7]);
  f.context.global.enable_keyboard_and_mouse_settings = false;
  f.visible([1]);
});

test('unbound or invalid Accept keys do not expose seats', () => {
  const f = fixture();
  f.keyboard[2][1][0] = -4;
  f.keyboard[3][1][0] = 0;
  f.keyboard[4][1][0] = 256;
  f.visible([1]);
});

test('automatic joins stay visible and unassigned ports are not queried', () => {
  const f = fixture();
  f.context.global.player_slot[7] = -1;
  f.context.player_automatically_join[7] = true;
  f.visible([1, 7]);
});

test('compact selection uses ordered rows with separate action, arrow and name targets', () => {
  for (const [width, height] of [[288, 162], [480, 270], [960, 540], [1024, 576], [1200, 675]]) {
    for (const count of [1, 2, 4, 5, 8]) {
      const f = fixture();
      f.context.display_get_gui_width = () => width;
      f.context.display_get_gui_height = () => height;
      f.context.global.max_players = count;
      f.context.global.character_select_show_all_slots = true;
      f.context.scr_character_select_layout();
      const c = f.context;
      assert.equal(c.character_select_visible_count, count);
      const rows = count > 4 ? 2 : 1;
      const columns = Math.ceil(count / rows);
      for (let p = 1; p <= count; p++) {
        const row = Math.floor((p - 1) / columns);
        const col = (p - 1) % columns;
        assert.ok(Math.abs(c.player_display_x[p] - ((col + 0.5) * width / columns - width * 0.5)) < 1e-9);
        assert.equal(c.player_display_y[p], 42 + (row + 0.23) * c.character_select_row_height);
        const top = 42 + row * c.character_select_row_height;
        const action = c.player_display_y[p] + c.character_select_action_y;
        const skin = c.player_display_y[p] + c.character_select_row_height * 0.32;
        const voice = c.player_display_y[p] + c.character_select_row_height * 0.47;
        const name = c.player_display_y[p] + c.character_select_row_height * 0.65;
        assert.ok(action - c.character_select_action_halfheight > top);
        assert.ok(action + c.character_select_action_halfheight < skin - c.arrow_hit_radius);
        assert.ok(skin + c.arrow_hit_radius < voice - c.arrow_hit_radius);
        assert.ok(voice + c.arrow_hit_radius < name - c.character_select_name_halfheight);
        assert.ok(name + c.character_select_name_halfheight < top + c.character_select_row_height);
        assert.ok(c.arrow_offset + c.arrow_hit_radius <= c.character_select_column_width / 2);
      }
    }
  }
});

test('compact hit targets use the same seat positions as the rendered controls', () => {
  const draw = fs.readFileSync(path.join(__dirname, '../../scripts/scr_character_portrait_for_player_draw/scr_character_portrait_for_player_draw.gml'), 'utf8');
  const step = fs.readFileSync(path.join(__dirname, '../../scripts/scr_character_portrait_for_player_step/scr_character_portrait_for_player_step.gml'), 'utf8');
  const menu = fs.readFileSync(path.join(__dirname, '../../scripts/scr_character_select_menu_step/scr_character_select_menu_step.gml'), 'utf8');
  const nav = fs.readFileSync(path.join(__dirname, '../../scripts/scr_character_select_player_navigation/scr_character_select_player_navigation.gml'), 'utf8');
  for (const text of [draw, step]) {
    assert.match(text, /player_display_y\[what_player\] \* 2/);
    assert.match(text, /character_select_action_y - character_select_action_halfheight/);
    assert.match(text, /character_select_row_height \* 0\.65 : name_y/);
  }
  assert.match(menu, /player_display_y\[i\] \+ character_select_action_y - character_select_action_halfheight/);
  assert.match(nav, /character_select_row_height \* 0\.65 : name_y\) - character_select_name_halfheight/);
});

test('compact toolbar supports horizontal and vertical navigation', () => {
  const menu = fs.readFileSync(path.join(__dirname, '../../scripts/scr_character_select_menu_step/scr_character_select_menu_step.gml'), 'utf8');
  const start = menu.indexOf('#region /* The buttons in the top left corner of character select screen */');
  const end = menu.indexOf('#endregion /* The buttons in the top left corner of character select screen END */', start);
  const toolbar = menu.slice(start, end);
  assert.match(toolbar, /select_menu_up \|\| \(character_select_compact && select_menu_left\)/);
  assert.match(toolbar, /select_menu_down \|\| \(character_select_compact && select_menu_right\)/);
  const button = fs.readFileSync(path.join(__dirname, '../../scripts/draw_menu_button/draw_menu_button.gml'), 'utf8');
  assert.match(button, /cursor_inside \? 8 : -24/);
  assert.match(button, /cursor_inside \? -8 : 24/);
});

test('ready button and owner caption do not cover the editable names', () => {
  const menu = fs.readFileSync(path.join(__dirname, '../../scripts/scr_character_select_menu_step/scr_character_select_menu_step.gml'), 'utf8');
  const region = menu.indexOf('#region /* Lerp Play the game text */');
  const start = menu.indexOf('if (!character_select_compact)', region);
  const open = menu.indexOf('{', start);
  assert.ok(region >= 0 && start > region && open > start);
  let depth = 1, end = open + 1;
  while (depth && end < menu.length) {
    if (menu[end] === '{') depth++;
    if (menu[end] === '}') depth--;
    end++;
  }
  assert.equal(depth, 0);
  for (const height of [720, 740, 750, 800, 816, 900, 930, 1080]) {
    const c = { character_select_compact: false, get_window_height: height, name_y: 292,
      character_select_name_halfheight: 16, character_select_play_halfheight: 32,
      play_the_game_text_y: height - 125, character_select_play_show_owner: true };
    vm.runInNewContext(menu.slice(start, end), c);
    const nameTop = height * 0.5 + 292 - 16;
    const nameBottom = height * 0.5 + 292 + 16;
    assert.ok(c.play_the_game_text_y + 32 <= nameTop || c.play_the_game_text_y - 32 >= nameBottom);
    if (c.character_select_play_show_owner) {
      assert.ok(c.play_the_game_text_y + 64 <= nameTop || c.play_the_game_text_y + 32 >= nameBottom);
      assert.ok(c.play_the_game_text_y + 64 <= height);
    }
    if (height === 1080) assert.equal(c.play_the_game_text_y, 955);
  }
});

test('name dialog keeps long input and both mouse buttons inside a narrow GUI', () => {
  const dialog = fs.readFileSync(path.join(__dirname, '../../scripts/scr_draw_name_input_screen/scr_draw_name_input_screen.gml'), 'utf8');
  const start = dialog.indexOf('var name_gui_width =');
  const end = dialog.indexOf('/* Opaque transparent black rectangle', start);
  assert.ok(start >= 0 && end > start);
  const marginStart = dialog.indexOf('var name_dialog_margin =', end);
  const marginEnd = dialog.indexOf('#endregion /* Never draw x', marginStart);
  assert.ok(marginStart >= 0 && marginEnd > marginStart);
  for (const [guiWidth, guiHeight] of [[288, 162], [480, 270], [1200, 675]]) {
    for (const textWidth of [0, 150, 1000, 5000]) {
      const c = { display_get_gui_width: () => guiWidth, display_get_gui_height: () => guiHeight,
        device_mouse_x_to_gui: () => 0, device_mouse_y_to_gui: () => 0,
        min: Math.min, max: Math.max, global: { default_text_size: 1 }, keyboard_string: 'x',
        string: String, string_width: () => 10, string_width_ext: () => textWidth,
        string_height_ext: () => 28, xx: guiWidth - 1,
        clamp: (v, lo, hi) => Math.min(hi, Math.max(lo, v)) };
      vm.runInNewContext(dialog.slice(start, end) + dialog.slice(marginStart, marginEnd), c);
      assert.ok(c.xx - c.width >= 0 && c.xx + c.width <= guiWidth);
      assert.ok(c.xx + c.buttons_x >= 0 && c.xx + c.buttons_x + c.name_button_width <= guiWidth);
      assert.ok((textWidth + 10) * c.name_text_scale <= c.width * 2 - 8 + 1e-9);
      assert.ok(guiHeight >= 16 + 96 + 42, 'both 42-high buttons fit below the field');
    }
  }
  assert.match(dialog, /buttons_x \+ name_button_width, yy \+ buttons_ok_y \+ 41/);
  assert.match(dialog, /buttons_x \+ name_button_width, yy \+ buttons_cancel_y \+ 41/);
  assert.match(dialog, /yy = clamp\(yy, 16, max\(16, name_gui_height - 139\)\)/);
});

test('translated join labels and their glyphs fit in each seat', () => {
  const draw = fs.readFileSync(path.join(__dirname, '../../scripts/scr_character_select_menu_draw/scr_character_select_menu_draw.gml'), 'utf8');
  const start = draw.indexOf('var player_join_halfwidth =');
  const end = draw.indexOf('if (!character_select_compact && i % 2 == 0)', start);
  assert.ok(start >= 0 && end > start);
  const layout = draw.slice(start, end);
  for (const width of [480, 960, 1024, 1280, 1920]) {
    for (const count of [1, 2, 4, 8]) {
      for (const labelWidth of [60, 180, 400, 800]) {
        const c = { max: Math.max, min: Math.min, get_window_width: width,
          character_select_visible_count: count, player_prompt_glyph_extent: 48,
          character_select_column_width: width / count, character_select_compact: false,
          character_select_row_height: 1080,
          global: { default_text_size: 1 }, player_join_text_size: 1, i: 8,
          l10n_text: () => 'translated label', string: String, string_width: () => labelWidth,
          string_height: () => 30 };
        vm.runInNewContext(layout, c);
        const { player_join_halfwidth: half, player_join_scale: scale } = c;
        assert.ok((labelWidth - 60) * scale <= half + 1e-9);
        assert.ok((90 + 48 * 0.5) * scale <= half + 1e-9);
      }
    }
  }
});

test('name selection uses the same bounded width as the drawn name box', () => {
  const navigation = fs.readFileSync(path.join(__dirname, '../../scripts/scr_character_select_player_navigation/scr_character_select_player_navigation.gml'), 'utf8');
  const region = navigation.slice(navigation.indexOf('#region /* Click on name to input name */'), navigation.indexOf('#endregion /* Click on name to input name END */'));
  assert.match(region, /player_display_x\[what_player\] - player_name_halfwidth/);
  assert.match(region, /player_display_x\[what_player\] \+ player_name_halfwidth/);
});

function joinFixture(delay = 0, joystickDelay = 0) {
  const step = fs.readFileSync(path.join(__dirname, '../../scripts/scr_character_select_menu_step/scr_character_select_menu_step.gml'), 'utf8').replace(/\r\n/g, '\n');
  const start = step.indexOf('#region /* Player Join */');
  const end = step.indexOf('#endregion /* Player Join END */', start);
  assert.ok(start >= 0 && end > start);
  const join = step.slice(start, end).replace(/^\s*#region.*$/gm, '')
    .replace('if (player_key_a_pressed[i] || i == 1 && keyboard_check_pressed(vk_space))\n\t\t\t\t\t|| (player_automatically_join[i])',
      'if ((player_key_a_pressed[i] || i == 1 && keyboard_check_pressed(vk_space)) || (player_automatically_join[i]))');
  let refreshes = 0;
  const context = {
    global: { max_players: 8, character_index: Array(8).fill(0), all_loaded_characters: 1 },
    player_accept_selection: Array(9).fill(-1), player_automatically_join: Array(9).fill(false),
    player_key_a_pressed: Array(9).fill(false), player_menu: Array(9).fill('select_character'),
    menu_delay: delay, menu_joystick_delay: joystickDelay, menu: 'select_character', vk_space: 32,
    select_header_accept: false, select_header_owner: 1,
    scr_character_select_separate_header_focused: () => false,
    keyboard_check_pressed: () => false, ds_list_size: () => 2,
    clamp: (x, lo, hi) => Math.min(hi, Math.max(lo, x)),
    scr_change_character_portrait: () => { refreshes++; }
  };
  return { context, run() { vm.runInNewContext(join, context); }, refreshes: () => refreshes };
}

test('simultaneous join presses are accepted together and portraits refresh once', () => {
  const f = joinFixture();
  f.context.player_key_a_pressed[2] = true;
  f.context.player_key_a_pressed[8] = true;
  f.run();
  assert.equal(f.context.player_accept_selection[2], 0);
  assert.equal(f.context.player_accept_selection[8], 0);
  assert.equal(f.context.player_accept_selection[3], -1);
  assert.equal(f.context.menu_delay, 3);
  assert.equal(f.refreshes(), 1);
});

test('the existing menu delay still blocks every simultaneous join', () => {
  for (const [delay, joystickDelay] of [[1, 0], [0, 1]]) {
    const f = joinFixture(delay, joystickDelay);
    f.context.player_key_a_pressed[2] = true;
    f.context.player_automatically_join[8] = true;
    f.run();
    assert.equal(f.context.player_accept_selection[2], -1);
    assert.equal(f.context.player_accept_selection[8], -1);
    assert.equal(f.refreshes(), 0);
  }
});

function selectionFixture() {
  const step = fs.readFileSync(path.join(__dirname, '../../scripts/scr_character_select_menu_step/scr_character_select_menu_step.gml'), 'utf8').replace(/\r\n/g, '\n');
  const start = step.indexOf('#region /* Select the character */');
  const end = step.indexOf('#endregion /* Select the character END */', start);
  assert.ok(start >= 0 && end > start);
  let selection = step.slice(start, end);
  // This fixture isolates simultaneous keyboard acceptance from audio and pointer handling.
  selection = selection.replace(/#region \/\* When selecting character, make the character say their own name \*\/[\s\S]*?#endregion \/\* When selecting character, make the character say their own name END \*\//, '')
    .replace(/^\s*#region.*$/gm, '')
    .replace(/if \(player_key_a_pressed\[i\][\s\S]*?&& \(mouse_check_button_released\(mb_left\)\)/, 'if (player_key_a_pressed[i])')
    .replace(/if \(player_accept_selection\[i\] == 0\)\s*&& \(selection_input_ready\)/, 'if (player_accept_selection[i] == 0 && selection_input_ready)');
  const context = {
    global: { max_players: 8, player_can_play: Array(9).fill(false) },
    player_accept_selection: Array(9).fill(0), player_automatically_join: Array(9).fill(false),
    player_key_a_pressed: Array(9).fill(false), player_menu: Array(9).fill('select_character'),
    menu_delay: 0, menu_joystick_delay: 0, menu: 'select_character',
    select_header_accept: false, select_header_owner: 1,
    scr_character_select_separate_header_focused: () => false
  };
  return {context, run() { vm.runInNewContext(selection, context); }};
}

test('simultaneous players can confirm their selections', () => {
  const f = selectionFixture();
  const context = f.context;
  context.player_key_a_pressed[2] = true;
  context.player_key_a_pressed[8] = true;
  f.run();
  assert.equal(context.player_accept_selection[2], 1);
  assert.equal(context.player_accept_selection[8], 1);
  assert.equal(context.global.player_can_play[2], true);
  assert.equal(context.global.player_can_play[8], true);
});

test('pause owner Accept reaches the shared header while another player confirms', () => {
  const f = selectionFixture();
  f.context.select_header_owner = 2;
  f.context.select_header_accept = true;
  f.context.menu = 'manage_character';
  f.context.player_key_a_pressed[2] = true;
  f.context.player_key_a_pressed[8] = true;
  f.run();
  assert.equal(f.context.player_accept_selection[2], 0);
  assert.equal(f.context.player_accept_selection[8], 1);
  assert.equal(f.context.menu, 'manage_character');
  assert.equal(f.context.menu_delay, 0);
});

test('pause owner Accept reaches the shared header while another player joins', () => {
  const f = joinFixture();
  f.context.select_header_owner = 2;
  f.context.select_header_accept = true;
  f.context.menu = 'manage_character';
  f.context.player_key_a_pressed[2] = true;
  f.context.player_key_a_pressed[1] = true;
  f.run();
  assert.equal(f.context.player_accept_selection[2], -1);
  assert.equal(f.context.player_accept_selection[1], 0);
  assert.equal(f.context.menu, 'manage_character');
  assert.equal(f.context.menu_delay, 0);
  assert.equal(f.refreshes(), 1);
});

test('shared Back belongs to the pause owner while mouse and Escape remain available', () => {
  const step = fs.readFileSync(path.join(__dirname, '../../scripts/scr_character_select_menu_step/scr_character_select_menu_step.gml'), 'utf8').replace(/\r\n/g, '\n');
  const start = step.indexOf('if (player_key_b_pressed[select_header_owner])');
  const end = step.indexOf('\n\t\t\t{', start);
  assert.ok(start >= 0 && end > start);
  const condition = step.slice(start + 3, end);
  const context = {
    player_key_b_pressed: Array(9).fill(false), player_key_a_pressed: Array(9).fill(false),
    player_accept_selection: Array(9).fill(-1), select_header_owner: 2,
    select_header_accept: false, menu: 'back_from_character_select',
    mouse_get_x: 0, mouse_get_y: 0, character_select_compact: false, get_window_width: 800,
    point_in_rectangle: () => false, mouse_check_button_released: () => false, mb_left: 0
  };
  const triggered = () => vm.runInNewContext(condition, context);
  context.player_key_a_pressed[1] = true;
  context.player_key_b_pressed[1] = true;
  assert.equal(triggered(), false, 'P1 cannot control P2 shared Back');
  context.select_header_accept = true;
  assert.equal(triggered(), true, 'P2 accepts the focused Back button');
  context.select_header_accept = false;
  context.player_key_b_pressed[2] = true;
  assert.equal(triggered(), true, 'P2 Back, including Escape, leaves when unjoined');
  context.player_accept_selection[2] = 0;
  assert.equal(triggered(), false, 'a joined owner handles Back in their own seat');
  context.player_key_b_pressed[2] = false;
  context.point_in_rectangle = () => true;
  context.mouse_check_button_released = () => true;
  assert.equal(triggered(), true, 'mouse Back remains available');
});

test('P1 can confirm and join while P2 header focus remains on Manage', () => {
  const selection = selectionFixture();
  selection.context.menu = 'manage_character';
  selection.context.select_header_owner = 2;
  selection.context.scr_character_select_separate_header_focused = () => true;
  selection.context.player_key_a_pressed[1] = true;
  selection.run();
  assert.equal(selection.context.player_accept_selection[1], 1);
  assert.equal(selection.context.menu, 'manage_character');

  const join = joinFixture();
  join.context.menu = 'manage_character';
  join.context.select_header_owner = 2;
  join.context.scr_character_select_separate_header_focused = () => true;
  join.context.player_key_a_pressed[1] = true;
  join.run();
  assert.equal(join.context.player_accept_selection[1], 0);
  assert.equal(join.context.menu, 'manage_character');
});
