// POST /api/devices/register -- which phone gets the messages of a person.
// Body: { fcm_token, platform: 'android'|'ios'|'web', app_version?, device_model? }
// One token is one device: a new sign-in on the phone moves it to that person.
import { resolveActor } from '../lib/actor.js';
import { NO_MATCH } from '../lib/dispatch.js';
import { SUPABASE_URL, errorResponse, jsonResponse } from '../lib/http.js';

export const DEVICES_PATH = '/api/devices/register';

const text = (v, n) => (typeof v === 'string' && v.trim() ? v.trim().slice(0, n) : null);

export async function handleDeviceRoutes(request, env, ctx, url, path, method, { whoIs = resolveActor } = {}) {
  if (path !== DEVICES_PATH || method !== 'POST') return NO_MATCH;
  const actor = await whoIs(request, env);
  if (!actor) return errorResponse('Bitte melde dich neu an, dann klappen Benachrichtigungen.', 401, 'auth_required');

  const body = await request.json().catch(() => null);
  const fcmToken = text(body?.fcm_token, 4096);
  if (!fcmToken) return errorResponse('fcm_token fehlt', 400);
  const platform = String(body?.platform || '').toLowerCase();
  if (!['android', 'ios', 'web'].includes(platform)) {
    return errorResponse('platform muss android|ios|web sein', 400);
  }
  // Without a saved profile there is nothing to attach the phone to yet; the
  // subscription in push_subscriptions covers the device sign-in.
  if (!actor.profileId) return jsonResponse({ success: false, reason: 'no_profile' });

  try {
    const key = env.SUPABASE_SERVICE_ROLE_KEY || '';
    const r = await fetch(`${SUPABASE_URL}/rest/v1/user_devices?on_conflict=fcm_token`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        apikey: key,
        Authorization: `Bearer ${key}`,
        Prefer: 'resolution=merge-duplicates,return=minimal',
      },
      body: JSON.stringify({
        fcm_token: fcmToken,
        profile_id: actor.profileId,
        legacy_user_id: actor.profile?.legacy_user_id || null,
        platform,
        app_version: text(body.app_version, 40),
        device_model: text(body.device_model, 120),
        last_seen_at: new Date().toISOString(),
      }),
      signal: AbortSignal.timeout(8000),
    });
    if (!r.ok) {
      console.warn('devices/register:', r.status);
      return errorResponse('Das Gerät konnte gerade nicht angemeldet werden.', 502);
    }
    return jsonResponse({ success: true });
  } catch (e) {
    console.warn('devices/register:', e.message);
    return errorResponse('Das Gerät konnte gerade nicht angemeldet werden.', 502);
  }
}
