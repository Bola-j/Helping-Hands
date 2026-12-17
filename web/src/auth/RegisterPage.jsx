import { AuthShell } from './AuthShell';
import { workspaceFromHostname } from '../navigation/workspaces';

import { tr, trAttribute } from '../i18n/translate.js';
const CHOICES = [
  { workspace: 'requester', href: '/register/beneficiary', title: 'I need support for myself', text: 'Create an account to request support for yourself and follow its progress.' },
  { workspace: 'requester', href: '/register/requester', title: 'I am requesting support for someone', text: 'Create a requester account to submit an intake on someone else’s behalf and follow it.' },
  { workspace: 'charity', href: '/register/charity', title: 'I represent a charity', text: 'Apply for your charity. A coordinator reviews it before it becomes active.' },
];

export function RegisterPage() {
  const workspace = typeof window === 'undefined' ? null : workspaceFromHostname(window.location.hostname);
  const choices = CHOICES.filter(choice => !workspace || choice.workspace === workspace);

  return (
    <AuthShell active="register">
      <div className="register-choices">
        {choices.map(choice => (
          <a key={choice.href} href={choice.href}>
            <strong>{tr(choice.title)}</strong>
            {tr(choice.text)}
          </a>
        ))}
        {!choices.length && <p>{tr("Coordinator accounts are set up for you. Please sign in.")}</p>}
      </div>
    </AuthShell>
  );
}
