'use strict';
// Consume stdin without retaining prompts, tool arguments or model responses.
const fs = require('node:fs');
const path = require('node:path');
process.stdin.on('end', () => {
  try {
    const event = process.argv[2];
    if (!['model', 'tool'].includes(event)) return;
    const now = new Date();
    const day = [now.getFullYear(), now.getMonth()+1, now.getDate()]
      .map(value => String(value).padStart(2, '0')).join('-');
    const folder = path.join(process.env.LOCALAPPDATA, 'EinkDisplay', 'antigravity');
    fs.mkdirSync(folder, {recursive:true});
    fs.appendFileSync(path.join(folder, day + '.csv'), Math.floor(now.getTime()/1000) + ',' + event + '\n');
  } catch {
    process.stderr.write('Pico display could not record activity.\n');
  }
});
process.stdin.resume();
