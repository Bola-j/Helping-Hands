
import { tr, trAttribute } from '../i18n/translate.js';export function DailyCapacityTasks({ capacities, hasSelectedServices, refreshing, onRefresh }) {
  const tasks = capacities.filter(item => item.isStale || item.status === 'Stale');
  return <section className="charity-services-card charity-capacity-tasks" aria-labelledby="capacity-tasks-heading">
    <div className="charity-services-heading"><div><p className="charity-services-eyebrow">{tr("Today’s task")}</p><h2 id="capacity-tasks-heading">{tr("Daily capacity updates")}</h2></div><button type="button" disabled={refreshing} onClick={onRefresh}>{refreshing ? tr("Refreshing…") : tr("Refresh tasks")}</button></div>
    {!hasSelectedServices && <p>{tr("Select and save supported services to see their daily capacity tasks.")}</p>}
    {hasSelectedServices && tasks.length === 0 && <p role="status">{tr("All selected services have today’s capacity update.")}</p>}
    {tasks.length > 0 && <ul className="charity-capacity-task-list">{tasks.map(item => <li key={item.charityServiceId}>
      <div><strong>{item.serviceName} · {item.unitStandardName}</strong><span>{tr("Service v")}{item.serviceVersionNumber} {tr("· standard v")}{item.standardVersionNumber}</span><span>{tr("Needs an update for Cairo date")} {item.cairoDate}.</span></div>
      <a href={`#capacity-${item.charityServiceId}`}>{tr("Update today’s capacity")}</a>
    </li>)}</ul>}
  </section>;
}
