const assert = require('node:assert/strict');
const React = require('react');
const { create } = require('react-test-renderer');
const { test } = require('node:test');

globalThis.IS_REACT_ACT_ENVIRONMENT = true;

function stub(relative, exports) {
  const filename = require.resolve(relative);
  require.cache[filename] = { id: filename, filename, loaded: true, exports };
}
stub('../../src/session/SessionProvider.jsx', { useSession: () => ({
  state: { status: 'anonymous' },
  login: async () => ({ roles: ['Beneficiary'] }),
}) });
stub('../../src/auth/AuthShell.jsx', { AuthShell: ({ children }) => children });
stub('../../src/navigation/WorkspaceTopbar.jsx', { WorkspaceTopbar: () => null });
stub('../../src/navigation/TaskCards.jsx', { TaskCards: () => null });
stub('../../src/navigation/WorkspaceExperience.jsx', { WrongWorkspace: () => null });
const { LoginPage } = require('../../src/auth/LoginPage.jsx');

async function signInOn(hostname) {
  const visited = [];
  globalThis.window = { location: { protocol: 'https:', hostname, port: '', search: '', assign: url => visited.push(url) } };
  let view;
  await React.act(async () => { view = create(React.createElement(LoginPage)); });
  const type = async (id, value) => React.act(async () => view.root.findByProps({ id, name: id }).props.onChange({ target: { value } }));
  await type('email', 'person@example.test');
  await type('password', 'FictionalPassword123!');
  await React.act(async () => view.root.findByType('form').props.onSubmit({ preventDefault() {} }));
  await React.act(async () => view.unmount());
  delete globalThis.window;
  return visited;
}

test('single-host login stays on the reachable origin', async () => {
  assert.deepEqual(await signInOn('hh-live.belgiumcentral.cloudapp.azure.com'), []);
});

test('workspace-host login sends a requester to the requester host', async () => {
  assert.deepEqual(await signInOn('admin.example.test'),
    ['https://requester.example.test/login?workspaceRedirect=requester']);
});

test('login on the requester host does not redirect again', async () => {
  assert.deepEqual(await signInOn('requester.example.test'), []);
});
