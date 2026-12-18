import './task-cards.css';
import { workspaceFromHostname } from './workspaces';
import { tr } from '../i18n/translate.js';

const TASKS = [
  { role: 'ThirdPartyRequester', workspace: 'requester', href: '/requester/intakes/new', title: 'Request support for someone', text: 'Submit a new intake with authority and sharing confirmations.', action: 'Start an intake' },
  { role: 'ThirdPartyRequester', workspace: 'requester', href: '/requester/requests', title: 'Follow your submissions', text: 'See request progress, cleared evidence and coordinator updates.', action: 'View my requests' },
  { role: 'Beneficiary', workspace: 'requester', href: '/requests/new', title: 'Ask for help', text: 'Tell us what you need so a coordinator can review it.', action: 'Start a request' },
  { role: 'Beneficiary', workspace: 'requester', href: '/requests/progress', title: 'Check on your requests', text: 'See where each request is and answer any questions.', action: 'Track progress' },
  { role: 'RecipientRepresentative', workspace: 'charity', href: '/charity/application', title: 'Charity approval', text: 'See the review status of your charity.', action: 'Check application status' },
  { role: 'RecipientRepresentative', workspace: 'charity', href: '/charity/services', title: 'What you can offer', text: 'Keep your services and daily capacity up to date.', action: 'Update services' },
  { role: 'RecipientRepresentative', workspace: 'charity', href: '/charity/referrals', title: 'Work sent to you', text: 'Respond to referrals and report outcomes.', action: 'View referrals' },
  { role: 'Coordinator', workspace: 'admin', href: '/coordinator/requests', title: 'New requests', text: 'Review what people have asked for.', action: 'Review requests' },
  { role: 'Coordinator', workspace: 'admin', href: '/coordinator/matching', title: 'Matching', text: 'Connect accepted needs with a suitable charity.', action: 'Find a charity' },
  { role: 'Coordinator', workspace: 'admin', href: '/coordinator/follow-up', title: 'Open cases', text: 'Check outcomes and finish completed requests.', action: 'Close cases' },
  { role: 'Coordinator', workspace: 'admin', href: '/coordinator/standards', title: 'Standards', text: 'Manage the services and standards catalog.', action: 'Edit standards' },
  { role: 'Coordinator', workspace: 'admin', href: '/coordinator/applications', title: 'Charities waiting', text: 'Approve or decline charities that want to join.', action: 'Review applications' },
];

export function TaskCards({ roles = [] }) {
  const workspace = typeof window === 'undefined' ? null : workspaceFromHostname(window.location.hostname);
  const held = roles.includes('Administrator') ? [...roles, 'Coordinator'] : roles;
  const tasks = TASKS.filter(task => held.includes(task.role) && (!workspace || workspace === task.workspace));
  if (!tasks.length) return null;

  return (
    <ul className="task-cards">
      {tasks.map(task => (
        <li key={task.href}>
          <h2>{tr(task.title)}</h2>
          <p>{tr(task.text)}</p>
          <a href={task.href}>{tr(task.action)}</a>
        </li>
      ))}
    </ul>
  );
}
