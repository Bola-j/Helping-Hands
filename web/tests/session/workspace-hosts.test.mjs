import test from 'node:test';
import assert from 'node:assert/strict';
import { WORKSPACES, hasWorkspaceRole, workspaceForPath, workspaceFromHostname, workspaceHostUrl } from '../../src/navigation/workspaces.js';

test('recognizes only the three named presentation hosts', () => {
  assert.equal(workspaceFromHostname('admin.example.test'), 'admin');
  assert.equal(workspaceFromHostname('charity.localhost'), 'charity');
  assert.equal(workspaceFromHostname('requester.example.test'), 'requester');
  assert.equal(workspaceFromHostname('www.example.test'), null);
  assert.equal(workspaceFromHostname('administer.example.test'), null);
});

test('maps existing browser routes to their intended host experience', () => {
  assert.equal(workspaceForPath('/coordinator/requests'), 'admin');
  assert.equal(workspaceForPath('/charity/services'), 'charity');
  assert.equal(workspaceForPath('/requests/progress'), 'requester');
  assert.equal(workspaceForPath('/register/charity'), 'charity');
  assert.equal(workspaceForPath('/register/beneficiary'), 'requester');
  assert.equal(workspaceForPath('/register/requester'), 'requester');
  assert.equal(workspaceForPath('/requester/intakes/new'), 'requester');
  assert.equal(workspaceForPath('/requester/requests'), 'requester');
  assert.equal(workspaceForPath('/login'), null);
});

test('host membership is matched only against server-provided roles', () => {
  assert.equal(hasWorkspaceRole('admin', ['Administrator']), true);
  assert.equal(hasWorkspaceRole('admin', ['Coordinator']), true);
  assert.equal(hasWorkspaceRole('charity', ['RecipientRepresentative']), true);
  assert.equal(hasWorkspaceRole('requester', ['Beneficiary']), true);
  assert.equal(hasWorkspaceRole('requester', ['ThirdPartyRequester']), true);
  assert.equal(hasWorkspaceRole('admin', []), false);
  assert.equal(hasWorkspaceRole('requester', ['Coordinator']), false);
});

test('constructs a placeholder host URL without changing its origin scheme or port', () => {
  assert.equal(workspaceHostUrl('charity', {
    protocol: 'https:', hostname: 'admin.example.test', port: '8444',
  }), 'https://charity.example.test:8444');
});

test('requester entry sends people to the account-choice page', () => {
  assert.equal(WORKSPACES.requester.signUp, '/register');
});

test('a single-host deployment never invents a workspace hostname', () => {
  for (const hostname of ['hh-live.belgiumcentral.cloudapp.azure.com', 'localhost', '127.0.0.1']) {
    for (const workspace of Object.keys(WORKSPACES)) {
      assert.equal(workspaceHostUrl(workspace, { protocol: 'https:', hostname, port: '' }), null);
    }
  }
});

test('rejects unknown redirect targets', () => {
  const location = { protocol: 'https:', hostname: 'admin.example.test', port: '' };
  assert.equal(workspaceHostUrl('evil.example', location), null);
  assert.equal(workspaceHostUrl('__proto__', location), null);
});
