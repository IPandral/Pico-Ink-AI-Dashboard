'use strict';
const fs = require('node:fs');
const path = require('node:path');
let input = '';
process.stdin.setEncoding('utf8');
process.stdin.on('data', chunk => { input += chunk; });
process.stdin.on('end', () => {
  try {
    const total = JSON.parse(input).llm_response?.usageMetadata?.totalTokenCount;
    if (!Number.isSafeInteger(total) || total <= 0) return;
    const folder = path.join(process.env.LOCALAPPDATA, 'EinkDisplay', 'gemini');
    fs.mkdirSync(folder, {recursive:true});
    const now = new Date();
    const day = [now.getFullYear(), now.getMonth()+1, now.getDate()]
      .map(value => String(value).padStart(2, '0')).join('-');
    const file = path.join(folder, day + '.csv');
    fs.appendFileSync(file, Math.floor(now.getTime()/1000) + ',' + total + '\n');
  } catch {
    process.stderr.write('Pico display could not record Gemini usage.\n');
  } finally {
    process.stdout.write('{}\n');
  }
});
