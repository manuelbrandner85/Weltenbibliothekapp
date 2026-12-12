// Run: node --test workers/chat-media.test.mjs
import assert from 'node:assert/strict';
import { test } from 'node:test';
import { chatMessageType } from './src/lib/chat-media.js';

test('voice messages are stored as voice, whatever name the app uses', () => {
  assert.equal(chatMessageType('voice'), 'voice');
  assert.equal(chatMessageType('audio'), 'voice');
  assert.equal(chatMessageType('Voice'), 'voice');
});

test('other media types keep their type, unknown ones become text', () => {
  assert.equal(chatMessageType('image'), 'image');
  assert.equal(chatMessageType('file'), 'file');
  assert.equal(chatMessageType(undefined), 'text');
  assert.equal(chatMessageType('video'), 'text');
});
