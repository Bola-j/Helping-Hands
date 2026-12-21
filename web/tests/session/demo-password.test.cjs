const assert = require('node:assert/strict');
const React = require('react');
const { create } = require('react-test-renderer');
const { test } = require('node:test');

globalThis.IS_REACT_ACT_ENVIRONMENT = true;

const sent = [];
function stub(relative, exports) {
  const filename = require.resolve(relative);
  require.cache[filename] = { id: filename, filename, loaded: true, exports };
}
stub('../../src/session/useBeneficiaryDemo.js', { useBeneficiaryDemo: () => ({
  session: { status: 'anonymous' }, requests: [], busy: false,
  register: async (...args) => { sent.push(args); return false; },
}) });
stub('../../src/BrandLink.jsx', { BrandLink: () => null });
stub('../../src/i18n/LanguageControl.jsx', { LanguageControl: () => null });
const { DemoPage } = require('../../src/DemoPage.jsx');

test('demo registration blocks a mismatch and submits a match', async () => {
  let view;
  await React.act(async () => { view = create(React.createElement(DemoPage)); });
  const passwords = () => view.root.findAllByProps({ type: 'password' });
  const type = async (index, value) => React.act(async () => passwords()[index].props.onChange({ target: { value } }));
  const submit = async () => React.act(async () => view.root.findByType('form').props.onSubmit({ preventDefault() {} }));
  const text = () => JSON.stringify(view.toJSON());

  assert.ok(text().includes('Use at least 12 characters, including uppercase and lowercase letters, a number, and a special character.'));
  await type(0, 'FictionalPassword123!');
  await type(1, 'FictionalPassword124!');
  await submit();
  assert.equal(sent.length, 0);
  assert.ok(text().includes('Passwords do not match.'));

  await type(1, 'FictionalPassword123!');
  await submit();
  assert.equal(sent.length, 1);
  await React.act(async () => view.unmount());
});
