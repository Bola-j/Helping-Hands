const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const React = require('react');
const { create } = require('react-test-renderer');
const { test, mock } = require('node:test');

globalThis.IS_REACT_ACT_ENVIRONMENT = true;
globalThis.requestAnimationFrame ??= callback => callback();

// Replace the network calls so each page's payload can be inspected.
const sent = [];
let failure = null;
function stub(file, name) {
  const filename = require.resolve(`../../src/session/${file}`);
  require.cache[filename] = { id: filename, filename, loaded: true, exports: {
    [name]: async input => {
      sent.push(input);
      if (failure) throw failure;
      return { reference: 'TEST-1' };
    },
  } };
}
stub('registerBeneficiary.ts', 'registerBeneficiary');
stub('registerCharity.ts', 'registerCharity');
stub('registerThirdPartyRequester.js', 'registerThirdPartyRequester');
// The page chrome needs a browser and is not under test.
const shell = require.resolve('../../src/auth/AuthShell.jsx');
require.cache[shell] = { id: shell, filename: shell, loaded: true,
  exports: { AuthShell: ({ children }) => children } };

const { PASSWORD_MIN, PASSWORD_HINT } = require('../../src/auth/validation.js');
const { ApiError } = require('../../src/session/ApiError.js');
const pages = ['BeneficiarySignupPage', 'CharitySignupPage', 'ThirdPartyRequesterSignupPage'];

test('frontend minimum matches the API password policy', () => {
  const options = fs.readFileSync(path.resolve(__dirname,
    '../../../src/HelpingHands.Api/Auth/AuthSetup.Options.cs'), 'utf8');
  assert.equal(PASSWORD_MIN, Number(options.match(/RequiredLength = (\d+)/)[1]));
});

for (const name of pages) {
  test(`${name}: shows the minimum, blocks a mismatch, submits a match`, async () => {
    const Page = require(`../../src/auth/${name}.jsx`)[name];
    let view;
    await React.act(async () => { view = create(React.createElement(Page)); });
    const input = id => view.root.findByProps({ id, name: id });
    const type = async (id, value) => React.act(async () => input(id).props.onChange({ target: { value } }));
    const submit = async () => React.act(async () => view.root.findByType('form').props.onSubmit({
      preventDefault() {}, currentTarget: { querySelector: () => ({ focus() {} }) },
    }));
    const text = () => JSON.stringify(view.toJSON());
    sent.length = 0;

    assert.ok(text().includes(PASSWORD_HINT));
    assert.equal(input('confirmPassword').props.required, true);

    for (const [id, value] of [['displayName', 'Person'], ['representativeDisplayName', 'Person'],
      ['email', 'person@example.test'], ['organizationName', 'Charity'], ['contactDetails', 'org@example.test']]) {
      if (view.root.findAllByProps({ id, name: id }).length) await type(id, value);
    }
    await type('password', 'FictionalPassword123');
    await type('confirmPassword', 'FictionalPassword123');
    await submit();
    assert.equal(sent.length, 0);
    assert.ok(text().includes('Include a special character.'));
    assert.equal(input('password').props['aria-invalid'], 'true');

    await type('password', 'FictionalPassword123!');
    await type('confirmPassword', 'FictionalPassword124!');
    await submit();
    assert.equal(sent.length, 0);
    assert.ok(text().includes('Passwords do not match.'));
    assert.equal(input('confirmPassword').props['aria-invalid'], 'true');

    await type('confirmPassword', 'FictionalPassword123!');
    failure = new ApiError('invalid', 400, Response.json({
      errors: { PasswordRequiresNonAlphanumeric: ['Server password error'] },
    }, { status: 400 }));
    await submit();
    assert.ok(text().includes('Include a special character.'));
    assert.equal(input('password').props['aria-invalid'], 'true');
    failure = null;
    sent.length = 0;
    await submit();
    assert.equal(sent.length, 1);
    assert.equal(sent[0].password, 'FictionalPassword123!');
    await React.act(async () => view.unmount());
  });
}
