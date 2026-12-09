// Turns new records into notification text. Kept apart from index.js so it can be tested without Firebase.

/** The flag emoji for a two-letter country code, or a globe when unknown. */
function flag(code) {
  if (typeof code !== 'string' || !/^[A-Za-z]{2}$/.test(code)) return '🌐';
  return String.fromCodePoint(...[...code.toUpperCase()].map((c) => 0x1f1e6 + c.charCodeAt(0) - 65));
}

function place(record) {
  return [record.city, record.country].filter((part) => typeof part === 'string' && part).join(', ');
}

function shorten(text, limit) {
  const value = String(text || '').replace(/\s+/g, ' ').trim();
  return value.length <= limit ? value : `${value.slice(0, limit - 1)}…`;
}

/** @returns {{title: string, body: string, tag: string}} */
function leadMessage(id, lead) {
  const extras = [lead.need, lead.budget, lead.projectName && `about ${lead.projectName}`].filter(Boolean).join(' · ');
  return {
    title: `New request from ${shorten(lead.name, 60) || 'someone'}`,
    body: shorten([extras, lead.message].filter(Boolean).join(' — '), 180),
    tag: `lead-${id}`,
  };
}

function visitMessage(id, visit) {
  const where = place(visit);
  const who = where ? `Someone in ${where}` : 'Someone';
  return {
    title: `${flag(visit.countryCode)} New visitor`,
    body: visit.referrer ? `${who} came from ${visit.referrer}` : `${who} opened your site`,
    tag: `visit-${id}`,
  };
}

function projectViewMessage(id, view) {
  const where = place(view);
  return {
    title: `${flag(view.countryCode)} Project opened`,
    body: `${where ? `Someone in ${where}` : 'Someone'} opened ${view.projectName || view.projectId || 'a project'}`,
    tag: `view-${id}`,
  };
}

module.exports = { flag, leadMessage, visitMessage, projectViewMessage };
