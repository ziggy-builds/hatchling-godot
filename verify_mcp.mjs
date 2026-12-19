import { spawn } from 'node:child_process';
const server = spawn('node', [process.env.HOME + '/workspace/godot/godot-mcp/build/index.js'], {
  env: { ...process.env, GODOT_PATH: process.env.HOME + '/workspace/godot/godot' }, stdio: ['pipe', 'pipe', 'pipe'] });
let buf = ''; const pending = new Map(); let id = 0;
server.stdout.on('data', d => { buf += d; let i;
  while ((i = buf.indexOf('\n')) >= 0) { const line = buf.slice(0, i); buf = buf.slice(i + 1);
    if (!line.trim()) continue;
    try { const m = JSON.parse(line); if (m.id && pending.has(m.id)) { pending.get(m.id)(m); pending.delete(m.id); } } catch {} } });
server.stderr.on('data', d => process.stderr.write('[server] ' + d));
const send = (method, params) => new Promise(res => { const myId = ++id; pending.set(myId, res);
  server.stdin.write(JSON.stringify({ jsonrpc: '2.0', id: myId, method, params }) + '\n'); });
const sleep = ms => new Promise(r => setTimeout(r, ms));
const timeout = setTimeout(() => { console.log('TIMEOUT'); server.kill(); process.exit(1); }, 180000);
await send('initialize', { protocolVersion: '2025-03-26', capabilities: {}, clientInfo: { name: 'hatchling-verify', version: '1.0' } });
server.stdin.write(JSON.stringify({ jsonrpc: '2.0', method: 'notifications/initialized', params: {} }) + '\n');
const proj = process.env.HOME + '/workspace/godot/hatchling-godot';
async function call(name, args) {
  const r = await send('tools/call', { name, arguments: args });
  const text = r.result?.content?.map(c => c.text ?? '').join('') ?? JSON.stringify(r.error ?? r);
  console.log('\n=== ' + name + ' isError=' + (r.result?.isError ?? false) + ' ===\n' + text.slice(0, 1200));
  return text;
}
await call('get_project_info', { projectPath: proj });
await call('validate_script', { projectPath: proj, scriptPath: 'scripts/main3d.gd' });
await call('validate_script', { projectPath: proj, scriptPath: 'scripts/overlay3d.gd' });
await call('run_project', { projectPath: proj, headless: true, waitForBridge: true });
await sleep(1500);
await call('game_eval', { code: 'var s = get_tree().current_scene\ns.start_game()\nreturn s.debug_state()' });
await sleep(3000);
await call('game_eval', { code: 'var s = get_tree().current_scene\nreturn s.debug_state()' });
await call('game_eval', { code: 'var s = get_tree().current_scene\nreturn s.debug_force_eat()' });
await call('game_eval', { code: 'var s = get_tree().current_scene\ns.day_t = 0.85\nreturn s.debug_state()' });
await call('game_eval', { code: 'var s = get_tree().current_scene\ns.debug_force_eat()\ns.debug_force_eat()\nreturn s.debug_state()' });
await call('game_eval', { code: 'var s = get_tree().current_scene\ns.day_t = 0.5\ns._update_sun()\nreturn s.debug_checks()' });
await call('game_eval', { code: 'var s = get_tree().current_scene\ns.hp = 0.05\ns.hunger = 0.0\ns._update_stats(1.0)\nvar dead_hp = s.hp\ns._respawn()\ns._update_camera(0.016)\nreturn {"dead_hp_clamped": dead_hp, "respawn_hp": s.hp, "player_pos": s.player_pos, "spawn_ground_h": s.height_at(24.0, 30.0), "cam_y": s.cam.position.y, "cam_ground_h": s.height_at(s.cam.position.x, s.cam.position.z), "checks": s.debug_checks()}' });
await call('get_debug_output', {});
await call('stop_project', {});
clearTimeout(timeout); server.kill(); process.exit(0);
