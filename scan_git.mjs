import { execSync } from 'child_process';
function sh(cmd) {
  try { return execSync(cmd, { encoding: 'utf8', stdio: ['ignore','pipe','pipe'] }); }
  catch (e) { return 'ERR: ' + (e.stdout||'') + (e.stderr||e.message); }
}
console.log('=== git status ===');
console.log(sh('git --no-pager status --short'));
console.log('=== git log -3 ===');
console.log(sh('git --no-pager log --oneline -3'));
