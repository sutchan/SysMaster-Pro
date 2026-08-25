const { spawn } = require('child_process');
const fs = require('fs');
const out = fs.openSync('analyze_out.txt', 'w');
const err = fs.openSync('analyze_err.txt', 'w');
const p = spawn('cmd.exe', ['/c', '"E:\\Program Files\\Flutter\\bin\\flutter.bat" analyze'], {
  cwd: 'e:/Github/SysMaster-Pro',
  stdio: ['ignore', out, err],
  windowsHide: true,
  shell: true,
});
p.on('exit', (code) => {
  fs.writeFileSync('analyze_exit.txt', String(code));
});
