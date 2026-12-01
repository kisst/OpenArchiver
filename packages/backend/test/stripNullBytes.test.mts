/**
 * Unit test for the NUL-byte helpers. Runs against the compiled backend (`pnpm build` first):
 *
 *   node --test test/stripNullBytes.test.mts
 */
import { test, describe } from 'node:test';
import assert from 'node:assert/strict';
import { stripNullBytes, toStorableTextOrEmpty } from '../dist/helpers/stripNullBytes.js';

describe('stripNullBytes', () => {
	test('removes NUL characters', () => {
		assert.equal(stripNullBytes('Subject\0'), 'Subject');
	});
});

describe('toStorableTextOrEmpty', () => {
	test('removes NUL characters from a string', () => {
		assert.equal(toStorableTextOrEmpty('text/\0calendar'), 'text/calendar');
	});

	test('replaces an unpaired surrogate', () => {
		assert.equal(toStorableTextOrEmpty('a\ud83d'), 'a\ufffd');
	});

	// mailparser returns `contentType: false` for "Content-Type: ; name=..." (#509).
	for (const value of [false, undefined, null, 0]) {
		test(`returns an empty string for ${String(value)}`, () => {
			assert.equal(toStorableTextOrEmpty(value), '');
		});
	}
});
