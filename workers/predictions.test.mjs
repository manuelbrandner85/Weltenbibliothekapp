// Run: node --test workers/predictions.test.mjs
import assert from 'node:assert/strict';
import { test } from 'node:test';
import { handlePredictionRoutes, parseOutcomeBody } from './src/routes/predictions.js';
import { NO_MATCH } from './src/lib/dispatch.js';

const now = new Date('2026-12-19T10:00:00Z');

test('valid verdict becomes a row with time and admin', () => {
  const { row, error } = parseOutcomeBody({
    predictionId: 'brics-currency',
    outcome: 'nicht_eingetreten',
    evidenceText: 'Bis Ende 2025 keine gemeinsame Waehrung.',
    evidenceUrl: 'https://example.org/brics',
  }, 'Weltenbibliothek', now);
  assert.equal(error, undefined);
  assert.equal(row.prediction_id, 'brics-currency');
  assert.equal(row.outcome, 'nicht_eingetreten');
  assert.equal(row.verified_at, now.toISOString());
  assert.equal(row.verified_by, 'Weltenbibliothek');
});

test('reopening clears the verified time and needs no reason', () => {
  const { row } = parseOutcomeBody({ predictionId: 'euro-krise-2', outcome: 'offen' }, 'a', now);
  assert.equal(row.verified_at, null);
  assert.equal(row.evidence_text, null);
});

test('bad input is rejected', () => {
  assert.ok(parseOutcomeBody(null, 'a').error);
  assert.ok(parseOutcomeBody({ predictionId: 'X;drop', outcome: 'eingetreten', evidenceText: 'x' }, 'a').error);
  assert.ok(parseOutcomeBody({ predictionId: 'ki-arbeitsmarkt', outcome: 'vielleicht', evidenceText: 'x' }, 'a').error);
  assert.ok(parseOutcomeBody({ predictionId: 'ki-arbeitsmarkt', outcome: 'eingetreten' }, 'a').error, 'verdict without reason');
  assert.ok(parseOutcomeBody({ predictionId: 'ki-arbeitsmarkt', outcome: 'teilweise', evidenceUrl: 'javascript:alert(1)' }, 'a').error);
  assert.ok(parseOutcomeBody({ predictionId: 'ki-arbeitsmarkt', outcome: 'teilweise', evidenceText: 'x'.repeat(1001) }, 'a').error);
});

test('route needs admin auth and POST', async () => {
  const env = { ADMIN_AUTH_SECRET: 's', SUPABASE_URL: 'https://x', SUPABASE_SERVICE_ROLE_KEY: 'k' };
  const other = await handlePredictionRoutes(new Request('https://w/api/other'), env, null, null, '/api/other', 'GET');
  assert.equal(other, NO_MATCH);
  const get = await handlePredictionRoutes(new Request('https://w/api/predictions/outcome'), env, null, null, '/api/predictions/outcome', 'GET');
  assert.equal(get.status, 405);
  const req = new Request('https://w/api/predictions/outcome', {
    method: 'POST',
    body: JSON.stringify({ predictionId: 'brics-currency', outcome: 'offen' }),
  });
  const res = await handlePredictionRoutes(req, env, null, null, '/api/predictions/outcome', 'POST');
  assert.equal(res.status, 403);
});
