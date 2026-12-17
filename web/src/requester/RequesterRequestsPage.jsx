import { useCallback, useEffect, useRef, useState } from 'react';
import { useSession } from '../session/SessionProvider';
import { ApiError } from '../session/ApiError';
import { WorkspaceTopbar } from '../navigation/WorkspaceTopbar';
import { REQUESTER_COPY } from './requesterCopy';
import { useRequesterLanguage } from './useRequesterLanguage';
import { downloadPriorHelpEvidence, downloadRequesterEvidence, loadRequesterProgress, loadRequesterRequests, sendRequesterFeedback } from './requesterApi';
import './requester.css';

export function RequesterRequestsPage() {
  const { state, request } = useSession();
  const [locale, setLocale] = useRequesterLanguage();
  const t = REQUESTER_COPY[locale];
  const [items, setItems] = useState([]);
  const [selectedId, setSelectedId] = useState('');
  const [progress, setProgress] = useState(null);
  const [listLoading, setListLoading] = useState(true);
  const [detailLoading, setDetailLoading] = useState(false);
  const [listError, setListError] = useState('');
  const [detailError, setDetailError] = useState('');
  const [notice, setNotice] = useState('');
  const [feedbackError, setFeedbackError] = useState('');
  const [feedbackBusy, setFeedbackBusy] = useState('');
  const [disputeId, setDisputeId] = useState('');
  const [disputeReason, setDisputeReason] = useState('');
  const [downloadBusy, setDownloadBusy] = useState('');
  const generation = useRef(0);

  const loadDetail = useCallback(async id => {
    const next = ++generation.current;
    setSelectedId(id); setProgress(null); setDetailError(''); setDetailLoading(true); setNotice('');
    try {
      const result = await loadRequesterProgress(request, id);
      if (generation.current === next) setProgress(result);
    } catch (error) {
      if (generation.current === next) setDetailError(mapError(error, t.detailUnavailable, t));
    } finally { if (generation.current === next) setDetailLoading(false); }
  }, [request, t]);

  const refreshList = useCallback(async preferredId => {
    setListLoading(true); setListError('');
    try {
      const result = await loadRequesterRequests(request);
      setItems(result);
      const nextId = result.some(item => item.id === preferredId) ? preferredId : result[0]?.id ?? '';
      if (nextId) await loadDetail(nextId);
      else { generation.current++; setSelectedId(''); setProgress(null); setDetailError(''); }
    } catch (error) { setListError(mapError(error, t.requestsUnavailable, t)); }
    finally { setListLoading(false); }
  }, [loadDetail, request, t]);

  useEffect(() => { void refreshList(''); }, [refreshList]);

  async function feedback(report, choice) {
    if (!progress || feedbackBusy) return;
    if (choice === 'Disputed' && !disputeReason.trim()) {
      setFeedbackError(t.reasonRequired);
      return;
    }
    setFeedbackBusy(report.id); setFeedbackError(''); setNotice('');
    try {
      await sendRequesterFeedback(request, progress.request.id, report.id, {
        choice,
        reason: choice === 'Disputed' ? disputeReason.trim() : null,
        version: progress.request.version,
      });
      setDisputeId(''); setDisputeReason('');
      await loadDetail(progress.request.id);
      setNotice(t.feedbackSent);
    } catch (error) {
      setFeedbackError(mapError(error, t.unavailable, t));
      if (error instanceof ApiError && error.status === 409) await loadDetail(progress.request.id);
    } finally { setFeedbackBusy(''); }
  }

  async function downloadFile(file, priorHelp = false) {
    setDownloadBusy(file.id); setFeedbackError('');
    try {
      const blob = await (priorHelp ? downloadPriorHelpEvidence(request, file.id) : downloadRequesterEvidence(request, file.id));
      const url = URL.createObjectURL(blob);
      const link = document.createElement('a');
      link.href = url; link.download = file.originalName || 'evidence'; link.click();
      window.setTimeout(() => URL.revokeObjectURL(url), 1000);
    } catch (error) { setFeedbackError(mapError(error, t.unavailable, t)); }
    finally { setDownloadBusy(''); }
  }

  return <div className="requester-app" lang={locale} dir={locale === 'ar' ? 'rtl' : 'ltr'}>
    <WorkspaceTopbar locale={locale} onLocaleChange={setLocale} />
    <main className="requester-main requester-requests-main">
      {state.status !== 'authenticated' ? <p role={state.status === 'loading' ? 'status' : 'alert'} className="requester-state">{state.status === 'loading' ? t.loadingSession : state.status === 'unavailable' ? t.unavailable : t.expired}</p> : <>
        <header className="requester-page-heading"><div><p className="requester-eyebrow">{t.eyebrow}</p><h1>{t.requests}</h1><p>{t.requestsLead}</p></div><span>{t.signedIn} {state.user.displayName}</span></header>
        {listError && <div className="requester-error" role="alert"><p>{listError}</p><button type="button" onClick={() => void refreshList(selectedId)}>{t.retry}</button></div>}
        {notice && <p className="requester-success" role="status">{notice}</p>}
        {feedbackError && <p className="requester-error" role="alert">{feedbackError}</p>}
        {listLoading ? <p className="requester-state" role="status">{t.loadRequests}</p> : items.length === 0 ? <section className="requester-card requester-empty-state"><h2>{t.noRequests}</h2><p>{t.noRequestsNext}</p><a className="requester-button" href="/requester/intakes/new">{t.createFirst}</a></section> : <div className="requester-requests-layout">
          <aside className="requester-card requester-request-list" aria-label={t.requests}>
            <div className="requester-list-heading"><h2>{t.requests}</h2><button type="button" onClick={() => void refreshList(selectedId)} disabled={listLoading}>{t.refresh}</button></div>
            <ul>{items.map(item => <li key={item.id}><button type="button" className={selectedId === item.id ? 'is-selected' : undefined} aria-current={selectedId === item.id ? 'true' : undefined} onClick={() => void loadDetail(item.id)}>
              <strong>{item.reference}</strong><span>{translateStatus(item.status, locale)}</span><small>{new Date(item.createdAt).toLocaleDateString(locale === 'ar' ? 'ar' : 'en')}</small>
            </button></li>)}</ul>
          </aside>
          <section className="requester-request-detail" aria-live="polite">
            {detailLoading && <p role="status" className="requester-card">{t.loadDetail}</p>}
            {detailError && <div role="alert" className="requester-error requester-card"><p>{detailError}</p><button type="button" onClick={() => void loadDetail(selectedId)}>{t.retry}</button></div>}
            {progress && <RequestDetail progress={progress} locale={locale} t={t} disputeId={disputeId} setDisputeId={setDisputeId} disputeReason={disputeReason} setDisputeReason={setDisputeReason} feedback={feedback} feedbackBusy={feedbackBusy} downloadFile={downloadFile} downloadBusy={downloadBusy} />}
          </section>
        </div>}
      </>}
    </main>
  </div>;
}

