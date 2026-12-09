const test = require('node:test');
const assert = require('node:assert');
const { flag, leadMessage, visitMessage, projectViewMessage } = require('../messages');

test('flags come from country codes', () => {
  assert.strictEqual(flag('EG'), '🇪🇬');
  assert.strictEqual(flag('sa'), '🇸🇦');
  assert.strictEqual(flag(''), '🌐');
  assert.strictEqual(flag(undefined), '🌐');
});

test('lead message names the sender and keeps it short', () => {
  const message = leadMessage('a1', { name: 'Sara', message: 'x'.repeat(500), need: 'Mobile app', projectName: 'KoraGoal' });
  assert.strictEqual(message.title, 'New request from Sara');
  assert.ok(message.body.startsWith('Mobile app · about KoraGoal — '));
  assert.ok(message.body.length <= 180);
  assert.strictEqual(message.tag, 'lead-a1');
});

test('visit and project view messages say where from', () => {
  assert.deepStrictEqual(visitMessage('v1', { countryCode: 'EG', country: 'Egypt', city: 'Cairo', referrer: 'linkedin.com' }), {
    title: '🇪🇬 New visitor',
    body: 'Someone in Cairo, Egypt came from linkedin.com',
    tag: 'visit-v1',
  });
  assert.strictEqual(visitMessage('v2', { countryCode: '' }).body, 'Someone opened your site');
  assert.strictEqual(projectViewMessage('p1', { country: 'Saudi Arabia', projectName: 'HostN' }).body, 'Someone in Saudi Arabia opened HostN');
});
