import { useEffect, useRef, useState } from 'react';
import { useSession } from '../session/SessionProvider';
import { ApiError } from '../session/ApiError';
import { WorkspaceTopbar } from '../navigation/WorkspaceTopbar';
import { REQUESTER_COPY } from './requesterCopy';
import { useRequesterLanguage } from './useRequesterLanguage';
import { createRequesterIntake, loadRequesterCatalog, uploadPriorHelpEvidence } from './requesterApi';
import './requester.css';

const emptyNeed = () => ({ standardVersionId: '', quantity: '1' });
const supportedFiles = ['application/pdf', 'image/jpeg', 'image/png'];
const maxFileBytes = 10 * 1024 * 1024;

function makeIdempotencyKey() {
  return globalThis.crypto?.randomUUID?.() ?? `${Date.now()}-${Math.random().toString(36).slice(2)}`;
}

export function RequesterIntakePage() {
  const { state, request } = useSession();
  const [locale, setLocale] = useRequesterLanguage();
  const t = REQUESTER_COPY[locale];
  const [catalog, setCatalog] = useState([]);
  const [catalogLoading, setCatalogLoading] = useState(true);
  const [catalogError, setCatalogError] = useState('');
  const [needs, setNeeds] = useState([emptyNeed()]);
  const [displayName, setDisplayName] = useState('');
  const [contactDetails, setContactDetails] = useState('');
  const [isFamily, setIsFamily] = useState(false);
  const [description, setDescription] = useState('');
  const [priorHelpDescription, setPriorHelpDescription] = useState('');
  const [priorHelpQuantity, setPriorHelpQuantity] = useState('');
  const [priorHelpDate, setPriorHelpDate] = useState('');
  const [evidence, setEvidence] = useState(null);
  const [authorityConfirmed, setAuthorityConfirmed] = useState(false);
  const [sharingAgreed, setSharingAgreed] = useState(false);
  const [errors, setErrors] = useState({});
  const [notice, setNotice] = useState('');
  const [formError, setFormError] = useState('');
  const [busy, setBusy] = useState(false);
  const [uncertain, setUncertain] = useState(false);
  const [receipt, setReceipt] = useState(null);
  const [evidenceUpload, setEvidenceUpload] = useState('idle');
  const [evidenceError, setEvidenceError] = useState('');
  const [evidenceBusy, setEvidenceBusy] = useState(false);
  const pendingSubmission = useRef(null);

  async function refreshCatalog() {
    setCatalogLoading(true);
    setCatalogError('');
    try { setCatalog(await loadRequesterCatalog(request)); }
    catch { setCatalogError(t.catalogUnavailable); }
    finally { setCatalogLoading(false); }
  }

  useEffect(() => { void refreshCatalog(); }, [request]);

  function updateNeed(index, field, value) {
    setNeeds(current => current.map((need, position) => position === index ? { ...need, [field]: value } : need));
    setErrors(current => ({ ...current, needs: '' }));
  }

  function validate() {
    const next = {
      displayName: displayName.trim() ? '' : t.fields.nameRequired,
      description: description.trim() ? '' : t.fields.descriptionRequired,
      needs: !needs.length || needs.length > 50 || needs.some(need => !need.standardVersionId || !validQuantity(need.quantity))
        ? t.fields.needRequired
        : new Set(needs.map(need => need.standardVersionId)).size !== needs.length ? t.fields.duplicateNeed : '',
      confirmations: authorityConfirmed && sharingAgreed ? '' : t.fields.confirmRequired,
      priorHelpQuantity: priorHelpQuantity && !validQuantity(priorHelpQuantity)
        ? (locale === 'ar' ? 'أدخل كمية أكبر من صفر وبحد أقصى ثلاث منازل عشرية.' : 'Enter a quantity above zero with no more than three decimal places.') : '',
      priorHelp: !priorHelpDescription.trim() && (priorHelpQuantity || priorHelpDate || evidence)
        ? (locale === 'ar' ? 'أضف وصفاً للمساعدة السابقة إذا أضفت كمية أو تاريخاً أو مستنداً.' : 'Describe prior help when you add a quantity, date or supporting file.') : '',
      evidence: evidence && (!supportedFiles.includes(evidence.type) || evidence.size > maxFileBytes)
        ? (locale === 'ar' ? 'اختر ملف PDF أو JPEG أو PNG لا يتجاوز 10 ميغابايت.' : 'Choose a PDF, JPEG or PNG no larger than 10 MiB.') : '',
    };
    setErrors(next);
    return Object.values(next).some(Boolean);
  }

  function buildPayload() {
    return {
      displayName: displayName.trim(),
      contactDetails: contactDetails.trim() || null,
      isFamily,
      description: description.trim(),
      authorityConfirmed,
      sharingAgreed,
      needs: needs.map(need => ({ standardVersionId: need.standardVersionId, quantity: Number(need.quantity) })),
      priorHelpDescription: priorHelpDescription.trim() || null,
      priorHelpQuantity: priorHelpQuantity ? Number(priorHelpQuantity) : null,
      priorHelpDate: priorHelpDate || null,
    };
  }

  async function submitSnapshot(snapshot) {
    setBusy(true);
    setFormError('');
    setUncertain(false);
    try {
      const result = await createRequesterIntake(request, snapshot.payload, snapshot.key);
      pendingSubmission.current = null;
      setReceipt(result);
      if (snapshot.evidence) void uploadEvidence(result.id, snapshot.evidence);
    } catch (failure) {
      if (failure instanceof ApiError && failure.kind === 'invalid') setFormError(t.validation);
      else if (failure instanceof ApiError && failure.status === 409) {
        setFormError(t.staleCatalog);
        setCatalogError(t.staleCatalog);
      } else if (failure instanceof ApiError && failure.status === 401) setFormError(t.expired);
      else if (failure instanceof ApiError && failure.status === 403) setFormError(t.denied);
      else if (failure instanceof ApiError && (failure.kind === 'network' || failure.kind === 'unavailable' || failure.kind === 'unexpected')) setUncertain(true);
      else setFormError(t.unavailable);
    } finally { setBusy(false); }
  }

  async function onSubmit(event) {
    event.preventDefault();
    const form = event.currentTarget;
    if (busy || validate()) {
      requestAnimationFrame(() => form.querySelector('[aria-invalid="true"]')?.focus());
      return;
    }
    const snapshot = { payload: buildPayload(), key: makeIdempotencyKey(), evidence };
    pendingSubmission.current = snapshot;
    await submitSnapshot(snapshot);
  }

  async function uploadEvidence(requestId, file) {
    setEvidenceBusy(true);
    setEvidenceError('');
    try {
      await uploadPriorHelpEvidence(request, requestId, file);
      setEvidenceUpload('uploaded');
    } catch (failure) {
      setEvidenceUpload('failed');
      setEvidenceError(failure instanceof ApiError && failure.status === 401 ? t.expired : t.attachmentPending);
    } finally { setEvidenceBusy(false); }
  }

  function clearForAnother() {
    setReceipt(null);
    setNeeds([emptyNeed()]);
    setDisplayName(''); setContactDetails(''); setIsFamily(false); setDescription('');
    setPriorHelpDescription(''); setPriorHelpQuantity(''); setPriorHelpDate(''); setEvidence(null);
    setAuthorityConfirmed(false); setSharingAgreed(false); setErrors({}); setFormError(''); setNotice('');
    setEvidenceUpload('idle'); setEvidenceError(''); setUncertain(false);
  }

  return <div className="requester-app" lang={locale} dir={locale === 'ar' ? 'rtl' : 'ltr'}>
    <WorkspaceTopbar locale={locale} onLocaleChange={setLocale} />
    <main className="requester-main">
      {state.status !== 'authenticated' ? <p role={state.status === 'loading' ? 'status' : 'alert'} className="requester-state">{state.status === 'loading' ? t.loadingSession : state.status === 'unavailable' ? t.unavailable : t.expired}</p> : <>
        <header className="requester-page-heading"><div><p className="requester-eyebrow">{t.eyebrow}</p><h1>{receipt ? t.receipt : t.newRequest}</h1><p>{receipt ? t.receiptNext : t.newRequestLead}</p></div><span>{t.signedIn} {state.user.displayName}</span></header>
        {receipt ? <section className="requester-card requester-receipt" aria-labelledby="requester-receipt-heading">
          <p className="requester-eyebrow">{t.reference}</p><h2 id="requester-receipt-heading">{receipt.reference}</h2>
          <p>{t.receiptNext}</p>
          {evidenceBusy && <p className="requester-state" role="status">{t.uploadingEvidence}</p>}
          {evidenceUpload === 'uploaded' && <p className="requester-success" role="status">{t.attachmentUploaded}</p>}
          {evidenceUpload === 'failed' && <div className="requester-error" role="alert"><p>{evidenceError}</p><button type="button" disabled={evidenceBusy} onClick={() => void uploadEvidence(receipt.id, evidence)}>{evidenceBusy ? t.loading : t.uploadAgain}</button></div>}
          <div className="requester-actions"><a className="requester-button" href="/requester/requests">{t.viewRequests}</a><button className="requester-button secondary" type="button" onClick={clearForAnother}>{t.submitAnother}</button></div>
        </section> : <form className="requester-form" onSubmit={onSubmit} noValidate>
          {formError && <p className="requester-error" role="alert">{tr(formError)}</p>}
          {uncertain && <div className="requester-error requester-uncertain" role="alert"><p>{t.submissionUncertain}</p><div className="requester-actions"><button type="button" disabled={busy} onClick={() => pendingSubmission.current && void submitSnapshot(pendingSubmission.current)}>{busy ? t.submitting : t.retrySame}</button><a href="/requester/requests">{t.checkRequests}</a></div></div>}
          <fieldset className="requester-fieldset"><legend>{t.detailsHeading}</legend>
            <div className="requester-form-grid">
              <Field id="requester-display-name" label={t.displayName} value={displayName} onChange={setDisplayName} error={errors.displayName} autoComplete="name" />
              <Field id="requester-contact-details" label={t.contact} value={contactDetails} onChange={setContactDetails} hint={t.contactHint} />
              <label className="requester-check"><input type="checkbox" checked={isFamily} onChange={event => setIsFamily(event.target.checked)} />{t.family}</label>
            </div>
          </fieldset>
          <Field id="requester-description" label={t.needDescription} hint={t.needDescriptionHint} value={description} onChange={setDescription} error={errors.description} multiline maxLength={4000} />
          <section className="requester-card requester-services" aria-labelledby="requester-services-heading">
            <div className="requester-section-heading"><div><h2 id="requester-services-heading">{t.services}</h2><p>{t.needDescriptionHint}</p></div><button type="button" disabled={busy || needs.length >= 50} onClick={() => setNeeds(current => [...current, emptyNeed()])}>{t.addNeed}</button></div>
            {catalogLoading && <p role="status">{t.loadCatalog}</p>}
            {catalogError && <div className="requester-error" role="alert"><p>{catalogError}</p><button type="button" onClick={() => void refreshCatalog()}>{t.refresh}</button></div>}
            {!catalogLoading && catalog.length === 0 && !catalogError && <p className="requester-empty">{t.noCurrentServices}</p>}
            {needs.map((need, index) => <fieldset className="requester-need" key={index}><legend>{locale === 'ar' ? `احتياج ${index + 1}` : `Need ${index + 1}`}</legend>
              <label htmlFor={`requester-service-${index}`}>{t.selectService}<select id={`requester-service-${index}`} value={need.standardVersionId} onChange={event => updateNeed(index, 'standardVersionId', event.target.value)} aria-invalid={errors.needs ? 'true' : undefined}>
                <option value="">{t.selectService}</option>{catalog.map(item => <option key={item.standardVersionId} value={item.standardVersionId} disabled={needs.some((other, otherIndex) => otherIndex !== index && other.standardVersionId === item.standardVersionId)}>{item.categoryCode} · {item.serviceName} · {item.standardName} (v{item.standardVersionNumber})</option>)}
              </select></label>
              <label htmlFor={`requester-quantity-${index}`}>{t.quantity}<input id={`requester-quantity-${index}`} type="number" min="0.001" max="999999999999999" step="0.001" inputMode="decimal" value={need.quantity} onChange={event => updateNeed(index, 'quantity', event.target.value)} aria-invalid={errors.needs ? 'true' : undefined} /></label>
              {index > 0 && <button className="requester-text-button" type="button" onClick={() => setNeeds(current => current.filter((_, position) => position !== index))}>{t.removeNeed} {index + 1}</button>}
            </fieldset>)}
            {errors.needs && <p className="requester-field-error" role="alert">{errors.needs}</p>}
          </section>
          <fieldset className="requester-fieldset"><legend>{t.priorHelp}</legend><p>{t.priorHelpHint}</p>
            <Field id="requester-prior-help-description" label={t.priorHelpDescription} value={priorHelpDescription} onChange={setPriorHelpDescription} error={errors.priorHelp} multiline maxLength={4000} />
            <div className="requester-form-grid requester-prior-grid">
              <Field id="requester-prior-help-quantity" label={t.priorHelpQuantity} type="number" value={priorHelpQuantity} onChange={setPriorHelpQuantity} min="0.001" max="999999999999999" step="0.001" inputMode="decimal" error={errors.priorHelpQuantity} />
              <Field id="requester-prior-help-date" label={t.priorHelpDate} type="date" value={priorHelpDate} onChange={setPriorHelpDate} />
              <div className="requester-field"><label htmlFor="requester-prior-help-file">{t.priorHelpEvidence}</label><p id="requester-file-hint">{t.fileHint}</p><input id="requester-prior-help-file" type="file" accept="application/pdf,image/jpeg,image/png" aria-describedby="requester-file-hint" onChange={event => { setEvidence(event.target.files?.[0] ?? null); setErrors(current => ({ ...current, evidence: '' })); }} />{errors.evidence && <p className="requester-field-error" role="alert">{errors.evidence}</p>}</div>
            </div>
          </fieldset>
          <fieldset className="requester-fieldset requester-confirmations"><legend>{locale === 'ar' ? 'التأكيدات المطلوبة' : 'Required confirmations'}</legend>
            <label className="requester-check"><input type="checkbox" checked={authorityConfirmed} onChange={event => setAuthorityConfirmed(event.target.checked)} />{t.authority}</label>
            <label className="requester-check"><input type="checkbox" checked={sharingAgreed} onChange={event => setSharingAgreed(event.target.checked)} />{t.sharing}</label>
            {errors.confirmations && <p className="requester-field-error" role="alert">{errors.confirmations}</p>}
          </fieldset>
          {notice && <p className="requester-success" role="status">{tr(notice)}</p>}
          <div className="requester-submit-row"><button className="requester-button" type="submit" disabled={busy || catalogLoading || !catalog.length}>{busy ? t.submitting : t.submit}</button></div>
        </form>}
      </>}
    </main>
  </div>;
}

function Field({ id, label, value, onChange, error, hint, multiline = false, type = 'text', ...props }) {
  const Control = multiline ? 'textarea' : 'input';
  return <div className="requester-field"><label htmlFor={id}>{label}</label>{hint && <p id={`${id}-hint`}>{hint}</p>}
    <Control id={id} name={id} type={multiline ? undefined : type} value={value} onChange={event => onChange(event.target.value)} aria-invalid={error ? 'true' : undefined} aria-describedby={[hint ? `${id}-hint` : '', error ? `${id}-error` : ''].filter(Boolean).join(' ') || undefined} {...props} />
    {error && <p className="requester-field-error" id={`${id}-error`}>{tr(error)}</p>}
  </div>;
}

function validQuantity(value) {
  const normalized = String(value).trim();
  if (!/^\d+(?:\.\d{1,3})?$/.test(normalized)) return false;
  const number = Number(normalized);
  return Number.isFinite(number) && number > 0 && number < 1_000_000_000_000_000;
}