function RequestDetail({ progress, locale, t, disputeId, setDisputeId, disputeReason, setDisputeReason, feedback, feedbackBusy, downloadFile, downloadBusy }) {
  const { request, priorHelp, priorHelpFiles = [], reports = [], files = [], feedback: responses = [], history = [], needs = [] } = progress;
  const openDispute = responses.some(item => item.choice === 'Disputed' && !item.resolvedAt);
  const hasAccepted = reports.some(item => item.status === 'Accepted');
  return <>
    <article className="requester-card requester-progress-card"><div className="requester-detail-heading"><div><p className="requester-eyebrow">{t.reference}</p><h2>{request.reference}</h2></div><span className="requester-status">{translateStatus(request.status, locale)}</span></div>
      <h3>{t.requestDetails}</h3><p>{request.description}</p><p><strong>{t.status}:</strong> {translateStatus(request.status, locale)}</p>
      <section className="requester-subsection"><h3>{t.requestedNeeds}</h3>{needs.length ? <ul className="requester-data-list">{needs.map(need => <li key={need.id}><strong>{need.serviceName}{need.standardName ? ` · ${need.standardName}` : ''}</strong><span>{t.quantity}: {formatQuantity(need.quantity, locale)}</span><small>{translateStatus(need.status, locale)}</small></li>)}</ul> : <p>{locale === 'ar' ? 'لم تُسجل احتياجات منفصلة.' : 'No individual needs are available.'}</p>}</section>
      {priorHelp?.priorHelpDescription && <section className="requester-subsection"><h3>{t.priorHelp}</h3><p>{priorHelp.priorHelpDescription}</p>{priorHelp.priorHelpQuantity && <p>{t.priorHelpQuantity}: {formatQuantity(priorHelp.priorHelpQuantity, locale)}</p>}{priorHelp.priorHelpDate && <p>{t.priorHelpDate}: {priorHelp.priorHelpDate}</p>}{priorHelpFiles.length > 0 && <div><h4>{t.priorHelpFiles}</h4><ul className="requester-files">{priorHelpFiles.map(file => <li key={file.id}><EvidenceButton file={file} busy={downloadBusy === file.id} onClick={() => downloadFile(file, true)} label={t.download} /></li>)}</ul></div>}</section>}
      {request.status === 'Completed' && hasAccepted && <section className="requester-completion"><p className="requester-eyebrow">{t.completionSummary}</p><h3>{t.approvedHelp}</h3><p>{[...new Set(reports.filter(item => item.status === 'Accepted').map(item => item.organization))].join(', ')}</p><h4>{t.reportedHelp}</h4><ul>{reports.filter(item => item.status === 'Accepted').map(item => <li key={item.id}>{item.organization}: {formatQuantity(item.reportedQuantity, locale)} · {item.description}</li>)}</ul></section>}
      <section className="requester-subsection"><h3>{t.reportedHelp}</h3>{reports.length ? <div className="requester-reports">{reports.map(report => {
        const previous = responses.filter(response => response.outcomeId === report.id);
        const existing = previous.at(-1);
        const relatedFiles = files.filter(file => file.outcomeId === report.id);
        return <article className="requester-report" key={report.id}><div className="requester-detail-heading"><div><h4>{report.organization}</h4><p>{report.reference}</p></div><span className="requester-status">{translateStatus(report.status, locale)}</span></div><p>{report.description}</p><p>{t.quantity}: {formatQuantity(report.reportedQuantity, locale)}</p>
          {relatedFiles.length > 0 && <div><h5>{t.clearedEvidence}</h5><ul className="requester-files">{relatedFiles.map(file => <li key={file.id}><EvidenceButton file={file} busy={downloadBusy === file.id} onClick={() => downloadFile(file)} label={t.download} /></li>)}</ul></div>}
          {report.status === 'Accepted' && existing && <p className={existing.choice === 'Disputed' && !existing.resolvedAt ? 'requester-error' : 'requester-note'}>{existing.choice === 'Disputed' && !existing.resolvedAt ? t.openDispute : existing.choice === 'Disputed' ? t.resolvedDispute : (locale === 'ar' ? 'تم تأكيد التقرير.' : 'You confirmed this report.')}</p>}
          {report.status === 'Accepted' && !existing && !openDispute && <div className="requester-actions requester-feedback-actions">
            <button type="button" disabled={Boolean(feedbackBusy)} onClick={() => void feedback(report, 'Confirmed')}>{feedbackBusy === report.id ? t.loading : t.confirm}</button>
            {disputeId !== report.id && <button className="secondary" type="button" disabled={Boolean(feedbackBusy)} onClick={() => { setDisputeId(report.id); setDisputeReason(''); }}>{t.dispute}</button>}
          </div>}
          {disputeId === report.id && <form className="requester-dispute-form" onSubmit={event => { event.preventDefault(); void feedback(report, 'Disputed'); }}><label htmlFor={`dispute-reason-${report.id}`}>{t.disputeReason}<textarea id={`dispute-reason-${report.id}`} value={disputeReason} maxLength="1000" required onChange={event => setDisputeReason(event.target.value)} /></label><div className="requester-actions"><button type="submit" disabled={Boolean(feedbackBusy)}>{feedbackBusy === report.id ? t.loading : t.sendDispute}</button><button className="secondary" type="button" onClick={() => setDisputeId('')}>{locale === 'ar' ? 'إلغاء' : 'Cancel'}</button></div></form>}
        </article>;
      })}</div> : <p>{t.noReports}</p>}{reports.length > 0 && files.length === 0 && <p className="requester-muted">{t.noClearedEvidence}</p>}</section>
      <section className="requester-subsection"><h3>{t.history}</h3>{history.length ? <ol className="requester-history">{history.map((item, index) => <li key={`${item.action}-${item.occurredAt}-${index}`}><strong>{t.actions[item.action] ?? item.action}</strong><time dateTime={item.occurredAt}>{new Date(item.occurredAt).toLocaleString(locale === 'ar' ? 'ar' : 'en')}</time></li>)}</ol> : <p>{t.noHistory}</p>}</section>
    </article>
  </>;
}

