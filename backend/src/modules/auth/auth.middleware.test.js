import test from 'node:test';
import assert from 'node:assert/strict';
import { requirePermission } from './auth.middleware.js';

function invoke(permissionCodes) {
  const request = {
    user: {
      permissions: permissionCodes.map((code) => ({ code })),
    },
  };
  const response = {
    statusCode: 200,
    payload: null,
    status(code) {
      this.statusCode = code;
      return this;
    },
    json(payload) {
      this.payload = payload;
      return this;
    },
  };
  let nextCalled = false;
  requirePermission('PAYMENT_CREATE')(request, response, () => {
    nextCalled = true;
  });
  return { response, nextCalled };
}

test('requirePermission allows a user with the exact permission', () => {
  const { response, nextCalled } = invoke(['PAYMENT_CREATE']);
  assert.equal(nextCalled, true);
  assert.equal(response.statusCode, 200);
  assert.equal(response.payload, null);
});

test('requirePermission denies a user without the required permission', () => {
  const { response, nextCalled } = invoke(['PAYMENT_VIEW']);
  assert.equal(nextCalled, false);
  assert.equal(response.statusCode, 403);
  assert.equal(response.payload.error.code, 'FORBIDDEN');
  assert.equal(response.payload.error.details.permission, 'PAYMENT_CREATE');
});

test('requirePermission denies unauthorised users with no permission list', () => {
  const response = {
    statusCode: 200,
    payload: null,
    status(code) { this.statusCode = code; return this; },
    json(payload) { this.payload = payload; return this; },
  };
  requirePermission('PACKING_ACTION')({ user: {} }, response, () => {
    throw new Error('next must not be called without permissions');
  });
  assert.equal(response.statusCode, 403);
  assert.equal(response.payload.error.details.permission, 'PACKING_ACTION');
});
