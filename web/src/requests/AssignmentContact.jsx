import { tr } from '../i18n/translate.js';

export function AssignmentContact({ assignment }) {
  if (!assignment.charityName) return null;
  const emails = assignment.representativeEmails ?? [];
  return <div className="follow-up-contact">
    <p><strong>{tr('Charity')}:</strong> {assignment.charityName}</p>
    <p><strong>{tr('Representative emails')}:</strong> {emails.length
      ? emails.map((email, index) => <span key={email}>{index > 0 && ', '}<a href={`mailto:${email}`}>{email}</a></span>)
      : tr('No representative email available')}</p>
  </div>;
}