function EvidenceButton({ file, busy, onClick, label }) {
  return <><span>{file.originalName}</span> <button className="requester-text-button" type="button" disabled={busy} onClick={onClick}>{busy ? '…' : label}</button></>;
}

function formatQuantity(value, locale) {
  return new Intl.NumberFormat(locale === 'ar' ? 'ar' : undefined, { maximumFractionDigits: 3 }).format(Number(value ?? 0));
}

function translateStatus(value, locale) {
  if (locale !== 'ar') return value;
  return ({ Submitted: 'تم الإرسال', InReview: 'قيد المراجعة', Open: 'مفتوح', Completed: 'مكتمل', Accepted: 'مقبول', PartiallyAccepted: 'مقبول جزئياً', FullyAccepted: 'مقبول بالكامل', Rejected: 'مرفوض', Clarification: 'بانتظار توضيح', Assigned: 'تمت الإحالة', Draft: 'مسودة', Unresolved: 'دون حسم', Approved: 'تمت الموافقة', Pending: 'قيد الانتظار' })[value] ?? value;
}

function mapError(error, fallback, t) {
  if (error instanceof ApiError) {
    if (error.status === 401) return t.expired;
    if (error.status === 403) return t.denied;
    if (error.status === 404) return t.detailUnavailable;
    if (error.status === 409) return t.conflict;
    if (error.kind === 'network' || error.kind === 'unavailable') return t.unavailable;
  }
  return fallback;
}
