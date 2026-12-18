import { ApplicationAttachments, ApplicationHistory, ApplicationStatus } from './ApplicationViews';

import { tr, trAttribute } from '../i18n/translate.js';
export function ApplicationDetails({ application }) {
  return <section className="application-card" aria-labelledby="application-detail-heading">
    <div className="application-heading"><div><p className="application-eyebrow">{tr("Reference")} {application.reference}</p>
      <h2 id="application-detail-heading">{application.displayName}</h2></div><ApplicationStatus status={application.approvalStatus} /></div>
    <dl className="application-facts"><div><dt>{tr("Contact details")}</dt><dd>{application.contactDetails || 'Not provided'}</dd></div>
      <div><dt>{tr("Registration information")}</dt><dd>{application.registrationInformation || 'Not provided'}</dd></div></dl>
    <h3>{tr("Supporting documents")}</h3><ApplicationAttachments application={application} />
    <h3>{tr("Review history")}</h3><ApplicationHistory application={application} />
  </section>;
}
