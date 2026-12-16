import { AuthShell } from './AuthShell';
import { workspaceFromHostname } from '../navigation/workspaces';

const CHOICES = [
  { workspace: 'requester', href: '/register/beneficiary', title: 'I need support', text: 'Create an account to ask for help and follow your request.' },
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
            <strong>{choice.title}</strong>
            {choice.text}
          </a>
        ))}
        {!choices.length && <p>Coordinator accounts are set up for you. Please sign in.</p>}
      </div>
    </AuthShell>
  );
}