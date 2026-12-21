import { useRef, useState } from 'react';
import { tr, trAttribute } from '../i18n/translate.js';

const MAX_FILES = 5;
const MAX_FILE_SIZE = 5 * 1024 * 1024;
const ALLOWED_TYPES = ['image/jpeg', 'image/png', 'application/pdf'];
const ALLOWED_EXTENSIONS = ['.jpg', '.jpeg', '.png', '.pdf'];

function formatFileSize(bytes) {
  if (!Number.isFinite(bytes) || bytes < 1024) return `${bytes ?? 0} B`;
  if (bytes < 1024 * 1024) return `${(bytes / 1024).toFixed(1)} KB`;
  return `${(bytes / (1024 * 1024)).toFixed(2)} MB`;
}

function isAllowedFile(file) {
  if (ALLOWED_TYPES.includes(file.type)) return true;
  const lower = String(file.name ?? '').toLowerCase();
  return ALLOWED_EXTENSIONS.some(ext => lower.endsWith(ext));
}

export function saveRequestAttachments(reference, files) {
  if (!reference || !Array.isArray(files) || files.length === 0) return;
  try {
    const metadata = files.map(item => ({
      name: item.file.name,
      type: item.file.type || 'application/octet-stream',
      size: item.file.size,
      attachedAt: new Date().toISOString(),
    }));
    window.localStorage.setItem(`hh_attachments_${reference}`, JSON.stringify(metadata));
  } catch {
    return;
  }
}

export function EvidenceUploader({ files, onChange, disabled }) {
  const inputRef = useRef(null);
  const [dragging, setDragging] = useState(false);
  const [uploadError, setUploadError] = useState('');

  function processFiles(fileList) {
    const incoming = Array.from(fileList ?? []);
    if (!incoming.length) return;

    const errors = [];
    const accepted = [...files];

    for (const file of incoming) {
      if (!isAllowedFile(file)) {
        errors.push(`${file.name}: ${tr('Only JPG, PNG, and PDF files are allowed.')}`);
        continue;
      }
      if (file.size > MAX_FILE_SIZE) {
        errors.push(`${file.name}: ${tr('File size must be 5 MB or less.')}`);
        continue;
      }
      if (accepted.length >= MAX_FILES) {
        errors.push(tr('You can attach up to 5 files per request.'));
        break;
      }
      const duplicate = accepted.some(item => item.file.name === file.name && item.file.size === file.size);
      if (duplicate) continue;

      accepted.push({
        id: `${file.name}-${file.size}-${Date.now()}-${Math.random().toString(36).slice(2, 7)}`,
        file,
        status: 'Ready',
      });
    }

    setUploadError(errors.join(' '));
    onChange(accepted);
    if (inputRef.current) inputRef.current.value = '';
  }

  function handleDrop(event) {
    event.preventDefault();
    setDragging(false);
    if (disabled) return;
    processFiles(event.dataTransfer?.files);
  }

  function handleRemove(id) {
    setUploadError('');
    onChange(files.filter(item => item.id !== id));
  }

  return (
    <section className="evidence-uploader" aria-label={trAttribute('aria-label', 'Supporting documents and photos')}>
      <div className="evidence-uploader-header">
        <h2>{tr('Supporting documents & photos (optional)')}</h2>
        <span className="evidence-uploader-limit">{files.length}/{MAX_FILES}</span>
      </div>

      <div
        className={`evidence-dropzone${dragging ? ' is-dragging' : ''}${disabled ? ' is-disabled' : ''}`}
        onDragOver={event => {
          event.preventDefault();
          if (!disabled) setDragging(true);
        }}
        onDragLeave={() => setDragging(false)}
        onDrop={handleDrop}
      >
        <p>{tr('Drag and drop JPG, PNG, or PDF files here (max 5 MB each).')}</p>
        <button
          type="button"
          className="evidence-browse-button"
          disabled={disabled || files.length >= MAX_FILES}
          onClick={() => inputRef.current?.click()}
        >
          {tr('Choose files')}
        </button>
        <input
          ref={inputRef}
          type="file"
          accept=".jpg,.jpeg,.png,.pdf,image/jpeg,image/png,application/pdf"
          multiple
          hidden
          disabled={disabled}
          onChange={event => processFiles(event.target.files)}
        />
      </div>

      {uploadError && <p role="alert" className="evidence-error">{uploadError}</p>}

      {files.length > 0 && (
        <ul className="evidence-file-list">
          {files.map(item => (
            <li key={item.id} className="evidence-file-item">
              <div className="evidence-file-meta">
                <strong>{item.file.name}</strong>
                <span>{formatFileSize(item.file.size)} · {tr(item.status)}</span>
              </div>
              <button
                type="button"
                className="evidence-remove-button"
                disabled={disabled}
                onClick={() => handleRemove(item.id)}
              >
                {tr('Remove')}
              </button>
            </li>
          ))}
        </ul>
      )}
    </section>
  );
}
