const assert = require('node:assert/strict');
const { test } = require('node:test');
const React = require('react');
const { create } = require('react-test-renderer');
const { AssignmentContact } = require('../../src/requests/AssignmentContact.jsx');

globalThis.IS_REACT_ACT_ENVIRONMENT = true;

test('shows the assigned charity and each representative email', () => {
  let view;
  React.act(() => { view = create(React.createElement(AssignmentContact, {
    assignment: { charityName: 'Fictional charity', representativeEmails: ['one@example.test', 'two@example.test'] }
  })); });
  assert.match(JSON.stringify(view.toJSON()), /Fictional charity/);
  assert.deepEqual(view.root.findAllByType('a').map(link => link.props.href),
    ['mailto:one@example.test', 'mailto:two@example.test']);
  React.act(() => view.unmount());
});

test('shows an empty state when the charity has no representative email', () => {
  let view;
  React.act(() => { view = create(React.createElement(AssignmentContact, {
    assignment: { charityName: 'Fictional charity', representativeEmails: [] }
  })); });
  assert.match(JSON.stringify(view.toJSON()), /No representative email available/);
  React.act(() => view.unmount());
});
